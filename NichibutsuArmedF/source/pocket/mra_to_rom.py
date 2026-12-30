# mra_to_rom.py : assemble every ArmedF MRA from the local ROM zips (runs on the owner's PC)
import os, glob, zipfile, hashlib, xml.etree.ElementTree as ET
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
rel = os.path.join(root, 'upstream', 'releases'); roms = r'C:\Users\bazba\Desktop\MisterCores\Shared Resources\roms'
os.makedirs(os.path.join(root, 'pocket', 'roms'), exist_ok=True)
pool = {}
for z in glob.glob(roms + r'\*.zip'):
    if os.path.basename(z).lower().startswith(('armedf', 'cclimbr', 'kozure', 'legion', 'skyrobo', 'bigfght', 'terraf')):
        with zipfile.ZipFile(z) as f:
            for i in f.infolist(): pool[i.CRC] = f.read(i)
for m in sorted(glob.glob(rel + r'\**\*.mra', recursive=True)):
    r = ET.fromstring(open(m, encoding='utf-8-sig').read().replace(' & ', ' &amp; '))
    rom = next(x for x in r.findall('rom') if x.get('index') == '0')
    out = bytearray(); miss = []; marks = []
    def part(p):
        if p.get('crc'):
            c = int(p.get('crc'), 16)
            if c not in pool: miss.append(p.get('name') + ' ' + p.get('crc')); return b'\0\0'
            d = pool[c]
        else: d = bytes.fromhex(''.join((p.text or '').split()))
        if p.get('offset'): d = d[int(p.get('offset'), 0):]
        if p.get('length'): d = d[:int(p.get('length'), 0)]
        return d * int(p.get('repeat', '1'), 0)
    for c in rom:
        start = len(out)
        if c.tag == 'part': out += part(c)
        elif c.tag == 'interleave':
            ps = [(part(p), p.get('map')) for p in c]; w = int(c.get('output')) // 8
            b = bytearray(max(len(d) for d, _ in ps) * w)
            for d, mp in ps: b[w - 1 - mp.index('1')::w] = d.ljust(len(b) // w, b'\0')
            out += b
        elif c.tag == 'patch':
            o = int(c.get('offset'), 0); d = bytes.fromhex(''.join(c.text.split())); out[o:o + len(d)] = d
        else: miss.append('TAG ' + c.tag)
        if c.tag != 'patch':
            n = [p.get('name') for p in c.iter('part') if p.get('name')]
            marks.append((start, len(out) - start, n[0] if n else 'fill'))
    sn = r.findtext('setname')
    cfg = next(x for x in r.findall('rom') if x.get('index') == '1').findtext('part').strip()
    print(sn, 'len', hex(len(out)), 'md5ok', hashlib.md5(out).hexdigest() == (rom.get('md5') or '').lower(), 'pcb', cfg,
          r.findtext('rotation'), 'missing', miss)
    if not miss:
        open(os.path.join(root, 'pocket', 'roms', sn + '.raw'), 'wb').write(out)
        # Pocket .rom: board type at 0, MRA default DIP bytes at 96, image at 128
        h = bytearray(128); h[0] = int(cfg, 16)
        d = [int(v, 16) for v in r.find('switches').get('default').split(',')]; h[96:96 + len(d)] = bytes(d)
        # factory defaults where the MRA differs from MAME: cabinet upright, Legion's debug/cheat switch off,
        # Kozure Ookami demo sounds on
        if sn.startswith('legion'): h[96] |= 0x80   # Legion: bit 5 is unused (not cabinet), bit 7 off
        else: h[96] &= ~0x20 & 0xff
        if sn == 'kozure': h[96] &= ~0x10 & 0xff
        open(os.path.join(root, 'pocket', 'roms', sn + '.rom'), 'wb').write(h + out)
        print('    header pcb', h[0], 'dips', h[96:98].hex(), 'reset vectors', out[0:8].hex())
        print('   ' + ' '.join(f'{s:06x}+{l:x}:{n}' for s, l, n in marks if n != 'fill'))
