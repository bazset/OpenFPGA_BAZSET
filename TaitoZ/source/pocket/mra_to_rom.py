#!/usr/bin/env python3
"""mra_to_rom.py game.mra romdir out.rom : build the index-0 image (CRC checked, region table checked)."""
import os, sys, zipfile, zlib, xml.etree.ElementTree as ET

def build(mra, romdir):
    rom = next(r for r in ET.parse(mra).getroot().iter('rom') if r.get('index') == '0')
    files = {}
    for z in rom.get('zip').split('|'):
        p = os.path.join(romdir, z)
        if os.path.exists(p):
            with zipfile.ZipFile(p) as f:
                for i in f.infolist():
                    d = f.read(i); files.setdefault(zlib.crc32(d), d)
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
            block, count = None, None
            for p in e:
                m = p.get('map'); assert len(m) == w, m
                # digit k in a lane (rightmost is lane 0) = byte k of each group this part supplies
                lanes = {w - 1 - i: int(c) - 1 for i, c in enumerate(m) if c != '0'}
                size = max(lanes.values()) + 1
                d = part(p); groups = len(d) // size
                assert len(d) == groups * size
                if block is None: block, count = bytearray(groups * w), groups
                assert groups == count, p.get('name')
                for lane, src in lanes.items(): block[lane::w] = d[src::size]
            buf += block
        else:
            sys.exit('unhandled tag ' + e.tag)
    # walk the region table as the loader does: it must end exactly at the end of the image
    pos, region, seen = 2, 0, []
    while pos < len(buf):
        i = buf[pos]; region = region + 1 if i == 0xff else i & 15
        size = int.from_bytes(buf[pos + 1:pos + 4], 'big'); pos += 4 + size
        seen.append((region, size))
    assert pos == len(buf) and all(r < 11 for r, _ in seen), seen[:12]
    buf += bytes(-len(buf) % 4)
    return bytes(buf), seen

if __name__ == '__main__':
    mra, romdir, out = sys.argv[1:]
    data, seen = build(mra, romdir)
    open(out, 'wb').write(data)
    print(f"{out}: {len(data)} bytes, regions {seen}")
