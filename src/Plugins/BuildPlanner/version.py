import json
from pathlib import Path

program = Path(__file__).resolve().parents[2]
manifest = program / "VERSION.pob-cn.json"
if not manifest.is_file():
    manifest = program.parent / manifest.name
METADATA = json.loads(manifest.read_text(encoding="utf-8"))
VERSION = METADATA["version"]
