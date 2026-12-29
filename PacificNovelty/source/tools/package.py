#!/usr/bin/env python3
"""Assemble the Pocket SD layout. Usage: package.py <pacnov.rbf> <out.zip> [rom_dir]
Quartus .rbf is bit-reversed per byte into bitstream.rbf_r."""
import sys, json, zipfile, pathlib
here = pathlib.Path(__file__).resolve().parent.parent
rbf, out = pathlib.Path(sys.argv[1]), sys.argv[2]
roms = pathlib.Path(sys.argv[3]) if len(sys.argv) > 3 else None
CORE, PLAT = "Cores/bazset.PacificNovelty", "pacificnovelty"
rev = bytes(int(f"{i:08b}"[::-1], 2) for i in range(256))
def j(name, body): return json.dumps({name: {"magic": "APF_VER_1", **body}}, indent=2)
size = 0x30048
pad = lambda n: {"type": "default", "mappings": [
    {"id": 0, "name": "Jump / Munch", "key": "pad_btn_a"}, {"id": 1, "name": "Thrust", "key": "pad_btn_b"},
    {"id": 2, "name": f"Start {n}P", "key": "pad_btn_start"}, {"id": 3, "name": "Coin", "key": "pad_btn_select"}]}
files = {
 f"{CORE}/core.json": j("core", {"metadata": {"platform_ids": [PLAT], "shortname": "PacificNovelty",
    "description": "Pacific Novelty arcade: Thief, Shark Attack, NATO Defense, Mr. F. Lea", "author": "bazset",
    "url": "https://github.com/bazset/OpenFPGA_BAZSET", "version": "0.2.0", "date_release": "2026-12-24"},
    "framework": {"target_product": "Analogue Pocket", "version_required": "1.1", "sleep_supported": False,
      "dock": {"supported": True, "analog_output": False}, "hardware": {"link_port": False, "cartridge_adapter": -1}},
    "cores": [{"name": "default", "id": 0, "filename": "bitstream.rbf_r"}]}),
 f"{CORE}/data.json": j("data", {"data_slots": [{"name": "Game ROM", "id": 0, "required": True, "parameters": 0,
    "extensions": ["rom"], "size_exact": size, "size_maximum": size, "address": "0x10000000"}]}),
 f"{CORE}/input.json": j("input", {"controllers": [pad(1), pad(2)]}),
 f"{CORE}/video.json": j("video", {"scaler_modes": [{"width": 256, "height": 256, "aspect_w": 4, "aspect_h": 3,
    "rotation": 0, "mirror": 0},
    {"width": 256, "height": 248, "aspect_w": 4, "aspect_h": 3, "rotation": 270, "mirror": 0}]}),
 f"{CORE}/audio.json": j("audio", {}),
 f"{CORE}/interact.json": j("interact", {"variables": [], "messages": []}),
 f"{CORE}/variants.json": j("variants", {"variant_list": []}),
 f"{CORE}/info.txt": "Pacific Novelty for Analogue Pocket (BAZFRAME port). Core RTL by RodimusFVC.\n",
 f"Platforms/{PLAT}.json": json.dumps({"platform": {"category": "Arcade", "name": "Pacific Novelty",
    "manufacturer": "Pacific Novelty", "year": 1981}}, indent=2),
}
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for n, t in files.items():
        z.writestr(n, t)
    z.writestr(f"{CORE}/bitstream.rbf_r", rbf.read_bytes().translate(rev))
    z.writestr(f"Assets/{PLAT}/common/README.txt", "Game .rom files go here. Build them with tools/build_rom.py.\n")
    for f in sorted((here / "licenses").iterdir()):
        z.write(f, f"LICENSES/{f.name}")
    if roms:
        for f in sorted(roms.glob("*.rom")):
            z.write(f, f"Assets/{PLAT}/common/{f.name}")
print("wrote", out)
