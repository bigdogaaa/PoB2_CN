"""Run the upstream Windows Lua engine without starting the desktop app."""
import ctypes as c
import json
import os
from pathlib import Path
import sys


class Engine:
    def __init__(self):
        src = Path(__file__).resolve().parents[2]
        repo = src.parent
        if (repo / "integration/pob2/host-hooks.patch").is_file():
            sys.path.insert(0, str(repo / "tools"))
            try:
                from pob2_install import checkout_runtime

                src = checkout_runtime(repo) / "src"
            finally:
                sys.path.pop(0)
        runtime = src if (src / "lua51.dll").is_file() else src.parent / "runtime"
        os.chdir(src)
        os.environ["CI"] = "1"
        self.dll_dir = os.add_dll_directory(str(runtime))
        self.lua = lua = c.CDLL(str(runtime / "lua51.dll"))
        state, text, integer = c.c_void_p, c.c_char_p, c.c_int
        lua.luaL_newstate.restype = state
        lua.luaL_openlibs.argtypes = [state]
        lua.luaL_loadstring.argtypes = [state, text]
        lua.lua_pcall.argtypes = [state, integer, integer, integer]
        lua.lua_getfield.argtypes = [state, integer, text]
        lua.lua_pushlstring.argtypes = [state, text, c.c_size_t]
        lua.lua_tolstring.argtypes = [state, integer, c.c_void_p]
        lua.lua_tolstring.restype = text
        lua.lua_settop.argtypes = [state, integer]
        lua.lua_close.argtypes = [state]
        self.state = lua.luaL_newstate()
        if not self.state:
            raise RuntimeError("Could not initialize the PoB2 Lua runtime.")
        lua.luaL_openlibs(self.state)
        bootstrap = br"""
            package.path = './Plugins/BuildPlanner/?.lua;./lua/?.lua;../runtime/lua/?.lua;./?.lua;' .. package.path
            package.cpath = './?.dll;../runtime/?.dll;' .. package.cpath
            arg = {}
            print = function(...)
                for i = 1, select('#', ...) do io.stderr:write(tostring(select(i, ...)), '\t') end
                io.stderr:write('\n'); io.stderr:flush()
            end
            io.read = function() return nil end
            dofile('HeadlessWrapper.lua')
            assert(type(newBuild) == 'function', 'PoB2 failed to start')
            newBuild()
            pocn_dispatch = require('Plugins.BuildPlanner.Poe2')
        """
        try:
            self.check(lua.luaL_loadstring(self.state, bootstrap) or lua.lua_pcall(self.state, 0, 0, 0))
        except Exception:
            self.close()
            raise

    def check(self, code):
        if code:
            value = self.lua.lua_tolstring(self.state, -1, None)
            raise ValueError(value.decode("utf-8", errors="replace") if value else "PoB2 engine error")

    def call(self, name, arguments):
        lua, state = self.lua, self.state
        payload = json.dumps({"tool": name, "arguments": arguments}, ensure_ascii=False).encode("utf-8")
        try:
            lua.lua_getfield(state, -10002, b"pocn_dispatch")
            lua.lua_pushlstring(state, payload, len(payload))
            self.check(lua.lua_pcall(state, 1, 1, 0))
            result = lua.lua_tolstring(state, -1, None)
            return json.loads(result)
        finally:
            lua.lua_settop(state, 0)

    def close(self):
        self.lua.lua_close(self.state)
        self.dll_dir.close()
