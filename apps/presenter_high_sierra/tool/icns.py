import struct
import sys
from pathlib import Path

ENTRIES = [
    ("ic11", 32), ("ic12", 64), ("ic07", 128), ("ic13", 256),
    ("ic08", 256), ("ic14", 512), ("ic09", 512), ("ic10", 1024),
]


def build(source: Path, target: Path) -> None:
    chunks = b""
    for kind, size in ENTRIES:
        data = (source / f"app_icon_{size}.png").read_bytes()
        chunks += kind.encode("ascii") + struct.pack(">I", len(data) + 8) + data
    target.write_bytes(b"icns" + struct.pack(">I", len(chunks) + 8) + chunks)


if __name__ == "__main__":
    build(Path(sys.argv[1]), Path(sys.argv[2]))
