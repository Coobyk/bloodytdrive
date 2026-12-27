#!/usr/bin/env python3
"""Mark a Windows PE executable as a GUI-subsystem app (no console window).

Blood 0.0.20 links executables with the console subsystem and its package
manifest refuses linker flags, so the UI build patches the optional header's
Subsystem field after linking.  A console-subsystem main() runs unchanged under
the Windows GUI subsystem; it simply never gets a console window.
"""

import struct
import sys

IMAGE_SUBSYSTEM_WINDOWS_GUI = 2


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: windows_gui_subsystem.py <exe>", file=sys.stderr)
        return 2

    path = sys.argv[1]
    data = bytearray(open(path, "rb").read())

    if data[:2] != b"MZ":
        print(f"{path}: not a PE file (no MZ header)", file=sys.stderr)
        return 1
    pe_offset = struct.unpack_from("<I", data, 0x3C)[0]
    if data[pe_offset:pe_offset + 4] != b"PE\0\0":
        print(f"{path}: invalid PE signature", file=sys.stderr)
        return 1

    optional = pe_offset + 24
    magic = struct.unpack_from("<H", data, optional)[0]
    if magic not in (0x10B, 0x20B):
        print(f"{path}: unknown optional header magic 0x{magic:04x}", file=sys.stderr)
        return 1

    subsystem_offset = optional + 68
    old = struct.unpack_from("<H", data, subsystem_offset)[0]
    struct.pack_into("<H", data, subsystem_offset, IMAGE_SUBSYSTEM_WINDOWS_GUI)
    open(path, "wb").write(data)
    print(f"{path}: subsystem {old} -> {IMAGE_SUBSYSTEM_WINDOWS_GUI}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
