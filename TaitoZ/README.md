<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#taitoz"><img src="../docs/assets/arcade/taitoz/marquee-color.jpg" alt="Taito Z Multicore marquee" width="800"></a>

# Taito Z Multicore

**Taito - 1989-1991 - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge) ![WIP](https://img.shields.io/badge/WORK-IN_PROGRESS-d97706?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/TaitoZ/TaitoZ_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/TaitoZ/BAZSET_TaitoZ_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

> **Work in progress: this core will be completed when wickerwaka completes his core.** Updates will follow his progress.

---

## Welcome

Four Taito Z System games in one core. Pick a game from the list when you open it. The picture is 4:3.

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bshark"><img src="../docs/assets/references/taito_z/mame/bshark.png" alt="Battle Shark (World) — original arcade gameplay screenshot" width="220"></a><br><b>Battle Shark (World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/bshark">MAME set: bshark</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dblaxle"><img src="../docs/assets/references/taito_z/mame/dblaxle.png" alt="Double Axle (US, Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Double Axle (US, Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dblaxle">MAME set: dblaxle</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/racingb"><img src="../docs/assets/references/taito_z/mame/racingb.png" alt="Racing Beat (World) — original arcade gameplay screenshot" width="220"></a><br><b>Racing Beat (World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/racingb">MAME set: racingb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sci"><img src="../docs/assets/references/taito_z/mame/sci.png" alt="Special Criminal Investigation (World set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Special Criminal Investigation (World set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sci">MAME set: sci</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- **A direct sequel:** S.C.I. follows 1988's Chase H.Q. and swaps the first game's car for a red Nissan 300ZX ([Arcade History](https://www.arcade-history.com/game/2284/)).
- **Later than its title screen:** Battle Shark says 1989 but reached the US in March 1990 ([Arcade History](https://www.arcade-history.com/game/21208/)).
- **More layers:** Double Axle's tilemap chip, the TC0480SCP, has four background planes ([MAME driver notes](https://github.com/mamedev/mame)).

## Playing tips

- **S.C.I.:** save the nitro for when the target is in sight.
- **Driving games:** R1 toggles the gear. There is no on-screen gear indicator yet.

## Inside the arcade hardware

Two 68000 CPUs, large zoomed sprites, a road layer and scrolling tilemaps. S.C.I. and the driving games have a Z80 and a YM2610 for sound.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Arcade |
|---|---|
| D-pad | Steering; aim in Battle Shark (a docked left stick also works) |
| A | Accelerator / Fire |
| B | Brake / Warp |
| X | Gun (S.C.I.) / Reverse (Double Axle) |
| Y | Nitro / Pit In |
| R1 | Gear shift |
| Select | Coin |
| Start | Start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/TaitoZ/TaitoZ_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_TaitoZ_ROM_Builder.exe`, choose a game and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/taitoz/common/`.
4. Open openFPGA > Arcade Multi > Taito Z Multicore.

No game ROMs are included.

## Testing and known limits

Work in progress. All four games reported working by the owner on Analogue Pocket; long play, every control and the docked stick are not individually qualified; the other six Taito Z games are not supported yet; no on-screen gear indicator; no linked cabinets or cabinet motion; no save file; no DIP switch menu. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

The recipes follow the upstream sets (MAME 0.277).

| Game | MAME archives | Pocket output |
|---|---|---|
| Special Criminal Investigation (World set 1) | sci.zip | sci.rom |
| Battle Shark (World) | bshark.zip | bshark.rom |
| Double Axle (US, Rev 1) | dblaxle.zip | dblaxle.rom |
| Racing Beat (World) | racingb.zip | racingb.rom |

## Credits

- FPGA core: **wickerwaka** ([Arcade-TaitoZ_MiSTer](https://github.com/MiSTer-devel/Arcade-TaitoZ_MiSTer)). This is his work, still in progress.
- Thanks to the **MAME team** for the hardware reference.
- Analogue Pocket port and Windows ROM Builder: **BAZSET**.
- Licence: GPL, see [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
