# package.py <Desktop> <romdir> : private Irem M75 multicore test zip (4 bitstreams, ROMs included)
import os, sys, json, glob, zipfile, subprocess, tempfile, datetime
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); sys.path.insert(0, p)
from mra import parse
desk, romdir = sys.argv[1:]
VER = 'T01'; DATE = datetime.date.today().isoformat()
C = 'Cores/bazset.IremM75/'; ASSETS = 'Assets/iremm75/bazset.IremM75/'; A = {"magic": "APF_VER_1"}
j = lambda o: json.dumps(o, indent=2)
table = bytes(int(f'{x:08b}'[::-1], 2) for x in range(256))
HALVES = ('m75', 'bowmen', 'm77', 'm80')                          # core id = position
CORE_OF = {1: 0, 3: 0, 4: 0, 5: 1, 2: 2, 6: 3}                    # MRA variant byte -> core id
raw = {h: open(os.path.join(p, 'fpga_' + h, 'output_files', 'ap_core.rbf'), 'rb').read() for h in HALVES}
rbf = {h: d.translate(table) for h, d in raw.items()}
assert all(rbf[h] != raw[h] for h in raw)
rel = os.path.join(root, 'src', 'releases')
mras = sorted(glob.glob(os.path.join(rel, '*.mra'))) + sorted(glob.glob(os.path.join(rel, '_alternatives', '*', '*.mra')))
files, roms, tmp = {}, {}, tempfile.mkdtemp()
for m in mras:
    title = os.path.splitext(os.path.basename(m))[0]; r = parse(m); sn = r.findtext('setname')
    cfg = bytes.fromhex(''.join(next(x for x in r.iter('rom') if x.get('index') == '1').findtext('part').split()))
    assert len(cfg) == 64 and cfg[0] in CORE_OF, (title, len(cfg), cfg[0])
    sw = r.find('switches'); assert sw is not None, title
    d = [int(v, 16) for v in sw.get('default').split(',')]
    d = (d + [255, 255, 255, 255, 0, 0, 0, 0][len(d):])[:8]
    out = os.path.join(tmp, sn)
    subprocess.run([sys.executable, os.path.join(p, 'mra_to_rom.py'), m, romdir, out], check=True, capture_output=True)
    img = cfg + bytes(96 - 64) + bytes(d) + bytes(128 - 96 - 8) + open(out, 'rb').read(); os.remove(out)
    assert img[96:104] == bytes(d), title   # loader reads DIP defaults at offset 96
    assert sn + '.rom' not in roms and len(img) <= 128 + 0x220000, (title, len(img))
    roms[sn + '.rom'] = img
    sub = 'Alternatives/' if '_alternatives' in m else ''
    assert ASSETS + sub + title + '.json' not in files, title
    files[ASSETS + sub + title + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": sn + '.rom'}],
        "memory_writes": [], "core_select": {"id": CORE_OF[cfg[0]], "select": True}}})
    files[ASSETS + sub + title + '.mra'] = open(m, 'rb').read()
assert len(roms) == 21
files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": ["iremm75"], "shortname": "IremM75",
   "description": "Irem M75 Multicore", "author": "bazset", "url": "https://github.com/bazset", "version": VER, "date_release": DATE},
   "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
     "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
   "cores": [{"name": h, "id": n, "filename": h + '.rbf_r'} for n, h in enumerate(HALVES)]}})
# slot order is fixed by the cores: 0 = 256x256 (M75), 1 = 384x256 (M77), 2 = 512x256 (M80)
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [
   {"width": w, "height": 256, "aspect_w": 4, "aspect_h": 3, "rotation": 0, "mirror": 0} for w in (256, 384, 512)],
   "display_modes": [{"id": m} for m in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
   {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "nonvolatile": False},
   {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
    "nonvolatile": False, "size_maximum": max(map(len, roms.values()))}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
   {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Button 1", "pad_btn_a"), ("Button 2", "pad_btn_b"), ("Button 3", "pad_btn_x"),
   ("Coin", "pad_btn_select"), ("Start", "pad_btn_start"), ("2P Start", "pad_trig_l"), ("Pause", "pad_trig_r")])]}]}})
# BAZFRAME Pocket standard 1: the core menu shows only Display Modes and Controls
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files['Platforms/iremm75.json'] = j({"platform": {"category": "Arcade Multi", "name": "Irem M75 Multicore",
                                                "year": 1988, "manufacturer": "Irem"}})
brand = os.path.join(p, 'brand')
files[C+'icon.bin'] = open(os.path.join(brand, 'icon.bin'), 'rb').read()
files['Platforms/_images/iremm75.bin'] = open(os.path.join(brand, 'platform.bin'), 'rb').read()
assert len(files[C+'icon.bin']) == 2592 and len(files['Platforms/_images/iremm75.bin']) == 171930
info = ("Irem M75 Multicore (1988-1990)\n"
        "Vigilante, Meikyu Jima, Match It,\nShisensho, Sichuan II,\n"
        "Buccaneers, Captain X, Bowmen\n\n"
        "TEST BUILD - EXPERIMENTAL\n\n"
        "Original MiSTer core by Rodimus\n\n"
        "Follow me:\nPatreon: https://www.patreon.com/bazset\nX: https://x.com/bazset_\n\nHappy Gaming!\n")
assert info.isascii() and len(info.splitlines()) <= 32
files[C+'info.txt'] = info
credits = ("Irem M75 core by Rodimus: github.com/RodimusFVC/Arcade-IremM75_MiSTer\n"
           "Analogue Pocket port by bazset.\n\n")
head = open(os.path.join(root, 'src', 'rtl', 'iremm75_dispatcher.sv'), encoding='utf-8').read()
credits += head[:head.index('module ')]
lic = sorted(glob.glob(os.path.join(root, 'src', 'rtl', 'rodimus', '*', 'LICENSE')))
assert len(lic) == 7, lic
for f in lic:
    credits += f"\n=== {os.path.basename(os.path.dirname(f))}/LICENSE ===\n" + open(f, encoding='utf-8', errors='replace').read()
files[C+'LICENSE.txt'] = credits
out = os.path.join(desk, f'BAZSET_IremM75_Multicore_Pocket_{VER}_TEST_EXPERIMENTAL_WITH_ROMS_PRIVATE.zip')
assert not os.path.exists(out), out + ' already exists'
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
    for h in HALVES: z.writestr(C+h+'.rbf_r', rbf[h])
    for n, d in roms.items(): z.writestr('Assets/iremm75/common/' + n, d)
with zipfile.ZipFile(out) as z: assert z.testzip() is None
print(out, len(roms), 'games', os.path.getsize(out))
