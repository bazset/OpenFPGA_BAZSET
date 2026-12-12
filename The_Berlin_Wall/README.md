<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/1dba1086-612e-4542-899b-bed68289f52c.jpg" alt="The Berlin Wall — Original promotional flyer" width="390">

# The Berlin Wall

**Kaneko • 1991 • ANALOGUE POCKET**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![CORE](https://img.shields.io/badge/CORE-B01%20(v1.0.0)-8b5cf6?style=for-the-badge)
![STATUS](https://img.shields.io/badge/STATUS-Download%20available-2ea44f?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Pocket_Core-238636?style=for-the-badge&logo=github)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/The_Berlin_Wall/BerlinWall_Pocket.zip)

[![How to install](https://img.shields.io/badge/START_HERE-ROM_Builder_Tutorial-f5bc2b?style=for-the-badge)](../docs/ROM_BUILDER_GUIDE.md)

[All BAZSET Cores](../)

</div>

---

## 🕹️ Welcome to The Berlin Wall!

A colourful Kaneko platform puzzle: wield a hammer, create traps in the floor, knock monsters through and collect the rewards.

## 📸 Original arcade artwork & screenshots

<table>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/1dba1086-612e-4542-899b-bed68289f52c.jpg" alt="Original promotional flyer" width="320"><br><b>Original promotional flyer</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/513db57a-caac-4ec7-9c90-2ad6d538022c.png" alt="Original arcade gameplay" width="320"><br><b>Original arcade gameplay</b></td></tr>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/7d29440d-fc23-4f78-a9c6-60709fce3177.png" alt="Arcade title screen" width="320"><br><b>Arcade title screen</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/2e83b8a8-7af4-4788-8808-457543bc9aee.png" alt="Original arcade cabinet reference" width="320"><br><b>Original arcade cabinet reference</b></td></tr>
</table>

*Images are original arcade references from the [LaunchBox Games Database](https://gamesdb.launchbox-app.com/games/images/28841-the-berlin-wall), not BAZSET Pocket captures. Game imagery belongs to its respective rights holders.*

[Explore more arcade imagery](https://gamesdb.launchbox-app.com/games/images/28841-the-berlin-wall) · [Additional arcade reference](https://gamesdb.launchbox-app.com/games/details/28841-the-berlin-wall)

## 💡 Did you know?

- The game reworks the floor-trap concept popularised by Space Panic.
- Trapped enemies can be knocked through floors and transformed into fruit.
- Kaneko’s original arcade board uses a 68000 processor.
- LaunchBox records an unreleased planned Sega Genesis conversion.

*Historical references: [Arcade history](https://www.arcade-history.com/game/234) · [Additional reference](https://gamesdb.launchbox-app.com/games/details/28841-the-berlin-wall).*

## 🏆 Playing tips

Plan escape routes before digging; trap an enemy, then knock it down to the next platform.

## 🛠️ Inside the arcade hardware

Motorola 68000; dual AY-3-8910 and OKI6295; horizontal display.

## 📋 Game information

| | Details |
| --- | --- |
| Original developer/publisher | Kaneko |
| Original arcade era | 1991 |
| Genre | Arcade platform puzzle |
| Main processor | Motorola 68000 |
| Display | Horizontal (256 × 224, 4:3) |
| Pocket port | BAZSET |
| Core snapshot | B01 (1.0.0; P013 FPGA) |
| Status | Released; owner-tested |

## 🎮 Pocket controls

<img src="../docs/assets/controls-the_berlin_wall.svg" alt="The Berlin Wall illustrated Pocket control guide" width="850">

| Button | Action |
| --- | --- |
| D-pad | Move |
| A | Dig |
| B | Fill |
| X | Mystery |
| START | Start |
| SELECT | Coin |
| R | Pause/resume |

Both controller ports have the above mapping; multiplayer and Dock configurations are not independently qualified.

## 📥 ROM Builder and installation

1. [Download the ROM-free release ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/The_Berlin_Wall/BerlinWall_Pocket.zip).
2. Extract the Cores, Platforms and Assets folders to the root of your Pocket SD card.
3. Run `BAZSET_BerlinWall_Pocket_ROM_Builder.exe` on Windows and select your own `berlwall.zip` (MAME World set). Select the SD or staging root. The builder verifies the chips and writes `Assets/berlwall/common/berlwall.rom` (6,422,528 bytes).
4. Start The Berlin Wall from openFPGA.

[Illustrated ROM Builder tutorial](../docs/ROM_BUILDER_GUIDE.md) · [START_HERE.txt](START_HERE.txt)

## 🛠️ Developer information and release notes

**B01 (v1.0.0; P013 FPGA):** owner-confirmed working on Analogue Pocket. The exact tested FPGA bytes are preserved, with release metadata updated for the Library validator. The CPU ROM cache now holds an acknowledged word through the entire 68000 bus cycle, correcting the reproduced X ADDRESS ERROR. The sprite list is captured coherently at scanline 224 to address intermittent enemy flicker.

- Original gameplay replay passed 310 frames, including the prior crash point, 11,780,856 ROM comparisons and 96,430 SDRAM bursts.
- Focused regression passed 800 original sound-routine returns; zero sprite snapshot overruns in the gameplay replay.
- Quartus fitting and all reported timing checks passed (+0.035 ns minimum slack). No timing exception.
- The tested build retains its non-overlay crash recorder. If a fault occurs, exit the core normally and look for `BAZSET_BW_CRASH.txt` in Saves on the SD card. Core Settings > Stop & Save can manually capture a report; copy it before relaunching.
- Owner confirmed the build works; exhaustive stages, multiplayer and Dock configurations are not independently verified.

[Build instructions](BUILD.md) · [Source](source/) · [Build qualification](BUILD_QUALIFICATION.json) · [Release hashes](RELEASE_SHA256.json) · [Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

## Credits and references

Original arcade title: Kaneko. [Museum of the Game — The Berlin Wall](https://www.arcade-museum.com/Videogame/berlin-wall) provides historical reference information. FPGA implementation and Pocket port: BAZSET, with upstream contributors including Jorge Cwik (FX68K) and Jose Tejada Gomez (JT49 and JT6295). [License](LICENSE) · [Component notices](NOTICE.txt). Analogue Pocket Framework original terms are retained in the corresponding source. Game names and historical references belong to their respective rights holders.

<div align="center">

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) • [Slop Goblins Discord](https://discord.gg/epjZXhukK) • [X / Twitter](https://x.com/bazset_)

**Happy Gaming!**

</div>
