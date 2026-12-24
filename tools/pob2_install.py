"""Install the PoB2 Chinese plugin into a separate copy of a PoB2 host."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile


PRIVATE_NAMES = {".git", "__pycache__", "Builds", "Settings.xml", "installed.cfg", "first.run",
                 "Screenshots", "SimpleGraphic.log", "poe_api_response.json", "Export"}
HOST_FILES = ("LICENSE.md", "changelog.txt", "help.txt", "manifest.xml")


def ignored(_directory, names):
    return [name for name in names if name in PRIVATE_NAMES or name.endswith("_currency_values.json")]


def apply_patch(stage, patch, strip):
    command = ["git", "apply", f"-p{strip}", "--ignore-space-change", "--whitespace=nowarn"]
    env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
    env["GIT_CEILING_DIRECTORIES"] = str(stage.parent)
    for flag in ("--check", "--apply"):
        result = subprocess.run([*command, flag, str(patch)], cwd=stage, env=env,
                                capture_output=True, text=True, encoding="utf-8", errors="replace")
        if result.returncode:
            raise ValueError(f"{patch.name} does not match this upstream build.\n{result.stderr.strip()}")


def install(host, destination, chinese, hooks, version, *, mechanics=None, mcp=None):
    source_layout = (host / "src/Launch.lua").is_file() and (host / "runtime/lua51.dll").is_file()
    flat_layout = (host / "Launch.lua").is_file() and (host / "lua51.dll").is_file()
    if not (source_layout or flat_layout):
        raise ValueError("Select an extracted Windows PoB2 host directory, or the Windows source checkout.")
    if destination.exists() or destination == host or host in destination.parents:
        raise ValueError("Choose a new output directory outside the original PoB2 host.")
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="pob2-cn-", dir=destination.parent) as temporary:
        stage = Path(temporary) / "host"
        if source_layout:
            stage.mkdir()
            for directory in ("src", "runtime"):
                shutil.copytree(host / directory, stage / directory, ignore=ignored)
            for filename in HOST_FILES:
                if (host / filename).is_file():
                    shutil.copy2(host / filename, stage / filename)
        else:
            shutil.copytree(host, stage, ignore=ignored)
        program = stage / "src" if source_layout else stage
        plugin = program / "Plugins/Chinese"
        # A repository checkout already contains the standalone plugin sources.
        if plugin.exists() and not source_layout:
            raise ValueError("Use a clean upstream installation as the input.")
        apply_patch(stage, hooks, 1 if source_layout else 2)
        if mechanics:
            apply_patch(stage, mechanics, 1 if source_layout else 2)
        shutil.copytree(chinese, plugin, dirs_exist_ok=True, ignore=ignored)
        if mcp:
            shutil.copytree(mcp / "BuildPlanner", program / "Plugins/BuildPlanner", dirs_exist_ok=True, ignore=ignored)
            shutil.copy2(mcp / "McpServer.py", program / "Plugins/McpServer.py")
        shutil.copy2(version, stage / version.name)
        info = json.loads(version.read_text(encoding="utf-8"))
        # A separate portable copy has no upstream auto-updater to overwrite its adapter.
        manifest = '<?xml version="1.0" encoding="UTF-8"?>\n'
        manifest += f'<PoBVersion><Version number="{info["upstream_release"]}-cn.{info["version"]}" /></PoBVersion>\n'
        (stage / "manifest.xml").write_text(manifest, encoding="utf-8")
        stage.rename(destination)
    return destination


def checkout_runtime(repo):
    integration = repo / "integration/pob2"
    plugins = repo / "src/Plugins"
    version = repo / "VERSION.pob-cn.json"
    hooks, mechanics = (integration / filename for filename in ("host-hooks.patch", "engine-fixes.patch"))
    fingerprint = sha256(version.read_bytes())
    fingerprint.update(subprocess.check_output([
        "git", "-c", f"safe.directory={repo.as_posix()}", "-C", str(repo), "rev-parse", "HEAD:src", "HEAD:runtime",
    ]))
    for patch in (hooks, mechanics):
        raw = patch.read_bytes()
        fingerprint.update(raw)
        for relative in re.findall(rb"(?m)^--- a/(src/[^\r\n]+)$", raw):
            fingerprint.update((repo / relative.decode("utf-8")).read_bytes())
    for path in sorted(plugins.rglob("*")):
        if path.is_file() and "__pycache__" not in path.parts:
            fingerprint.update(path.relative_to(plugins).as_posix().encode("utf-8"))
            fingerprint.update(path.read_bytes())
    destination = repo.parent / "pob2-cn-runtimes" / fingerprint.hexdigest()[:20]
    if not destination.exists():
        try:
            install(repo, destination, plugins / "Chinese", hooks, version, mechanics=mechanics, mcp=plugins)
        except (OSError, ValueError):
            if not (destination / "VERSION.pob-cn.json").is_file():
                raise
    return destination


def main():
    package = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("host", type=Path, help="Clean upstream Windows PoB2 directory")
    parser.add_argument("destination", type=Path, help="New directory for the Chinese edition")
    args = parser.parse_args()
    try:
        result = install(args.host.resolve(), args.destination.resolve(), package / "Plugins/Chinese",
                         package / "host-hooks.patch", package / "VERSION.pob-cn.json")
    except (OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")
    print(result)


if __name__ == "__main__":
    main()
