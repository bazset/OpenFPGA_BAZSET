# package.py <Desktop> <version> : private Nichibutsu M68000 Multicore test zip WITH ROMS
import os, sys, json, zipfile, hashlib, datetime, xml.etree.ElementTree as ET
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); up = os.path.join(root, 'upstream')
sys.path.insert(0, os.path.join(root, 'sim'))
from runsim import mras, build
desk, VER = sys.argv[1:]
CORE, PLAT = 'bazset.NichibutsuM68000', 'nichibutsu68k'
C = f'Cores/{CORE}/'; ASSETS = f'Assets/{PLAT}/{CORE}/'; A = {"magic": "APF_VER_1"}
j = lambda o: json.dumps(o, indent=2)
rd = lambda f: open(f, 'rb').read()
rbf = rd(os.path.join(p, 'fpga', 'output_files', 'ap_core.rbf')).translate(bytes(int(f'{x:08b}'[::-1], 2) for x in range(256)))
M = mras(); assert len(M) == 10, len(M)
files, roms, report = {}, {}, []
for m in M:
    title = os.path.basename(m)[:-4]
    sn, img = build(m); assert sn not in roms; roms[sn + '.rom'] = img
    r = ET.fromstring(open(m, encoding='utf-8-sig').read().replace(' & ', ' &amp; '))
    sw = r.find('switches'); d = [int(v, 16) for v in sw.get('default').split(',')]
    assert list(img[96:96 + len(d)]) == d, title
    val = int.from_bytes(img[96:100], 'little'); dec = []
    for dp in sw.findall('dip'):
        bits = [int(b) for b in dp.get('bits').split(',')]; lo, hi = bits[0], bits[-1]
        ids = dp.get('ids').split(','); k = (val >> lo) & ((1 << (hi - lo + 1)) - 1)
        vals = [int(v) for v in dp.get('values').split(',')] if dp.get('values') else list(range(len(ids)))
        dec.append(f"{dp.get('name')}={ids[vals.index(k)] if k in vals else '?' + str(k)}")
    report.append(f"{sn:11} pcb {img[0]} dips {img[96]:02X},{img[97]:02X}  " + '; '.join(dec))
    sub = 'Alternatives/' if '_alternatives' in m else ''
    files[ASSETS + sub + title + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": sn + '.rom'}], "memory_writes": []}})
    files[ASSETS + sub + title + '.mra'] = rd(m)
files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": [PLAT], "shortname": "NichibutsuM68000",
   "description": "Nichibutsu M68000 Multicore", "author": "bazset", "url": "https://github.com/bazset", "version": VER,
   "date_release": datetime.date.today().isoformat()},
   "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
     "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
   "cores": [{"name": "nm68k", "id": 0, "filename": "nm68k.rbf_r"}]}})
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [
   {"width": 256, "height": 224, "aspect_w": 4, "aspect_h": 3, "rotation": 270, "mirror": 0}],
   "display_modes": [{"id": m} for m in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
   {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "nonvolatile": False},
   {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
    "nonvolatile": False, "size_maximum": max(map(len, roms.values()))}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
   {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Button 1", "pad_btn_a"), ("Button 2", "pad_btn_b"),
   ("Coin", "pad_btn_select"), ("Start", "pad_btn_start"), ("2P Start", "pad_trig_r"), ("Pause", "pad_trig_l")])]}]}})
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files[f'Platforms/{PLAT}.json'] = j({"platform": {"category": "Arcade Multi", "name": "Nichibutsu M68000 Multicore", "year": 1985, "manufacturer": "Nichibutsu"}})
files[C+'icon.bin'] = rd(os.path.join(p, 'branding', 'icon.bin'))
files[f'Platforms/_images/{PLAT}.bin'] = rd(os.path.join(p, 'branding', 'platform_art.bin'))
assert hashlib.sha256(files[C+'icon.bin']).hexdigest().startswith('a44007aa') and len(files[f'Platforms/_images/{PLAT}.bin']) == 171930
files[C+'info.txt'] = ("Nichibutsu M68000 Multicore\nTerra Cresta, Soldier Girl Amazon, Kid no Hore Hore Daisakusen\nPocket core by BAZSET\n\n"
                       "Patreon: https://www.patreon.com/bazset\nX: https://x.com/bazset_\n\nHappy Gaming!\n")
files[C+'LICENSE.txt'] = ("Nichibutsu M68000 (Terra Cresta) FPGA core: Erin / Darren Olafson (va7deo), with atrac17; maintenance by TheJesusfish.\n"
    "github.com/MiSTer-devel/Arcade-TerraCresta_MiSTer (GPL-2.0). Analogue Pocket port by bazset.\n"
    "fx68k (C) Jorge Cwik, GPL-3.0. jtopl (C) Jose Tejada, GPL-3.0. T80 (C) Daniel Wallner and others, T80 licence.\n\n"
    + open(os.path.join(up, 'LICENSE'), encoding='utf-8', errors='replace').read())
out = os.path.join(desk, f'BAZSET_NichibutsuM68000_Multicore_Pocket_{VER}_WITH_ROMS_PRIVATE.zip')
assert not os.path.exists(out), 'refusing to overwrite ' + out
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
    z.writestr(C + 'nm68k.rbf_r', rbf)
    for n, d in roms.items(): z.writestr(f'Assets/{PLAT}/common/' + n, d)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
open(os.path.join(p, 'dip_report.txt'), 'w').write('\n'.join(report) + '\n')
print(out, len(roms), 'games', os.path.getsize(out))
