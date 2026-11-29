#!/usr/bin/env python3
"""Software workaround for the EV19 LHU erratum (2026).

The control store encodes LHU with word size instead of half-word size
(hardware/Bloques/Decode/ControlStore.vhd, entry 14), so `lhu` returns the
wrong value or stalls the core. The 2019 firmware happens to contain no `lhu`;
the benchmarks do. This filter rewrites compiler-generated assembly:

    lhu  rd, off(rs)   ->   lh   rd, off(rs)
                            slli rd, rd, 16
                            srli rd, rd, 16

usage: lhu_workaround.py IN.s OUT.s
"""
import re
import sys

LHU = re.compile(r"^(\s*)lhu\s+(\w+)\s*,\s*([^\s#]+)\s*(#.*)?$")

src, dst = sys.argv[1], sys.argv[2]
out = []
n = 0
with open(src, encoding="utf-8") as f:
    for line in f:
        m = LHU.match(line.rstrip("\n"))
        if m:
            ind, rd, mem = m.group(1) or "\t", m.group(2), m.group(3)
            out.append(f"{ind}lh\t{rd},{mem}\t# EV19 LHU erratum workaround\n")
            out.append(f"{ind}slli\t{rd},{rd},16\n")
            out.append(f"{ind}srli\t{rd},{rd},16\n")
            n += 1
        else:
            out.append(line)
with open(dst, "w", encoding="utf-8", newline="\n") as f:
    f.writelines(out)
