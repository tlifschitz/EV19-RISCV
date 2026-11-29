#!/usr/bin/env python3
"""Convert sections of a RISC-V ELF into an Intel/Altera .mif memory image.

Replaces the 2019 flow `objcopy -O ihex --reverse-bytes=4` + `hex2mif.exe`
(whose source was lost) and produces byte-identical output to it.

    elf2mif.py app.elf ROM.mif --sections .text --base 0x00000000 --depth 5120
    elf2mif.py app.elf RAM.mif --sections .data --base 0x02000000 --depth 1024

--depth is in 32-bit words (on-chip memory size in bytes / 4).
Only the standard library is used, so it runs anywhere Python 3.6+ does.
"""
import argparse
import struct
import sys

SHT_NOBITS = 8


def read_sections(path):
    with open(path, "rb") as f:
        elf = f.read()
    if elf[:4] != b"\x7fELF" or elf[4] != 1 or elf[5] != 1:
        sys.exit(f"{path}: not a 32-bit little-endian ELF")
    shoff, = struct.unpack_from("<I", elf, 0x20)
    shentsize, shnum, shstrndx = struct.unpack_from("<HHH", elf, 0x2E)
    headers = [struct.unpack_from("<IIIIIIIIII", elf, shoff + i * shentsize)
               for i in range(shnum)]
    strtab_off = headers[shstrndx][4]

    def name(off):
        end = elf.index(b"\0", strtab_off + off)
        return elf[strtab_off + off:end].decode()

    sections = {}
    for (nm, typ, _flags, addr, off, size, *_rest) in headers:
        data = b"" if typ == SHT_NOBITS else elf[off:off + size]
        sections[name(nm)] = (addr, data)
    return sections


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("elf")
    ap.add_argument("mif")
    ap.add_argument("--sections", nargs="+", required=True)
    ap.add_argument("--base", type=lambda s: int(s, 0), required=True,
                    help="bus address of word 0 of the memory")
    ap.add_argument("--depth", type=int, required=True, help="memory depth in 32-bit words")
    a = ap.parse_args()

    sections = read_sections(a.elf)
    words = {}
    for sname in a.sections:
        if sname not in sections:
            sys.exit(f"{a.elf}: no section {sname}")
        addr, data = sections[sname]
        if addr % 4:
            sys.exit(f"{sname} at 0x{addr:08x} is not word aligned")
        data += b"\0" * (-len(data) % 4)
        for i in range(0, len(data), 4):
            index = (addr - a.base + i) // 4
            if not 0 <= index < a.depth:
                sys.exit(f"{sname}: address 0x{addr + i:08x} is outside the "
                         f"{a.depth}-word memory at 0x{a.base:08x} (program too big?)")
            words[index] = struct.unpack_from("<I", data, i)[0]

    lines = ["WIDTH = 32;", f"DEPTH = {a.depth};", "ADDRESS_RADIX=HEX;",
             "DATA_RADIX=HEX;", "CONTENT BEGIN"]
    lines += [f"\t{i:X} : {w:08x};" for i, w in sorted(words.items())]
    lines.append("END;")
    with open(a.mif, "w", newline="") as f:
        f.write("\r\n".join(lines))
    used = len(words) * 4
    print(f"{a.mif}: {used} / {a.depth * 4} bytes ({100 * used / (a.depth * 4):.1f}%)")


if __name__ == "__main__":
    main()
