# package.py <Desktop> <version> : private Seibu Dynamite Duke Multicore test zip WITH ROMS
import os, sys, json, zipfile, hashlib, datetime, subprocess
from PIL import Image, ImageDraw, ImageFont
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p)
desk, VER = sys.argv[1:]
CORE, PLAT = 'bazset.DynamiteDuke', 'dynduke'
NAME = 'Seibu Dynamite Duke Multicore'
C = f'Cores/{CORE}/'; ASSETS = f'Assets/{PLAT}/{CORE}/'; A = {"magic": "APF_VER_1"}
j = lambda o: json.dumps(o, indent=2)
rd = lambda f: open(f, 'rb').read()
out_roms = os.path.join(p, 'roms')
subprocess.check_call([sys.executable, os.path.join(p, 'build_rom.py'), out_roms])
TITLES = {'dynduke': 'Dynamite Duke (Europe, 03SEP89)', 'dyndukea': 'Dynamite Duke (Europe, 25JUL89)',
    'dyndukej': 'Dynamite Duke (Japan, 03SEP89)', 'dyndukeja': 'Dynamite Duke (Japan, 25JUL89)',
    'dyndukeu': 'Dynamite Duke (US, 25JUL89)', 'dbldynj': 'The Double Dynamites (Japan, 13NOV89)',
    'dbldynu': 'The Double Dynamites (US, 13NOV89)'}
roms = {n + '.rom': rd(os.path.join(out_roms, n + '.rom')) for n in TITLES}
rbf = rd(os.path.join(p, 'fpga', 'output_files', 'ap_core.rbf')).translate(bytes(int(f'{x:08b}'[::-1], 2) for x in range(256)))
files = {}
for n, t in TITLES.items():
    files[ASSETS + t + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": n + '.rom'}], "memory_writes": []}})
files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": [PLAT], "shortname": "DynamiteDuke",
   "description": NAME, "author": "bazset", "url": "https://github.com/bazset", "version": VER,
   "date_release": datetime.date.today().isoformat()},
   "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
     "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
   "cores": [{"name": "dynduke", "id": 0, "filename": "dynduke.rbf_r"}]}})
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [{"width": 256, "height": 224, "aspect_w": 4, "aspect_h": 3, "rotation": 0, "mirror": 0}],
   "display_modes": [{"id": m} for m in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
   {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "nonvolatile": False},
   {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
    "nonvolatile": False, "size_maximum": max(map(len, roms.values()))}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
   {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Button 1", "pad_btn_a"), ("Button 2", "pad_btn_b"),
   ("Button 3", "pad_btn_x"), ("Coin", "pad_btn_select"), ("Start", "pad_btn_start")])]}]}})
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files[f'Platforms/{PLAT}.json'] = j({"platform": {"category": "Arcade Multi", "name": NAME, "year": 1989, "manufacturer": "Seibu Kaihatsu"}})
files[C+'icon.bin'] = rd(os.path.join(p, 'branding_ref', 'icon.bin'))
# platform art supplied by baz: centre-cropped to 521x165, greyscale
im = Image.open(os.path.join(root, 'art', 'marquee.png')).convert('L'); W, H = im.size
cw = round(H * 521 / 165); im = im.crop(((W - cw) // 2, 0, (W - cw) // 2 + cw, H)).resize((521, 165), Image.LANCZOS)
r = im.transpose(Image.ROTATE_90)
files[f'Platforms/_images/{PLAT}.bin'] = bytes(b for v in r.getdata() for b in (255 - v, 0))
assert hashlib.sha256(files[C+'icon.bin']).hexdigest().startswith('a44007aa') and len(files[f'Platforms/_images/{PLAT}.bin']) == 171930
files[C+'info.txt'] = (NAME + "\nDynamite Duke, The Double Dynamites\nPocket core by BAZSET\n\n"
    "Patreon: https://www.patreon.com/bazset\nX: https://x.com/bazset_\n\nHappy Gaming!\n")
files[C+'licenses/LICENSE.txt'] = ("Core: TomSVR (rtype-cpu/TomSVR-Arcade-Cores, GPL-3.0). JTFRAME, jtopl, jt6295: Jose Tejada (GPL-3.0).\n"
    "V30: x86sv, Copyright (C) 2026 Rodimus (RodimusFVC), used with permission; licence terms not yet set by the author.\n"
    "T80: Daniel Wallner and others.\n\n"
    + open(os.path.join(root, 'upstream', 'LICENSE.GPL-3'), encoding='utf-8', errors='replace').read())
out = os.path.join(desk, f'BAZSET_DynamiteDuke_Multicore_Pocket_{VER}_WITH_ROMS_PRIVATE.zip')
assert not os.path.exists(out), 'refusing to overwrite ' + out
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
    z.writestr(C + 'dynduke.rbf_r', rbf)
    for n, d in roms.items(): z.writestr(f'Assets/{PLAT}/common/' + n, d)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
print(out, len(roms), 'games', os.path.getsize(out))
