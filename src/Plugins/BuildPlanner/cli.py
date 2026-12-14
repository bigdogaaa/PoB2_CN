"""PoB2 MCP composition root and its public tool contracts."""
import argparse
import json
import os
import re
import sys
import xml.etree.ElementTree as XML

from .build_io import decode_build, share_code
from .engine import Engine
from .version import METADATA, VERSION


STRING = {"type": "string", "minLength": 1}
SET = {"type": "integer", "enum": [0, 1, 2]}
PATH = {"node_id": {"type": "integer", "minimum": 1}, "weapon_set": SET}
REQUIRES_PATH = ("node_id", "weapon_set")
VERSIONS = ("2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05")


def tool(name, description, properties, required=(), readonly=True):
    return {
        "name": name, "description": description,
        "inputSchema": {"type": "object", "properties": properties,
                        "required": list(required), "additionalProperties": False},
        "annotations": {"readOnlyHint": readonly, "destructiveHint": name in {"load_build", "refund_passive"},
                        "openWorldHint": name == "load_build"},
    }


TOOLS = {row["name"]: row for row in (
    tool("load_build", "Load one PoE 2 build. Supply exactly one PoE2 XML, export code, or public pobb.in URL; this replaces the session build.",
         {"xml": STRING, "code": STRING, "url": STRING, "name": STRING}, readonly=False),
    tool("export_build", "Return the active PoE 2 build as portable XML.", {}),
    tool("calculate_build", "Calculate the active PoE 2 build with upstream PoB. Optionally preview a weapon set or enemy type without saving either change. Reports the applied set, target, skill, DPS and Spirit.",
         {"weapon_set": {"type": "integer", "enum": [1, 2]},
          "enemy_type": {"type": "string", "enum": ["None", "Boss", "Pinnacle", "Uber"]}}),
    tool("search_passives", "Find PoE 2 nodes by name or English/Chinese stat. Use returned node IDs to plan, allocate or refund.",
         {"query": STRING, "limit": {"type": "integer", "minimum": 1, "maximum": 100}}, ("query",)),
    tool("search_gems", "Find active and support gems by English or Simplified Chinese name. Returns stable gem and granted-effect IDs, tags, and tier.",
         {"query": STRING, "limit": {"type": "integer", "minimum": 1, "maximum": 100}}, ("query",)),
    tool("plan_passive_path", "Preview the upstream path, node order, and point deltas without applying it. weapon_set 0 is shared, 1 and 2 are weapon-specific.",
         PATH, REQUIRES_PATH),
    tool("allocate_passive_path", "Allocate to a searched node via PoE2's native pathfinder in set 0, 1 or 2; returns actual allocation order and point deltas.",
         PATH, REQUIRES_PATH, readonly=False),
    tool("refund_passive", "Refund an allocated node from its declared set, including disconnected dependants. Returns all actual changes.",
         PATH, REQUIRES_PATH, readonly=False),
    tool("inspect_equipment_text", "Parse an English or CN PoE2 clipboard item through PoB. Lists unsupported and untranslated modifiers without equipping.",
         {"item_text": STRING}, ("item_text",)),
    tool("list_equipment_slots", "List active slots and equipped items for the current weapon set. Pass a returned slot ID to compare_equipment.", {}),
    tool("compare_equipment", "Try a Chinese or English item in an active slot. Returns the baseline, replacement and stat differences without changing the build. Inspect unsupported modifiers before relying on the result.",
         {"slot_id": STRING, "item_text": STRING}, ("slot_id", "item_text")),
)}


