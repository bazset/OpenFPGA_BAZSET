#!/usr/bin/env python3
"""mra_to_rom.py game.mra romdir... out.rom : build the index-0 image (CRC checked)."""
import sys, zipfile, zlib, xml.etree.ElementTree as ET
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from mra import parse
mra, *dirs, out = sys.argv[1:]
rom = next(r for r in parse(mra).iter('rom') if r.get('index') == '0')
files = {}
import os
for z in rom.get('zip').split('|'):
    for d in dirs:
        p = os.path.join(d, z)
        if os.path.exists(p):
            with zipfile.ZipFile(p) as f:
                for i in f.infolist():
                    files.setdefault(i.CRC, f.read(i))
def part(e):
    if e.get('crc'):
        d = files.get(int(e.get('crc'), 16))
        if d is None: sys.exit(f"missing {e.get('name')} crc {e.get('crc')}")
    else:
        d = bytes.fromhex(''.join((e.text or '').split()))
    o = int(e.get('offset', '0'), 0); n = e.get('length')
    d = d[o:o + int(n, 0)] if n else d[o:]
    return d * int(e.get('repeat', '1'), 0)
buf = bytearray()
for e in rom:
    if e.tag == 'part': buf += part(e)
    elif e.tag == 'interleave':
        w = int(e.get('output')) // 8
        lanes = {}
        for p in e:
            m = p.get('map'); d = part(p)
            k = max(int(c) for c in m)          # bytes taken from this part per output word
            for lane in range(w):
                c = int(m[w - 1 - lane])
                if c: lanes[lane] = lanes.get(lane, b'') + d[c - 1::k]
        n = max(map(len, lanes.values()))
        block = bytearray(n * w)
        for lane, d in lanes.items(): block[lane:len(d) * w:w] = d
        buf += block
buf += bytes(-len(buf) % 4)
open(out, 'wb').write(buf)
print(f"{out}: {len(buf)} bytes")
