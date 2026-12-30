# package.py <Desktop> <TAG> <romdir...> : Capcom Z80 multicore TEST zip with ROMs (instance JSON + .mra + ROM per set)
import os, re, glob, zipfile, sys, json, datetime, xml.etree.ElementTree as ET
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); sys.path.insert(0, p)
import romlib
import groups
from groups import GROUPS, board
desk, tag, *romdirs = sys.argv[1:]
rel = os.path.join(root, 'upstream', 'releases')
table = bytes(int(f'{x:08b}'[::-1], 2) for x in range(256))

def timing(prj):                                   # worst slack over every corner and check, None if not built
    s, rbf = os.path.join(prj, 'output_files', 'ap_core.sta.summary'), os.path.join(prj, 'output_files', 'ap_core.rbf')
    if not (os.path.exists(s) and os.path.exists(rbf)): return None
    for f in ('tech_game.sv', 'sdram_bank.sv', 'pocket_vout.sv', 'core_constraints.sdc'):   # never ship a build of older sources
        if open(os.path.join(prj, 'core', f), 'rb').read() != open(os.path.join(p, f), 'rb').read(): return None
    if not open(os.path.join(prj, 'core', 'core_top.sv')).read().endswith(open(os.path.join(p, 'pocket_body.sv')).read().replace('__FVID__', groups.FVID[os.path.basename(prj).split('_')[1]][0]).replace('__P90__', str(groups.FVID[os.path.basename(prj).split('_')[1]][1]))): return None
    v = [float(x) for x in re.findall(r'(?m)^Slack : (\S+)', open(s).read())]
    return min(v) if v else None
def best(group):                                   # best-slack seed of a group that meets timing
    c = [(timing(d), d) for d in glob.glob(os.path.join(glob.escape(p), 'fpga_' + group + '*')) if re.fullmatch(rf'fpga_{group}(_s\d+)?', os.path.basename(d))]
    c = [x for x in c if x[0] is not None and x[0] >= 0]
    return max(c) if c else None

cores = []                                         # (core id, rbf name, boards, bitstream path, slack)
for i, (g, name) in enumerate([('cz1', 'cz1'), ('cz2', 'cz2'), ('cz3', 'cz3')]):
    b = best(g); assert b, f'no {g} build meets timing'
    cores.append((i, name, GROUPS[g], os.path.join(b[1], 'output_files', 'ap_core.rbf'), b[0]))
    print(f'bitstream {name}: {os.path.basename(b[1])}, worst slack {b[0]:+.3f} ns')

A = {"magic": "APF_VER_1"}; C = 'Cores/bazset.CapcomZ80/'; ASSETS = 'Assets/capcomz80/bazset.CapcomZ80/'
def j(o): return json.dumps(o, indent=2)
for c in cores: assert len(c[1] + '.rbf_r') <= 15, 'Pocket limit: bitstream filename max 15 characters'
files, roms, built, skipped, biggest = {}, [], [], [], 0
for mra in romlib.mra_list(rel):
    title = os.path.splitext(os.path.basename(mra))[0]
    text = romlib.mra_text(mra); r = ET.fromstring(text); sn = r.findtext('setname')
    try: img = romlib.image(r, romdirs)
    except KeyError as e: skipped.append(f'{title}: {e}'); continue
    cid = next(c[0] for c in cores if board(img[0]) in c[2]); biggest = max(biggest, len(img))
    assert sn not in [s for s, _ in built], sn
    roms.append((img, f'Assets/capcomz80/common/{sn}.rom')); built.append((sn, title))
    files[ASSETS + title + '.json'] = j({"instance": {**A, "data_path": "", "data_slots": [{"id": 1, "filename": sn + '.rom'}],
        "memory_writes": [], "core_select": {"id": cid, "select": True}}})
    files[ASSETS + title + '.mra'] = text

files[C+'core.json'] = j({"core": {**A, "metadata": {"platform_ids": ["capcomz80"], "shortname": "CapcomZ80",
   "description": "Capcom Z80 Multicore", "author": "bazset", "url": "https://github.com/bazset",
   "version": tag, "date_release": datetime.date.today().isoformat()},
   "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
     "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
   "cores": [{"name": n, "id": i, "filename": n + '.rbf_r'} for i, n, *_ in cores]}})
