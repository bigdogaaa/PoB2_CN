"""Build a combined Windows portable and a separate Chinese plugin ZIP."""
import argparse
from hashlib import file_digest
import json
from pathlib import Path
import subprocess
import sys
import tempfile
from zipfile import ZIP_DEFLATED, ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pob2_install import checkout_runtime


def make_archive(output, entries):
    pending = output.with_suffix(".zip.tmp")
    with ZipFile(pending, "w", compression=ZIP_DEFLATED, compresslevel=4) as archive:
        for name, path in sorted(entries.items()):
            archive.write(path, name)
    with ZipFile(pending) as archive:
        bad_file = archive.testzip()
        if bad_file:
            raise ValueError(f"Archive checksum failed for {bad_file}")
    pending.replace(output)
    with output.open("rb") as handle:
        digest = file_digest(handle, "sha256").hexdigest()
    output.with_suffix(".zip.sha256").write_text(f"{digest}  {output.name}\n", encoding="ascii")
    print(output)


def build(repo, output):
    version_path = repo / "VERSION.pob-cn.json"
    version = json.loads(version_path.read_text(encoding="utf-8"))["version"]
    source = checkout_runtime(repo)
    relative_paths = subprocess.check_output([
        "git", "-c", f"safe.directory={repo.as_posix()}", "-C", str(repo), "ls-files", "-z", "--", "src", "runtime",
    ], encoding="utf-8").strip("\0").split("\0")
    root = f"PoB2 CN {version}"
    portable, plugin = {}, {}
    # Bundle new translation modules even when building from a working copy.
    translations = {p.relative_to(repo).as_posix() for p in (repo / "src/Plugins/Chinese").glob("*Labels.lua")}
    for path in set(relative_paths) | translations:
        if path.startswith("src/Export/") or path == "src/LaunchInstall.lua" or not (source / path).is_file():
            continue
        if path.endswith((".scm", ".stats.out", ".bat", "/missingStats.txt", "/log_lines_extract.txt")):
            continue
        target = path.split("/", 1)[1]
        if target == "Path{space}of{space}Building-PoE2.exe":
            target = "Path of Building 2 CN.exe"
        portable[f"{root}/{target}"] = source / path
        if target.startswith("Plugins/Chinese/"):
            plugin[target] = repo / path
    for name in ("LICENSE.md", "changelog.txt", "help.txt", "manifest.xml", "VERSION.pob-cn.json"):
        portable[f"{root}/{name}"] = source / name
    portable[f"{root}/README.md"] = repo / "docs/pob2-cn.md"
    plugin.update({
        "VERSION.pob-cn.json": version_path,
        "install.py": repo / "tools/pob2_install.py",
        "host-hooks.patch": repo / "integration/pob2/host-hooks.patch",
        "README.md": repo / "docs/pob2-plugin.md",
        "LICENSE.md": repo / "LICENSE.md",
    })
    output.mkdir(parents=True, exist_ok=True)
    make_archive(output / f"PoB2_CN-{version}-Localization.zip", plugin)
    from cnupdate.package import prepare, update_archive
    with tempfile.TemporaryDirectory(dir=output) as tmp:
        files = {key.removeprefix(root + "/"): path for key, path in portable.items()}
        prepare(files,Path(tmp))
        update_archive(files,output)
        make_archive(output / f"PoB2_CN-{version}-Portable.zip", {root+"/"+n: p for n,p in files.items()})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    options = parser.parse_args()
    build(Path(__file__).resolve().parents[1], options.output.resolve())
