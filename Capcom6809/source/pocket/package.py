# package.py <Desktop> <romdir> : private Capcom 6809 multicore test zip (2 bitstreams, ROMs included)
import os, sys, json, glob, zipfile, subprocess, tempfile, datetime
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); sys.path.insert(0, p)
from mra import parse
desk, romdir = sys.argv[1:]
VER = 'T02'; DATE = datetime.date.today().isoformat()
C = 'Cores/bazset.Capcom6809/'; ASSETS = 'Assets/capcom6809/bazset.Capcom6809/'; A = {"magic": "APF_VER_1"}
j = lambda o: json.dumps(o, indent=2)
table = bytes(int(f'{x:08b}'[::-1], 2) for x in range(256))
raw = {h: open(os.path.join(p, 'fpga_' + h, 'output_files', 'ap_core.rbf'), 'rb').read() for h in 'ab'}
rbf = {h: d.translate(table) for h, d in raw.items()}
assert all(rbf[h] != raw[h] for h in raw)
rel = os.path.join(root, 'src', 'releases')
mras = sorted(glob.glob(os.path.join(rel, '*.mra'))) + sorted(glob.glob(os.path.join(rel, '_alternatives', '*', '*.mra')))
files, roms, tmp = {}, {}, tempfile.mkdtemp()
for m in mras:
    title = os.path.splitext(os.path.basename(m))[0]; r = parse(m); sn = r.findtext('setname')
    cfg = bytes.fromhex(''.join(next(x for x in r.iter('rom') if x.get('index') == '1').findtext('part').split()))
    assert len(cfg) == 85 and cfg[0] in (1, 2, 3, 4), (title, len(cfg), cfg[0])
    sw = r.find('switches'); assert sw is not None, title
    d = [int(v, 16) for v in sw.get('default').split(',')]
    d = (d + [255, 255, 255, 255, 0, 0, 0, 0][len(d):])[:8]
    out = os.path.join(tmp, sn)
    subprocess.run([sys.executable, os.path.join(p, 'mra_to_rom.py'), m, romdir, out], check=True, capture_output=True)
    img = cfg + bytes(96 - 85) + bytes(d) + bytes(128 - 96 - 8) + open(out, 'rb').read(); os.remove(out)
    assert img[96:104] == bytes(d), title   # loader reads DIP defaults at offset 96
    assert sn + '.rom' not in roms and len(img) <= 128 + 0x100000, (title, len(img))
    roms[sn + '.rom'] = img
    sub = 'Alternatives/' if '_alternatives' in m else ''
    assert ASSETS + sub + title + '.json' not in files, title
    files[ASSETS + sub + title + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": sn + '.rom'}],
        "memory_writes": [], "core_select": {"id": 1 if cfg[0] == 3 else 0, "select": True}}})
    files[ASSETS + sub + title + '.mra'] = open(m, 'rb').read()
assert len(roms) == 21
files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": ["capcom6809"], "shortname": "Capcom6809",
   "description": "Capcom 6809 Multicore", "author": "bazset", "url": "https://github.com/bazset", "version": VER, "date_release": DATE},
   "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
     "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
   "cores": [{"name": "gng", "id": 0, "filename": "gng.rbf_r"}, {"name": "srumbler", "id": 1, "filename": "srumbler.rbf_r"}]}})
# slot order is fixed by the core: 0 gng / diamrun, 1 sonson, 2 srumbler (vertical)
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [
   {"width": 256, "height": 224, "aspect_w": 4, "aspect_h": 3, "rotation": 0, "mirror": 0},
   {"width": 240, "height": 240, "aspect_w": 4, "aspect_h": 3, "rotation": 0, "mirror": 0},
   {"width": 352, "height": 240, "aspect_w": 4, "aspect_h": 3, "rotation": 270, "mirror": 0}],
   "display_modes": [{"id": m} for m in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
   {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "nonvolatile": False},
   {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
    "nonvolatile": False, "size_maximum": max(map(len, roms.values()))}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
   {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Button 1", "pad_btn_a"), ("Button 2", "pad_btn_b"),
   ("Coin", "pad_btn_select"), ("Start", "pad_btn_start"), ("2P Start", "pad_trig_l"), ("Pause", "pad_trig_r")])]}]}})
# BAZFRAME Pocket standard 1: the core menu shows only Display Modes and Controls
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files['Platforms/capcom6809.json'] = j({"platform": {"category": "Arcade Multi", "name": "Capcom 6809 Multicore",
                                                    "year": 1985, "manufacturer": "Capcom"}})
brand = os.path.join(p, 'branding')
files[C+'icon.bin'] = open(os.path.join(brand, 'icon.bin'), 'rb').read()
files['Platforms/_images/capcom6809.bin'] = open(os.path.join(brand, 'platform.bin'), 'rb').read()
assert len(files[C+'icon.bin']) == 2592 and len(files['Platforms/_images/capcom6809.bin']) == 171930
info = ("Capcom 6809 Multicore (1984-1986)\n"
        "Ghosts'n Goblins, Diamond Run,\nSon Son, The Speed Rumbler\n\n"
        "TEST BUILD - EXPERIMENTAL\n\n"
        "Original MiSTer core by Rodimus\n\n"
        "Follow me:\nPatreon: https://www.patreon.com/bazset\nX: https://x.com/bazset_\n\nHappy Gaming!\n")
assert info.isascii() and len(info.splitlines()) <= 32
files[C+'info.txt'] = info
credits = ("Capcom 6809 core by Rodimus: github.com/RodimusFVC/Arcade-Capcom6809_MiSTer\n"
           "Analogue Pocket port by bazset.\n\n")
head = open(os.path.join(root, 'src', 'rtl', 'dispatcher', 'capvid_engine.sv'), encoding='utf-8').read()
a = head.index('//  Permission is hereby granted'); b = head.index('//====', a)
credits += "Board, video and memory modules, Copyright (C) 2026 Rodimus:\n" + \
           ''.join(l.lstrip('/').strip() + '\n' for l in head[a:b].splitlines())
lic = sorted(glob.glob(os.path.join(root, 'src', 'rtl', 'rodimus', '*', 'LICENSE')))
assert len(lic) == 5, lic
for f in lic:
    credits += f"\n=== {os.path.basename(os.path.dirname(f))}/LICENSE ===\n" + open(f, encoding='utf-8', errors='replace').read()
files[C+'LICENSE.txt'] = credits
out = os.path.join(desk, f'BAZSET_Capcom6809_Multicore_Pocket_{VER}_TEST_EXPERIMENTAL_WITH_ROMS_PRIVATE.zip')
assert not os.path.exists(out), out + ' already exists'
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
    z.writestr(C+'gng.rbf_r', rbf['a']); z.writestr(C+'srumbler.rbf_r', rbf['b'])
    for n, d in roms.items(): z.writestr('Assets/capcom6809/common/' + n, d)
with zipfile.ZipFile(out) as z: assert z.testzip() is None
print(out, len(roms), 'games', os.path.getsize(out))
