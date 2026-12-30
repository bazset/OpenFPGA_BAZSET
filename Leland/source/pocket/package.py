# package.py <Desktop> <version> : private Leland Multicore test zip (gen3 + gen4 bitstreams) WITH ROMS
import os, sys, json, glob, zipfile, hashlib, datetime, xml.etree.ElementTree as ET
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); src = os.path.join(root, 'src')
desk, VER = sys.argv[1:]
j = lambda o: json.dumps(o, indent=2); rd = lambda f: open(f, 'rb').read(); A = {"magic": "APF_VER_1"}
C = 'Cores/bazset.Leland/'; ASSETS = 'Assets/leland/bazset.Leland/'
def build(mra):
    r = ET.parse(mra).getroot()
    rom = next(x for x in r.iter('rom') if x.get('index') == '0')
    files = {}
    for z in rom.get('zip').split('|'):
        f = os.path.join(p, 'roms', z)
        if os.path.exists(f):
            with zipfile.ZipFile(f) as zf:
                for i in zf.infolist(): files[i.CRC] = zf.read(i)
    def part(e):
        d = files[int(e.get('crc'), 16)] if e.get('crc') else bytes.fromhex(''.join((e.text or '').split()))
        o = int(e.get('offset', '0'), 0); n = e.get('length'); d = d[o:o + int(n, 0)] if n else d[o:]
        return d * int(e.get('repeat', '1'), 0)
    buf = bytearray()
    for e in rom:
        if e.tag == 'part': buf += part(e)
        elif e.tag == 'interleave':
            w = int(e.get('output')) // 8; lanes = {}
            for q in e:
                l = w - 1 - q.get('map').index('1'); lanes[l] = lanes.get(l, b'') + part(q)
            n = max(map(len, lanes.values())); b = bytearray(n * w)
            for l, d in lanes.items(): b[l:len(d) * w:w] = d
            buf += b
        else: raise SystemExit('unknown tag ' + e.tag)
    return r.findtext('setname'), bytes(buf + bytes(-len(buf) % 4))
files, roms = {}, {}
for m in sorted(glob.glob(os.path.join(src, 'releases', '*.mra'))):
    title = os.path.splitext(os.path.basename(m))[0]
    sn, img = build(m)
    gid = {'offroad': 0, 'offroadt': 1, 'pigout': 2, 'ataxx': 3, 'indyheat': 4, 'brutforc': 5}[sn]
    assert img[:2] == b'\x4c\x01' and img[3] == gid, (title, img[:4].hex())
    assert len(img) == 16 + 0x700000 + (0x100 if sn in ('ataxx', 'indyheat', 'brutforc') else 0x80), (title, hex(len(img)))
    name = title.replace("'", '').replace('!', '')
    roms[sn + '.rom'] = img
    files[ASSETS + name + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": sn + '.rom'}],
        "memory_writes": [], "core_select": {"id": 0 if gid < 3 else 1, "select": True}}})
assert len(roms) == 6
files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": ["leland"], "shortname": "Leland",
    "description": "Leland Multicore", "author": "bazset", "url": "https://github.com/bazset", "version": VER,
    "date_release": datetime.date.today().isoformat()},
    "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
      "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
    "cores": [{"name": "gen3", "id": 0, "filename": "gen3.rbf_r"}, {"name": "gen4", "id": 1, "filename": "gen4.rbf_r"}]}})
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [{"width": 320, "height": 240, "aspect_w": 4, "aspect_h": 3, "rotation": 0, "mirror": 0}],
    "display_modes": [{"id": m} for m in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
    {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "address": "", "nonvolatile": False},
    {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
     "nonvolatile": False, "size_maximum": max(map(len, roms.values()))}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
    {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Gas/Jump/Punch", "pad_btn_a"), ("Nitro/Throw/Dive", "pad_btn_b"),
    ("Coin", "pad_btn_select"), ("Start", "pad_btn_start")])]}]}})
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files['Platforms/leland.json'] = j({"platform": {"category": "Arcade Multi", "name": "Leland Multicore", "year": 1989, "manufacturer": "Leland"}})
files[C+'icon.bin'] = rd(os.path.join(root, '..', 'TECHNOS68K_POCKET', 'pocket', 'branding', 'icon.bin'))
files['Platforms/_images/leland.bin'] = rd(os.path.join(root, 'branding', 'leland.bin'))
assert hashlib.sha256(files[C+'icon.bin']).hexdigest().startswith('a44007aa') and len(files['Platforms/_images/leland.bin']) == 171930
files[C+'info.txt'] = "Leland Multicore (Leland Corporation, 1989)\nFPGA core by BAZSET\n\nPatreon: https://www.patreon.com/bazset\nX: https://x.com/bazset_\n\nHappy Gaming!\n"
files[C+'LICENSE.txt'] = ("Leland core by shimian5: github.com/MiSTer-devel/Arcade-Leland_MiSTer (GPL-3.0-or-later)\n"
    "Analogue Pocket port by bazset.\n\n" + open(os.path.join(src, 'LICENSE'), encoding='utf-8').read())
table = bytes(int(f'{x:08b}'[::-1], 2) for x in range(256))
for h in ('gen3', 'gen4'): files[C+h+'.rbf_r'] = rd(os.path.join(p, 'fpga_'+h, 'output_files', 'ap_core.rbf')).translate(table)
for n, d in roms.items(): files['Assets/leland/common/' + n] = d
out = os.path.join(desk, f'BAZSET_Leland_Multicore_Pocket_{VER}_WITH_ROMS_PRIVATE.zip')
assert not os.path.exists(out), 'refusing to overwrite ' + out
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
with zipfile.ZipFile(out) as z: assert z.testzip() is None
print(out, os.path.getsize(out)); print('\n'.join(sorted(files)))
