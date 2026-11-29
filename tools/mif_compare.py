#!/usr/bin/env python3
"""Compares the contents of two Quartus .mif memory images word by word.

    mif_compare.py A.mif B.mif

Only the stored words matter: the DEPTH header and words left at zero are
ignored, so an image built for the real 20 KiB ROM compares equal to the 2019
image, which declared a 64 KiB depth. Exit status 0 if equal.
"""
import re
import sys

LINE = re.compile(r"^\s*([0-9A-Fa-f]+)\s*:\s*([0-9A-Fa-f]+)\s*;")


def words(path):
    out = {}
    with open(path, encoding="latin-1") as f:
        for line in f:
            m = LINE.match(line)
            if m and int(m.group(2), 16):
                out[int(m.group(1), 16)] = int(m.group(2), 16)
    return out


a, b = words(sys.argv[1]), words(sys.argv[2])
diff = sorted(k for k in a.keys() | b.keys() if a.get(k) != b.get(k))
if diff:
    for k in diff[:10]:
        print(f"  word {k:#06x}: {a.get(k, 0):08x} != {b.get(k, 0):08x}")
    print(f"{sys.argv[1]} and {sys.argv[2]} differ in {len(diff)} words")
    sys.exit(1)
print(f"identical: {len(a)} words ({sys.argv[2]})")