def arguments(name, supplied):
    schema = TOOLS[name]["inputSchema"]
    fields = schema["properties"]
    if not isinstance(supplied, dict) or supplied.keys() - fields.keys() or set(schema["required"]) - supplied.keys():
        raise ValueError("Unexpected or missing tool arguments.")
    for key, value in supplied.items():
        rules = fields[key]
        if rules["type"] == "string":
            if not isinstance(value, str) or not value.strip():
                raise ValueError(f"{key} must be nonempty text.")
        elif type(value) is not int or value < rules.get("minimum", 0) or value > rules.get("maximum", 2**31 - 1):
            raise ValueError(f"{key} must be an integer in range.")
        if "enum" in rules and value not in rules["enum"]:
            raise ValueError(f"{key} must be one of {rules['enum']}.")
    if name == "load_build":
        sources = supplied.keys() & {"xml", "code", "url"}
        if len(sources) != 1:
            raise ValueError("Supply exactly one xml, code or url.")
        key = next(iter(sources))
        value = supplied[key]
        xml = value if key == "xml" else decode_build(share_code(value) if key == "url" else value.strip())
        if len(xml.encode()) > 1_000_000 or re.search(r"<!\s*(DOCTYPE|ENTITY)\b", xml, re.I):
            raise ValueError("Expected PoE2 XML under 1 MB without external declarations.")
        root = XML.fromstring(xml)
        if root.tag != "PathOfBuilding2" or root.find("Build") is None:
            raise ValueError("Expected a Path of Building 2 export.")
        return {"xml": xml, **({"name": supplied["name"]} if "name" in supplied else {})}
    return supplied


def send(request_id, result=None, error=None):
    reply = {"jsonrpc": "2.0", "id": request_id}
    reply["error" if error else "result"] = error or result
    print(json.dumps(reply, ensure_ascii=False, allow_nan=False), flush=True)


def serve():
    engine, version, ready = None, None, False
    try:
        for line in sys.stdin:
            try:
                request = json.loads(line)
            except json.JSONDecodeError:
                send(None, error={"code": -32700, "message": "Invalid JSON"})
                continue
            if not isinstance(request, dict) or request.get("jsonrpc") != "2.0" or not isinstance(request.get("method"), str):
                send(None, error={"code": -32600, "message": "Invalid request"})
                continue
            request_id, method, params = request.get("id"), request["method"], request.get("params", {})
            if "id" not in request:
                if method == "notifications/initialized" and version:
                    ready = True
                continue
            if not isinstance(params, dict):
                send(request_id, error={"code": -32602, "message": "Expected an object for params"})
            elif method == "initialize" and not version:
                proposed = params.get("protocolVersion")
                version = proposed if proposed in VERSIONS else VERSIONS[0]
                send(request_id, {"protocolVersion": version, "capabilities": {"tools": {}},
                                  "serverInfo": {"name": "pob2-cn", "version": VERSION},
                                  "instructions": "Use load_build, calculate_build, then search_passives for IDs. Preview changes with plan_passive_path."})
            elif method == "ping":
                send(request_id, {})
            elif not ready:
                send(request_id, error={"code": -32002, "message": "Initialize MCP first"})
            elif method == "tools/list":
                send(request_id, {"tools": list(TOOLS.values())})
            elif method == "tools/call" and isinstance(params.get("name"), str) and params["name"] in TOOLS:
                name = params["name"]
                try:
                    args = arguments(name, params.get("arguments", {}))
                    if not engine:
                        engine = Engine()
                    data = engine.call(name, args)
                    if name in {"load_build", "calculate_build", "compare_equipment"}:
                        data["upstream_commit"] = METADATA["upstream"]
                        data["upstream_release"] = METADATA["upstream_release"]
                    result = {"content": [{"type": "text", "text": json.dumps(data, ensure_ascii=False)}]}
                    if version in VERSIONS[:2]:
                        result["structuredContent"] = data
                except (ValueError, XML.ParseError, OSError, RuntimeError) as exc:
                    result = {"isError": True, "content": [{"type": "text", "text": str(exc)}]}
                send(request_id, result)
            else:
                send(request_id, error={"code": -32601, "message": "Unknown MCP method or tool"})
    finally:
        if engine:
            engine.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", action="version", version=VERSION)
    parser.parse_args()
    if os.name != "nt":
        parser.error("This PoB2 MCP runtime requires Windows and the upstream native runtime.")
    sys.stdin.reconfigure(encoding="utf-8")
    sys.stdout.reconfigure(encoding="utf-8")
    serve()
