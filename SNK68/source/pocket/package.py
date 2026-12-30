# package.py <Desktop> <version> : private SNK 68K test zip WITH ROMS (all 15 MRAs)
import os, sys, json, glob, zipfile, hashlib, datetime, re
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); up = os.path.join(root, 'upstream')
desk, VER = sys.argv[1:]
DATE = datetime.date.today().isoformat()
C = 'Cores/bazset.SNK68/'; ASSETS = 'Assets/snk68/bazset.SNK68/'; A = {"magic": "APF_VER_1"}
j = lambda o: json.dumps(o, indent=2)
rd = lambda f: open(f, 'rb').read()
brand = os.path.join(p, 'branding')
rbf = rd(os.path.join(p, 'fpga', 'output_files', 'ap_core.rbf')).translate(bytes(int(f'{x:08b}'[::-1], 2) for x in range(256)))
dip_report, roms = [], {}
files = {}
mras = sorted(glob.glob(os.path.join(up, 'dev', 'mra', '**', '*.mra'), recursive=True))
assert len(mras) == 15, len(mras)
for m in mras:
    title = os.path.splitext(os.path.basename(m))[0]
    mra = rd(m); text = mra.decode('utf-8-sig')
    sn = re.search(r'<setname>(.*?)<', text).group(1)
    dips = bytes(int(v, 16) for v in re.search(r'<switches default="([^"]+)"', text).group(1).split(','))
    board = int(re.search(r'<rom index="1">\s*<part>\s*([0-9A-Fa-f]+)', text).group(1), 16)
    vert = 1 if sn.startswith('searchar') else 0
    head = bytes([board]) + dips + bytes([vert])
    assert len(head) == 4 and sn + '.rom' not in roms
    roms[sn + '.rom'] = head + bytes(12) + rd(os.path.join(p, 'roms', 'all', sn + '.bin'))
    sub = 'Alternatives/' if '_alternatives' in m else ''
    files[ASSETS + sub + title + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": sn + '.rom'}],
        "memory_writes": [], "core_select": {"id": 0, "select": True}}})
    files[ASSETS + sub + title + '.mra'] = mra
    val = int.from_bytes(dips, 'little'); dec = []
    for name, bits, ids in re.findall(r'<dip name="([^"]+)" bits="([^"]+)" ids="([^"]+)"', text):
        b = [int(x) for x in bits.split(',')]
        dec.append(f'{name}={ids.split(",")[(val >> b[0]) & ((1 << (b[-1]-b[0]+1)) - 1)]}')
    dip_report.append(f'{sn:10} board {board} vert {vert}: ' + '; '.join(dec))
files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": ["snk68"], "shortname": "SNK68",
   "description": "SNK 68K Multicore", "author": "bazset", "url": "https://github.com/bazset", "version": VER, "date_release": DATE},
   "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
     "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
   "cores": [{"name": "snk68", "id": 0, "filename": "snk68.rbf_r"}]}})
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [{"width": 256, "height": 224, "aspect_w": 4, "aspect_h": 3, "rotation": 0, "mirror": 0}, {"width": 256, "height": 224, "aspect_w": 4, "aspect_h": 3, "rotation": 90, "mirror": 0}],
   "display_modes": [{"id": m} for m in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
   {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "address": "", "nonvolatile": False},
   {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
    "nonvolatile": False, "size_maximum": max(map(len, roms.values()))}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
   {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Kick / Shoot", "pad_btn_a"), ("Jump", "pad_btn_b"),
   ("Punch", "pad_btn_x"), ("Rotate Left", "pad_trig_l"), ("Rotate Right", "pad_trig_r"), ("Coin", "pad_btn_select"), ("Start", "pad_btn_start")])]}]}})
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files['Platforms/snk68.json'] = j({"platform": {"category": "Arcade Multi", "name": "SNK 68K Multicore", "year": 1988, "manufacturer": "SNK"}})
files[C+'icon.bin'] = rd(os.path.join(brand, 'icon.bin'))
files['Platforms/_images/snk68.bin'] = rd(os.path.join(brand, 'snk68_platform_art.bin'))
assert hashlib.sha256(files[C+'icon.bin']).hexdigest().startswith('a44007aa') and len(files['Platforms/_images/snk68.bin']) == 171930
files[C+'info.txt'] = ("SNK 68K Multicore (SNK, 1988)\nFPGA core by BAZSET\n\n"
                       "Patreon: https://www.patreon.com/bazset\nX: https://x.com/bazset_\n\nHappy Gaming!\n")
files[C+'LICENSE.txt'] = ("SNK68 core: github.com/va7deo/SNK68 (GPL-2.0). Analogue Pocket port by bazset.\n\n").encode() + rd(os.path.join(up, 'LICENSE'))
files[C+'snk68.rbf_r'] = rbf
for n, d in roms.items(): files['Assets/snk68/common/' + n] = d
out = os.path.join(desk, f'BAZSET_SNK68_Multicore_Pocket_{VER}_WITH_ROMS_PRIVATE.zip')
assert not os.path.exists(out), 'refusing to overwrite ' + out
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
    for n, d in roms.items(): assert z.read('Assets/snk68/common/' + n) == d
open(os.path.join(p, 'dip_report.txt'), 'w').write('\n'.join(dip_report) + '\n')
print('\n'.join(dip_report))
print(out, len(roms), 'games', os.path.getsize(out))
