#!/usr/bin/env python3
"""Convert an LC-3 .obj file to a $readmemh-compatible .mem file."""
import sys

src, dst = sys.argv[1], sys.argv[2]
data = open(src, "rb").read()

words = [(data[i] << 8) | data[i + 1] for i in range(0, len(data) - 1, 2)]
origin, program = words[0], words[1:]

with open(dst, "w") as f:
    f.write(f"@{origin:04X}\n")      # load starting at the .ORIG address
    for w in program:
        f.write(f"{w:04X}\n")