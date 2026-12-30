# Shared by package.py and the simulation: parse the upstream MRA and build the Pocket .rom image.
import re, glob, os, zipfile, xml.etree.ElementTree as ET
CFG_LEN, DIP_AT, IMG_AT = 128, 128, 160
DIP_POWERUP = [0xFF, 0xFF, 0xFF, 0xFF, 0, 0, 0, 0]          # upstream dip_sw[] initial value
def mra_text(path):
    t = open(path, encoding='utf-8', errors='replace').read()
    return re.sub(r'&(?!\w+;|#\d+;)', '&amp;', t)
def mra_list(rel):
    e = glob.escape(rel)
    return sorted(glob.glob(os.path.join(e, '*.mra'))) + sorted(glob.glob(os.path.join(e, '_alternatives', '**', '*.mra'), recursive=True))
def assemble(rom, dirs):
    files = {}
    for z in (rom.get('zip') or '').split('|'):
        for d in dirs:
            p = os.path.join(d, z)
            if z and os.path.isfile(p):
                with zipfile.ZipFile(p) as f:
                    for i in f.infolist(): files.setdefault(i.CRC, f.read(i))
    def part(e):
        if e.get('crc'):
            d = files.get(int(e.get('crc'), 16))
            if d is None: raise KeyError(f"{rom.get('zip')}: missing {e.get('name')} crc {e.get('crc')}")
        else:
            d = bytes.fromhex(''.join((e.text or '').split()))
        o = int(e.get('offset', '0'), 0); n = e.get('length')
        d = d[o:o + int(n, 0)] if n else d[o:]
        return d * int(e.get('repeat', '1'), 0)
    buf = bytearray()
    for e in rom:
        if e.tag == 'part': buf += part(e)
        elif e.tag == 'interleave':
            w = int(e.get('output')) // 8; lanes = {}
            for p in e:
                lane = w - 1 - p.get('map').index('1')
                lanes[lane] = lanes.get(lane, b'') + part(p)
            n = max(map(len, lanes.values())); block = bytearray(n * w)
            for lane, d in lanes.items(): block[lane:len(d) * w:w] = d
            buf += block
        else: raise ValueError(e.tag)
    return bytes(buf)
def defaults(root):
    sw = root.find('switches')
    d = [int(v, 16) for v in sw.get('default').split(',')] if sw is not None and sw.get('default') else []
    return (d + DIP_POWERUP[len(d):])[:8]
def twin(root):
    b = root.find('buttons'); return bytes([int(b is not None and 'R Right' in b.get('names', ''))])
def image(root, dirs):
    roms = {r.get('index'): r for r in root.findall('rom') if r.get('index') in ('0', '1')}
    cfg = bytes.fromhex(''.join(roms['1'].findtext('part').split()))
    assert len(cfg) <= CFG_LEN, len(cfg)
    main = assemble(roms['0'], dirs)
    img = (cfg.ljust(DIP_AT, b'\0') + bytes(defaults(root)) + twin(root)).ljust(IMG_AT, b'\0') + main
    return img + bytes(-len(img) % 4)
def dip_labels(root, dips):
    v = int.from_bytes(bytes(dips), 'little'); out = []
    for dip in (root.find('switches').findall('dip') if root.find('switches') is not None else []):
        b = [int(i) for i in dip.get('bits').split(',')]; lo, hi = b[0], b[-1]
        val = (v >> lo) & ((1 << (hi - lo + 1)) - 1); ids = dip.get('ids').split(',')
        vals = [int(i, 0) for i in dip.get('values').split(',')] if dip.get('values') else list(range(len(ids)))
        out.append((dip.get('name'), ids[vals.index(val)] if val in vals else '?%d' % val))
    return out
