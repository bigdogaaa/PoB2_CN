"""Package the checksummed PoB2 CN release ZIP without reading any user's live install."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import tempfile
from zipfile import ZIP_DEFLATED, ZipFile


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def unpack(archive, payload):
    if sha256(archive) != archive.with_suffix(".zip.sha256").read_text("ascii").split()[0]:
        raise ValueError("Portable ZIP checksum mismatch")
    names = set()
    with ZipFile(archive) as z:
        metadata, = [n for n in z.namelist() if n.endswith("/VERSION.pob-cn.json")]
        version = json.loads(z.read(metadata))
        if version["game"] != "poe2" or not re.fullmatch(r"\d+\.\d+\.\d+", version["version"]):
            raise ValueError("Not a PoB2 CN release")
        prefix = "PoB2 CN " + version["version"] + "/"
        for entry in z.infolist():
            name = entry.filename.removeprefix(prefix)
            path = PurePosixPath(name)
            if (name == entry.filename or path.as_posix() != name or path.is_absolute()
                    or re.search(r'[\\:*?"<>|$\x00-\x1f]', name) or ".." in path.parts
                    or {"builds", "__pycache__", "tools", "private", "export"} & set(name.casefold().split("/"))
                    or path.suffix.lower() in {".pyc", ".cfg", ".ini", ".log", ".pobcode"}
                    or (path.suffix.lower() == ".xml" and name != "manifest.xml")
                    or (path.suffix.lower() == ".py" and name != "Plugins/McpServer.py"
                        and path.parent.as_posix() != "Plugins/BuildPlanner")
                    or name.casefold() in names):
                raise ValueError(f"Unexpected release file: {entry.filename!r}")
            names.add(name.casefold())
            target = payload / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(z.read(entry))
    for name in ("Path of Building 2 CN.exe", "LICENSE.md", "Launch.lua", "manifest.xml",
                 "Plugins/Chinese/Data/poe2-zh-CN.json", "Plugins/Chinese/Fonts/OFL.txt",
                 "Plugins/McpServer.py", "Plugins/BuildPlanner/engine.py", "HeadlessWrapper.lua",
                 "lua51.dll", f"TreeData/{version['passive_tree']}/tree.lua"):
        if name.casefold() not in names:
            raise ValueError("Missing " + name)
    readme = payload / "README.md"
    text = readme.read_text("utf-8").replace("便携版。解压后打开", "安装版。在开始菜单选择 PoB2 CN，或打开安装目录下的")
    text = text.replace("解压目录，请选择可写的文件夹", "安装目录，卸载时保留").replace("实际解压路径", "实际安装路径")
    readme.write_text(text, encoding="utf-8", newline="\n")
    return version["version"]


def build(archive, compiler):
    with tempfile.TemporaryDirectory(prefix="pob2-setup-", dir=archive.parent) as folder:
        work = Path(folder)
        payload = work / "payload"
        version = unpack(archive, payload)
        output = archive.parent / f"PoB2_CN-{version}-Setup.exe"
        files = sorted(p.relative_to(payload) for p in payload.rglob("*") if p.is_file())
        directories = {d for p in files for d in p.parents if d != Path(".")}
        # Uninstall only the release payload. Never delete builds or settings recursively.
        commands = [f'Delete "$INSTDIR\\{p}"' for p in files]
        commands.extend(f'RMDir "$INSTDIR\\{d}"' for d in sorted(directories, key=lambda d: (-len(d.parts), str(d))))
        (work / "remove.nsh").write_text("\n".join(commands) + "\n", encoding="utf-8-sig")
        size = sum((payload / p).stat().st_size for p in files)
        # Extract Windows x64 libraries in a native 64-bit process.
        csc = Path(os.environ["SystemRoot"]) / "Microsoft.NET/Framework64/v4.0.30319/csc.exe"
        subprocess.run([str(csc), "/nologo", "/platform:x64", "/target:winexe", "/optimize+",
                        "/reference:System.IO.Compression.dll", "/reference:System.IO.Compression.FileSystem.dll",
                        "/reference:Microsoft.CSharp.dll", f"/out:{work / 'InstallPoB2.exe'}",
                        str(Path(__file__).with_name("InstallPoB2.cs"))], check=True)
        with ZipFile(work / "app.zip", "w", compression=ZIP_DEFLATED, compresslevel=4) as package:
            for path in files:
                package.write(payload / path, path.as_posix())
        subprocess.run([str(compiler), "/V2", "/INPUTCHARSET", "UTF8", f"/DWORK={work}", f"/DVER={version}",
                        f"/DSIZE_KB={(size + 1023) // 1024}", str(Path(__file__).with_name("pob2-windows.nsi"))],
                       check=True)
        (work / "PoB2Installer.exe").replace(output)
    digest = sha256(output)
    output.with_suffix(".exe.sha256").write_text(f"{digest}  {output.name}\n", encoding="ascii")
    print(output, len(files), digest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("portable", type=Path)
    parser.add_argument("--makensis", required=True, type=Path)
    args = parser.parse_args()
    build(args.portable.resolve(), args.makensis.resolve())
