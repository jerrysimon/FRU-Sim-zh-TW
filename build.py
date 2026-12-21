"""Build the Traditional Chinese FRU Sim distribution from the upstream v1.8 Windows ZIP."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import struct
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parent
UPSTREAM_SHA256 = "29e2238f0336f31fd23b7bce8f5d807dcc7f077ee37d1795a8079b232a16ed03"
ENTRY = struct.Struct("<QQ16sI")


def sha256(path):
    with path.open("rb") as file:
        return hashlib.file_digest(file, "sha256").hexdigest()


def align(file, block_size):
    file.write(bytes((-file.tell()) % block_size))


def patch_resources(path):
    manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
    with path.open("r+b") as pack:
        magic, version, major, minor, _, flags, base, directory = struct.unpack(
            "<4sIIIIIQQ", pack.read(40)
        )
        if (magic, version, major, minor, flags) != (b"GDPC", 4, 4, 7, 2):
            raise ValueError("Unexpected Godot resource pack format")
        pack.seek(directory)
        count = struct.unpack("<I", pack.read(4))[0]
        entries = {}
        for _ in range(count):
            size = struct.unpack("<I", pack.read(4))[0]
            name = pack.read(size).rstrip(b"\0").decode("utf-8")
            entries[name] = ENTRY.unpack(pack.read(ENTRY.size))

        def add_resource(name, data):
            align(pack, 16)
            entries[name] = (pack.tell() - base, len(data), hashlib.md5(data).digest(), 0)
            pack.write(data)

        pack.seek(directory)
        for name in manifest["files"]:
            if name.endswith(".gd"):
                compiled = entries.pop(name + "c")
                del entries[name + ".remap"]
                if name in manifest.get("extends_compiled", []):
                    # Keep the original at a distinct Godot script path for super().
                    parent = name.removesuffix(".gd") + "_upstream.gd"
                    entries[parent + "c"] = compiled
                    remap = f'[remap]\n\npath="res://{parent}c"\n'
                    add_resource(parent + ".remap", remap.encode("utf-8"))
            add_resource(name, (ROOT / "patch" / name).read_bytes())

        align(pack, 16)
        new_directory = pack.tell()
        pack.write(struct.pack("<I", len(entries)))
        for name, entry in sorted(entries.items()):
            encoded = name.encode("utf-8")
            encoded += bytes((-len(encoded)) % 4)
            pack.write(struct.pack("<I", len(encoded)))
            pack.write(encoded)
            pack.write(ENTRY.pack(*entry))
        pack.truncate()
        pack.seek(32)
        pack.write(struct.pack("<Q", new_directory))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("upstream_zip", type=Path)
    parser.add_argument("--out", type=Path, default=ROOT / "dist" / "FRU-Sim")
    args = parser.parse_args()
    if sha256(args.upstream_zip) != UPSTREAM_SHA256:
        parser.error("Expected the unmodified fru-sim-1.8.0.zip from WCGH/FRU-Sim tag v1.8")
    target = args.out.resolve()
    if target.exists():
        parser.error(f"Choose a new output directory: {target}")
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target.parent) as temp:
        stage = Path(temp) / "FRU-Sim"
        stage.mkdir()
        with zipfile.ZipFile(args.upstream_zip) as upstream:
            for name in ("fru-sim.exe", "fru-sim.pck"):
                with upstream.open(name) as original, (stage / name).open("wb") as output:
                    shutil.copyfileobj(original, output)
        patch_resources(stage / "fru-sim.pck")
        for name in ("override.cfg", "場標12.json", "使用說明.md", "GLOSSARY.md"):
            shutil.copyfile(ROOT / name, stage / name)
        stage.rename(target)
    print(target / "fru-sim.exe")


if __name__ == "__main__":
    main()