SM = [(256, 224, 0), (256, 224, 270), (256, 224, 90), (256, 240, 0), (256, 240, 90), (384, 224, 0), (384, 224, 270)]   # same order as vmode in tech_game.sv
files[C+'video.json'] = j({"video": {**A, "scaler_modes": [
   {"width": w, "height": h, "aspect_w": 4, "aspect_h": 3, "rotation": r, "mirror": 0} for w, h, r in SM],
   "display_modes": [{"id": i} for i in ("0x10", "0x20", "0x30", "0x40", "0xE0", "0xE1")]}})
files[C+'info.txt'] = 'BAZSET Capcom Z80 Multicore\nCapcom arcade boards of the 1980s (1942, 1943, Commando, Gun.Smoke, Legendary Wings, Black Tiger, Side Arms and more). Core by Rodimus, Pocket port by bazset.\n'
files[C+'audio.json'] = j({"audio": A}); files[C+'variants.json'] = j({"variants": {**A, "variant_list": []}})
files[C+'data.json'] = j({"data": {**A, "data_slots": [
   {"name": "Arcade Game", "id": 0, "required": True, "parameters": "0x113", "extensions": ["json"], "nonvolatile": False},
   {"name": "ROM", "id": 1, "required": True, "parameters": "0x108", "extensions": ["rom"], "address": "0x00000000",
    "nonvolatile": False, "size_maximum": biggest}]}})
files[C+'input.json'] = j({"input": {**A, "controllers": [{"type": "default", "mappings": [
   {"id": i, "name": n, "key": k} for i, (n, k) in enumerate([("Button 1", "pad_btn_a"), ("Button 2", "pad_btn_b"),
   ("Button 3", "pad_btn_x"), ("Button 4", "pad_btn_y"), ("Coin", "pad_btn_select"), ("Start", "pad_btn_start"),
   ("Button 5", "pad_trig_l"), ("2P Start", "pad_trig_r")])]}]}})
files[C+'interact.json'] = j({"interact": {**A, "variables": [], "messages": []}})
files['Platforms/capcomz80.json'] = j({"platform": {"category": "Arcade Multi", "name": "Capcom Z80 Multicore", "year": 1984, "manufacturer": "Capcom"}})
up = os.path.join(root, 'upstream')
lic = "CapcomZ80 core (c) 2026 Rodimus: github.com/RodimusFVC/Arcade-CapcomZ80_MiSTer\nSupport the original author: https://ko-fi.com/rodimusfvc\nAnalogue Pocket port by bazset, with permission.\n\n"
lic += open(os.path.join(up, 'Arcade-CapcomZ80.sv'), encoding='utf-8').read().split('module emu')[0]
for f in sorted(glob.glob(os.path.join(glob.escape(up), 'rtl', '**', 'LICENSE*'), recursive=True) + glob.glob(os.path.join(glob.escape(up), 'LICENSE*'))):
    lic += f"\n==== {os.path.relpath(f, up)} ====\n" + open(f, encoding='utf-8', errors='replace').read()
files[C+'LICENSE.txt'] = lic
files[C+'icon.bin'] = open(os.path.join(p, 'brand', 'icon.bin'), 'rb').read()
files['Platforms/_images/capcomz80.bin'] = open(os.path.join(p, 'brand', 'platform.bin'), 'rb').read()
out = os.path.join(desk, f'BAZSET_CapcomZ80_Pocket_{tag}_TEST_EXPERIMENTAL.zip')
assert not os.path.exists(out), 'zip exists, use the next T number'
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n, d in files.items(): z.writestr(n, d)
    for _, name, _, rbf, _ in cores: z.writestr(C + name + '.rbf_r', open(rbf, 'rb').read().translate(table))
    for src, n in roms: z.writestr(n, src)
with zipfile.ZipFile(out) as z: assert z.testzip() is None
print(out); print(len(built), 'games packaged, largest ROM', biggest); print('\n'.join('SKIPPED ' + x for x in skipped))
