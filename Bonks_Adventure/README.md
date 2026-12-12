<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/16827d46-7811-4a1d-a101-8c8a80e37818.jpg" alt="Bonk's Adventure original European arcade flyer" width="420">

# Bonk's Adventure

**KANEKO • 1994 • ANALOGUE POCKET**

![Core](https://img.shields.io/badge/CORE-B01%20(1.0.0)-8b5cf6?style=for-the-badge)
![Platform](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![Release](https://img.shields.io/badge/STATUS-Hardware%20tested-2ea44f?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Pocket_Core_B01-238636?style=for-the-badge&logo=github)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Bonks_Adventure/BonksAdventure_Pocket.zip)

[![How to install](https://img.shields.io/badge/START_HERE-ROM_Builder_Tutorial-f5bc2b?style=for-the-badge)](../docs/ROM_BUILDER_GUIDE.md)

[Follow BAZSET](https://www.patreon.com/c/bazset) • [X / Twitter](https://x.com/bazset_) • [FPGA Source](source/) • [All BAZSET Cores](../)

</div>

---

## 🕹️ Welcome to Bonk's Adventure!

Guide the prehistoric hero through short, colourful arcade stages, head-butting enemies, jumping over hazards and collecting bonuses.

Kaneko's arcade version has its own fast-paced structure, with a selection of stages and arcade-style score challenges. Now available for Analogue Pocket through BAZSET openFPGA.

## 📸 Screenshots & arcade artwork

<table>
<tr>
<td align="center" width="50%"><img src="https://images.launchbox-app.com/01f35cd7-a8fa-4304-acd8-c2b02dce3781.png" alt="Bonk's Adventure arcade title screen" width="320"><br><b>Original arcade title screen</b></td>
<td align="center" width="50%"><img src="https://images.launchbox-app.com/b468b582-2288-4a1a-ba15-45c74eb91294.png" alt="Bonk's Adventure arcade gameplay" width="320"><br><b>Original arcade gameplay</b></td>
</tr>
</table>

*Historical reference images, not captures of the Pocket core. Flyer and screenshots: [LaunchBox Games Database](https://gamesdb.launchbox-app.com/games/images/35030-bonks-adventure). Game imagery belongs to the respective rights holders.*

## 💡 Did you know?

- **Arcade exclusive design:** Kaneko developed this arcade entry rather than the teams behind the console installments.
- **Different names:** The game was also released as B.C. Kid in Europe and Ultimate!! PC Caveman in Japan.
- **Choose your adventure:** The original arcade game offered a stage selection and 28 stages.
- **Arcade competition:** The original cabinet supported two simultaneous players, including cooperative and competitive play.

*Game history sources: [The Bonk Compendium](https://bonkzonk.com/game.ktn?Game=kpcg) and [Hardcore Gaming 101](https://hardcoregaming101.net/bonks-adventure-arcade-version/).*

## 🏆 Playing tips

Use your head butt to manage enemies and make good use of the short stages; collect bonuses when it is safe to do so.

[Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

## 🛠️ Inside the arcade hardware

- **Main processor:** Motorola 68000
- **Sound hardware:** Two OKI MSM6295 sample chips
- **Original display:** Horizontal, 320 × 240
- **Hardware family:** Kaneko 16-bit arcade hardware with Toybox behavioral interface

[MAME Kaneko driver](https://github.com/mamedev/mame/blob/mame0289/src/mame/kaneko/kaneko16.cpp) • [The Bonk Compendium](https://bonkzonk.com/game.ktn?Game=kpcg). Original arcade features are not a claim of Pocket feature qualification.

## 📋 Game information

| | Details |
| --- | --- |
| Developer / publisher | Kaneko |
| Arcade year | 1994 |
| Genre | Action / Platformer |
| Main processor | Motorola 68000 |
| Sound hardware | Dual OKI MSM6295 |
| Core platform | Analogue Pocket |
| Pocket port | BAZSET |
| Core version | B01 (1.0.0), P001 |
| Release date | December 11, 2026 |
| Status | Owner-tested on Analogue Pocket |

## 🎮 Pocket controls

<img src="../docs/assets/controls-bonks_adventure.svg" alt="Illustrated Bonk's Adventure control guide" width="850">

| Button | Action |
| --- | --- |
| D-pad | Move |
| A | Head Butt |
| B | Jump |
| L | Pause |
| START | Start |
| SELECT | Coin |

Both controller mappings exist in the core; multiplayer on Pocket has not been independently confirmed.

## 📥 ROM Builder and installation

1. [Download BonksAdventure_Pocket.zip](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Bonks_Adventure/BonksAdventure_Pocket.zip).
2. Extract Cores, Platforms and Assets to the root of your Pocket SD card.
3. Run the included standalone BAZSET BonksAdventure ROM Builder with your own World `bonkadv.zip` arcade ROM set.
4. Copy the generated `Assets/bonkadv/common/bonkadv.rom` (14,811,136 bytes) to the SD card.
5. Launch Bonk's Adventure in the openFPGA menu.

[Illustrated ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md)

> No original game ROM files are supplied. The ROM Builder requires the user's own lawful ROM set and checks the chips and resulting asset.

## ⚙️ Developer information & release notes

The owner confirmed P001 works on Pocket. B01 preserves those exact FPGA bytes; the standard BAZSET grayscale platform artwork, author icon, and About text were corrected. The original MiSTer implementation is unchanged.

| Item | Details |
| --- | --- |
| FPGA target | Cyclone V 5CEBA4F23C8 |
| Build software | Quartus Prime Lite 17.0 |
| Logic utilization | 8,934 / 18,480 ALMs (48%) |
| RAM blocks | 202 / 308 M10K (66%) |
| Timing | All 680 independent memory and global path checks passed; +0.120 ns worst slack |
| Video | 320 × 240 horizontal |
| Build project | [source/bonk_pocket.qpf](source/bonk_pocket.qpf) |
| ROM preparation | [tools/rom_builder](tools/rom_builder/) |
| Known limitations | Save/high score persistence unsupported; multiplayer, Dock and extended play coverage not independently qualified |

CPU simulation passed 900 frames with no address exception. Independent captured-frame replay and audio comparison passed. See [timing qualification](TIMING_QUALIFICATION.json) and [release validation](RELEASE_VALIDATION.json). Simulation is not a guarantee of every game path.

### Source and credits

- [Build instructions](BUILD.md) and [FPGA source](source/)
- [ROM Builder tools](tools/)
- [Source hashes](SOURCE_SHA256.json), [provenance](PROVENANCE.json), [license](LICENSE) and [notices](NOTICE.txt)
- MAME Toybox simulation reference: BSD-3-Clause; [license](MAME-BSD-3-Clause.txt). Original program, graphics, audio and MCU ROM dumps are not included.

---

<div align="center">

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) • [X / Twitter](https://x.com/bazset_) • [Slop Goblins Discord](https://discord.gg/epjZXhukK)

**Happy Gaming!**

[Back to the arcade catalogue](../README.md)

</div>
