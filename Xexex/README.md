<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<img src="../docs/assets/arcade/xexex/marquee-color.jpg" alt="Xexex marquee" width="800">

# Xexex

**KONAMI · 1991 · ANALOGUE POCKET**

![Core](https://img.shields.io/badge/CORE-1.0.0-8b5cf6?style=for-the-badge) ![Platform](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![Release](https://img.shields.io/badge/POCKET-Download_available-2ea44f?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Pocket_Core_1.0.0-238636?style=for-the-badge&logo=github)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Xexex/Xexex_Pocket.zip)
[![ROM Builder](https://img.shields.io/badge/DOWNLOAD-ROM_Builder-f5bc2b?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Xexex/BAZSET_Xexex_ROM_Builder.exe)

[Follow BAZSET](https://www.patreon.com/c/bazset) · [X / Twitter](https://x.com/bazset_) · [FPGA Source](source/) · [MRA recipes](mra/README.md) · [All BAZSET Cores](../)

[Controls](#play-controls) · [Setup](#pocket-setup) · [Playing tips](#play-tips) · [Hardware](#arcade-board)

</div>

## Welcome to Xexex

Konami's 1991 side-scrolling shooter: fly the Flintlock, use the tentacled Flint and rescue Princess Irene from Klaus. Known as Orius in North America, it mixes the Gradius style with a tentacled companion weapon. Until a PSP compilation in 2007 it had no home version.

The package holds four versions of the one game: Europe (EAA), Orius (USA, UAA), Asia (AAA) and Japan (JAA).

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/orius"><img src="../docs/assets/references/xexex/mame/orius.png" alt="Orius (FF ver UAA) — original arcade gameplay screenshot" width="220"></a><br><b>Orius (FF ver UAA)</b><br><a href="https://data.spludlow.co.uk/mame/machine/orius">MAME set: orius</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/xexexa"><img src="../docs/assets/references/xexex/mame/xexexa.png" alt="Xexex (FF ver AAA) — original arcade gameplay screenshot" width="220"></a><br><b>Xexex (FF ver AAA)</b><br><a href="https://data.spludlow.co.uk/mame/machine/xexexa">MAME set: xexexa</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/xexex"><img src="../docs/assets/references/xexex/mame/xexex.png" alt="Xexex (FF ver EAA) — original arcade gameplay screenshot" width="220"></a><br><b>Xexex (FF ver EAA)</b><br><a href="https://data.spludlow.co.uk/mame/machine/xexex">MAME set: xexex</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/xexexj"><img src="../docs/assets/references/xexex/mame/xexexj.png" alt="Xexex (FF ver JAA) — original arcade gameplay screenshot" width="220"></a><br><b>Xexex (FF ver JAA)</b><br><a href="https://data.spludlow.co.uk/mame/machine/xexexj">MAME set: xexexj</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Pocket controls

| Pocket input | Action |
| --- | --- |
| D-pad | Move the Flintlock |
| A | Shot |
| B | Flint |
| SELECT | Insert coin |
| START | Start game |

<a name="pocket-setup"></a>

## Installation

1. [Download the core ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Xexex/Xexex_Pocket.zip) and copy `Assets`, `Cores` and `Platforms` to the root of your SD card.
2. [Download the ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Xexex/BAZSET_Xexex_ROM_Builder.exe) (Windows, separate from the ZIP) and point it at your own `xexex.zip` MAME set.
3. The builder makes two files per version, the game (`.rom`) and its 128-byte factory settings (`.nv`). Both belong in `Assets/xexex/common/`.
4. Start Xexex from the openFPGA menu and pick a version. Loading takes a while.

> **No game ROMs are included.** You supply your own.

## Tested and known limits

The BAZSET owner played the released bitstream on an Analogue Pocket and reported that it works.

- Choosing another version from inside the running core hung on the loading squares in one test build; quit the core and open it again to change version.
- Dock and player 2 not verified.
- High scores and settings are not saved.
- Settings are fixed at the factory defaults.
- Not every version checked in every stage.

[Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

<a name="play-tips"></a>

## Playing tips

- The Flint is your tool as much as your gun: learn what it does when it is out ahead of the ship compared with when it is with you.
- Overseas and Japanese releases play differently in places, so try both.

<a name="arcade-board"></a>

## Inside the arcade hardware

Konami board GX067: a 68000 main CPU, a Z80 for sound, a YM2151 and a K054539 PCM chip, with Konami's custom tile, sprite and K053250 raster-effect chips.

*Game history: [Wikipedia](https://en.wikipedia.org/wiki/Xexex), [Hardcore Gaming 101](https://www.hardcoregaming101.net/xexex/), [Arcade History](https://www.arcade-history.com/game/3219/).*

## Source and credits

- Arcade core: [jlrh/konami-fpga](https://github.com/jlrh/konami-fpga) (GPL-3.0).
- Built on [JTFRAME / jtcores](https://github.com/jotego/jtcores) by Jose Tejada (GPL-3.0).
- Pocket port: BAZSET. [Source](source/) · [Build notes](BUILD.md) · [Notices](NOTICE.txt)

---

<div align="center">

## Follow BAZSET

[![Patreon](https://img.shields.io/badge/CHAT%20%26%20QUIPS-Patreon-181818?style=for-the-badge&logo=patreon&logoColor=white)](https://www.patreon.com/c/bazset) [![Discord](https://img.shields.io/badge/JOIN-Slop_Goblins-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/epjZXhukK) [![X](https://img.shields.io/badge/FOLLOW-%40bazset__-181818?style=for-the-badge&logo=x&logoColor=white)](https://x.com/bazset_)

**Happy Gaming!**

</div>
