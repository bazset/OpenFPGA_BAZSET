#!/usr/bin/env python3
"""Build Pocket ROM images from your own MAME zips, using the upstream MRAs.
Image = 64 config bytes + 4 DIP bytes + 0x30000 ROM + 4 bytes that force one fixed CRC32.
Usage: build_rom.py <mra_dir> <zip_dir> <out_dir>"""
import sys, zlib, zipfile, pathlib, xml.etree.ElementTree as ET

TARGET_CRC, ROM_LEN = 0x5A5A1234, 0x30000

def forge(data, target):
    tab = [zlib.crc32(bytes([i]), 0xFFFFFFFF) ^ 0xFFFFFFFF for i in range(256)]
    top = {v >> 24: i for i, v in enumerate(tab)}
    reg, idx = target ^ 0xFFFFFFFF, []
    for _ in range(4):
        i = top[reg >> 24]; idx.append(i)
        reg = ((reg ^ tab[i]) << 8) & 0xFFFFFFFF
    reg, out = zlib.crc32(data) ^ 0xFFFFFFFF, bytearray()
    for i in reversed(idx):
        out.append((reg ^ i) & 0xFF)
        reg = tab[i] ^ (reg >> 8)
    return data + bytes(out)

def hexbytes(e): return bytes.fromhex("".join((e.text or "").split()))

def build(mra, zdir):
    root = ET.parse(mra).getroot()
    cfg, rom = b"", bytearray()
    for r in root.findall("rom"):
        if r.get("index") == "1":
            cfg = b"".join(hexbytes(p) for p in r.findall("part"))
        if r.get("index") != "0":
            continue
        names = r.get("zip").split("|")
        zips = [zipfile.ZipFile(zdir / n) for n in names if (zdir / n).exists()]
        if not zips:
            raise FileNotFoundError(names[0])
        for p in r:
            if p.tag != "part":
                raise ValueError(f"unsupported MRA element <{p.tag}>")
            extra = set(p.attrib) - {"crc", "name", "repeat", "offset", "length"}
            if extra:
                raise ValueError(f"unsupported part attributes {extra}")
            if p.get("name"):
                want = int(p.get("crc"), 16)
                hit = next((z.read(i) for z in zips for i in z.infolist() if i.CRC == want), None)
                if hit is None:
                    raise ValueError(f"{p.get('name')} (crc {p.get('crc')}) not found")
                off = int(p.get("offset", "0"), 0)
                rom += hit[off:off + int(p.get("length", str(len(hit))), 0)]
            else:
                rom += hexbytes(p) * int(p.get("repeat", "1"), 0)
    if len(cfg) != 64 or len(rom) > ROM_LEN:
        raise ValueError(f"layout: cfg {len(cfg)} rom {len(rom):#x}")
    sw = root.find("switches")
    dips = [int(x, 16) for x in sw.get("default").split(",")] if sw is not None else []
    dips = bytes((dips + [0xFF] * 4)[:4])
    image = forge(cfg + dips + bytes(rom).ljust(ROM_LEN, b"\0"), TARGET_CRC)
    assert zlib.crc32(image) == TARGET_CRC
    return root.findtext("setname"), image

if __name__ == "__main__":
    mdir, zdir, out = map(pathlib.Path, sys.argv[1:4])
    out.mkdir(parents=True, exist_ok=True)
    for mra in sorted(mdir.rglob("*.mra")):
        if "_artwork" in mra.parts:
            continue
        try:
            name, image = build(mra, zdir)
            (out / f"{name}.rom").write_bytes(image)
            print(f"OK   {name}.rom  {len(image):#x}")
        except (FileNotFoundError, ValueError) as e:
            print(f"SKIP {mra.stem}: {e}")
