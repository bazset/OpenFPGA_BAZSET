# package.py <Desktop> <version> : private Taito Z Multicore test zip WITH ROMS
import os, sys, json, zipfile, hashlib, datetime, subprocess, shutil
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); up = os.path.join(root, 'upstream')
tk = os.path.join(root, '..', 'TECHNOS68K_POCKET', 'pocket')
desk, VER = sys.argv[1:]
roms_dir = r'C:\Users\bazba\Desktop\MisterCores\Shared Resources\roms'
C = 'Cores/bazset.TaitoZ/'; ASSETS = 'Assets/taitoz/bazset.TaitoZ/'; A = {"magic": "APF_VER_1"}
j = lambda o: json.dumps(o, indent=2)
rd = lambda f: open(f, 'rb').read()
table = bytes(int(f'{x:08b}'[::-1], 2) for x in range(256))
rbf = rd(os.path.join(p, 'fpga', 'output_files', 'ap_core.rbf')).translate(table)
games = [('sci', 'Special Criminal Investigation (World set 1)'), ('bshark', 'Battle Shark (World)'),
         ('dblaxle', 'Double Axle (US, Rev 1)'), ('racingb', 'Racing Beat (World)')]
files, roms = {}, {}
os.makedirs(os.path.join(p, 'roms'), exist_ok=True)
for sn, title in games:
    mra = os.path.join(up, 'releases', title + '.mra'); out = os.path.join(p, 'roms', sn + '.rom')
    subprocess.run([sys.executable, os.path.join(p, 'mra_to_rom.py'), mra, roms_dir, out], check=True)
    roms[sn + '.rom'] = rd(out)
    assert roms[sn + '.rom'][0] == {'sci': 4, 'bshark': 3, 'dblaxle': 8, 'racingb': 9}[sn]
    files[ASSETS + title + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": sn + '.rom'}], "memory_writes": []}})
    files[ASSETS + title + '.mra'] = rd(mra)
files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": ["taitoz"], "shortname": "TaitoZ",
   "description": "Taito Z Multicore (test)", "author": "bazset", "url": "https://github.com/bazset", "version": VER,
   "date_release": datetime.date.today().isoformat()},
   "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
     "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
   "cores": [{"name": "taitoz", "id": 0, "filename": "taitoz.rbf_r"}]}})
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [
   {"width": 320, "height": h, "aspect_w": 4, "aspect_h": 3, "rotation": 0, "mirror": 0} for h in (240, 224)],
   "display_modes": [{"id": m} for m in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
   {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "address": "", "nonvolatile": False},
   {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
    "nonvolatile": False, "size_maximum": max(map(len, roms.values()))}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
   {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Accel / Fire", "pad_btn_a"), ("Brake / Warp", "pad_btn_b"),
   ("Gun / Reverse", "pad_btn_x"), ("Nitro / Pit In", "pad_btn_y"), ("Gear", "pad_trig_r"), ("Coin", "pad_btn_select"), ("Start", "pad_btn_start")])]}]}})
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files['Platforms/taitoz.json'] = j({"platform": {"category": "Arcade Multi", "name": "Taito Z Multicore", "year": 1989, "manufacturer": "Taito"}})
files[C+'icon.bin'] = rd(os.path.join(tk, 'branding', 'icon.bin'))
files['Platforms/_images/taitoz.bin'] = rd(os.path.join(root, 'art', 'Platforms', '_images', 'taitoz.bin'))
assert len(files['Platforms/_images/taitoz.bin']) == 171930
files[C+'info.txt'] = ("Taito Z Multicore (Taito, 1989) - work in progress\nFPGA core by wickerwaka\nAnalogue Pocket port by BAZSET\n\n"
                       "Patreon: https://www.patreon.com/bazset\nX: https://x.com/bazset_\n\nHappy Gaming!\n")
lic = os.path.join(up, 'LICENSE')
if os.path.exists(lic): files[C+'LICENSE.txt'] = rd(lic)
out = os.path.join(desk, f'BAZSET_TaitoZ_Multicore_Pocket_{VER}_WITH_ROMS_PRIVATE.zip')
assert not os.path.exists(out), 'refusing to overwrite ' + out
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
    z.writestr(C + 'taitoz.rbf_r', rbf)
    for n, d in roms.items(): z.writestr('Assets/taitoz/common/' + n, d)
with zipfile.ZipFile(out) as z: assert z.testzip() is None
print(out, os.path.getsize(out))
