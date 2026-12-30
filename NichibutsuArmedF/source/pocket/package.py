# package.py <Desktop> <version> : private Nichibutsu M68000 Multicore test zip WITH ROMS
import os, sys, json, zipfile, hashlib, datetime, xml.etree.ElementTree as ET
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); up = os.path.join(root, 'upstream')
import glob
def mras():
    return sorted(glob.glob(os.path.join(up, 'releases', '**', '*.mra'), recursive=True))
desk, VER = sys.argv[1:]
CORE, PLAT = 'bazset.ArmedF', 'armedf'
C = f'Cores/{CORE}/'; ASSETS = f'Assets/{PLAT}/{CORE}/'; A = {"magic": "APF_VER_1"}
j = lambda o: json.dumps(o, indent=2)
rd = lambda f: open(f, 'rb').read()
rbf = rd(os.path.join(p, 'fpga', 'output_files', 'ap_core.rbf')).translate(bytes(int(f'{x:08b}'[::-1], 2) for x in range(256)))
M = mras(); assert len(M) == 12, len(M)
files, roms, report = {}, {}, []
for m in M:
    title = os.path.basename(m)[:-4]
    r = ET.fromstring(open(m, encoding='utf-8-sig').read().replace(' & ', ' &amp; '))
    sn = r.findtext('setname'); assert sn + '.rom' not in roms
    img = rd(os.path.join(p, 'roms', sn + '.rom')); assert len(img) == 128 + 0x194000, sn
    roms[sn + '.rom'] = img
    sw = r.find('switches'); d = [int(v, 16) for v in sw.get('default').split(',')]
    d = list(img[96:96 + len(d)])
    val = int.from_bytes(img[96:100], 'little'); newdef = ','.join(f'{v:02x}' for v in d); dec = []
    for dp in sw.findall('dip'):
        bits = [int(b) for b in dp.get('bits').split(',')]; lo, hi = bits[0], bits[-1]
        ids = dp.get('ids').split(','); k = (val >> lo) & ((1 << (hi - lo + 1)) - 1)
        vals = [int(v) for v in dp.get('values').split(',')] if dp.get('values') else list(range(len(ids)))
        dec.append(f"{dp.get('name')}={ids[vals.index(k)] if k in vals else '?' + str(k)}")
    report.append(f"{sn:11} pcb {img[0]} dips {img[96]:02X},{img[97]:02X}  " + '; '.join(dec))
    sub = 'Alternatives/' if '_alternatives' in m else ''
    files[ASSETS + sub + title + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": sn + '.rom'}], "memory_writes": []}})
    mra = rd(m); old = ('default="' + sw.get('default') + '"').encode(); assert mra.count(old) >= 1, title
    files[ASSETS + sub + title + '.mra'] = mra.replace(old, ('default="' + newdef + '"').encode(), 1)
files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": [PLAT], "shortname": "ArmedF",
   "description": "Armed F Multicore", "author": "bazset", "url": "https://github.com/bazset", "version": VER,
   "date_release": datetime.date.today().isoformat()},
   "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
     "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
   "cores": [{"name": "armedf", "id": 0, "filename": "armedf.rbf_r"}]}})
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [
   {"width": w, "height": h, "aspect_w": 4, "aspect_h": 3, "rotation": rot, "mirror": 0}
   for w, h in ((320, 240), (288, 224)) for rot in (0, 270)],
   "display_modes": [{"id": m} for m in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
   {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "nonvolatile": False},
   {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
    "nonvolatile": False, "size_maximum": max(map(len, roms.values()))}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
   {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Button 1", "pad_btn_a"), ("Button 2", "pad_btn_b"), ("Button 3", "pad_btn_x"), ("Button 4", "pad_btn_y"),
   ("Coin", "pad_btn_select"), ("Start", "pad_btn_start"), ("2P Start", "pad_trig_r"), ("Pause", "pad_trig_l")])]}]}})
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files[f'Platforms/{PLAT}.json'] = j({"platform": {"category": "Arcade Multi", "name": "Armed F Multicore", "year": 1988, "manufacturer": "Nichibutsu"}})
files[C+'icon.bin'] = rd(os.path.join(p, 'branding', 'icon.bin'))
files[f'Platforms/_images/{PLAT}.bin'] = rd(os.path.join(p, 'branding', 'platform_art.bin'))
assert hashlib.sha256(files[C+'icon.bin']).hexdigest().startswith('a44007aa') and len(files[f'Platforms/_images/{PLAT}.bin']) == 171930
files[C+'info.txt'] = ("Armed F Multicore\nArmed F, Terra Force, Legion, Kozure Ookami, Crazy Climber 2, Big Fighter\n"
                       "Pocket core by BAZSET\n\nCrazy Climber 2: right stick is on the face buttons (X up, B down, Y left, A right).\n\n"
                       "Patreon: https://www.patreon.com/bazset\nX: https://x.com/bazset_\n\nHappy Gaming!\n")
files[C+'LICENSE.txt'] = ("Armed F FPGA core: Darren Olafson (va7deo) and atrac17. github.com/va7deo/ArmedF (GPL-2.0).\n"
    "Analogue Pocket port by bazset.\nfx68k (C) Jorge Cwik, GPL-3.0. jtopl and jtframe (C) Jose Tejada, GPL-3.0. "
    "T80 (C) Daniel Wallner and others, T80 licence. mc8051 (C) Oregano Systems, LGPL.\n\n"
    + open(os.path.join(up, 'LICENSE'), encoding='utf-8', errors='replace').read())
out = os.path.join(desk, f'BAZSET_ArmedF_Multicore_Pocket_{VER}_WITH_ROMS_PRIVATE.zip')
assert not os.path.exists(out), 'refusing to overwrite ' + out
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
    z.writestr(C + 'armedf.rbf_r', rbf)
    for n, d in roms.items(): z.writestr(f'Assets/{PLAT}/common/' + n, d)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
open(os.path.join(p, 'dip_report.txt'), 'w').write('\n'.join(report) + '\n')
print(out, len(roms), 'games', os.path.getsize(out))
