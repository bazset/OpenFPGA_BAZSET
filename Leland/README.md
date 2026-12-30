<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#leland"><img src="../docs/assets/arcade/leland/marquee-color.jpg" alt="Leland Multicore marquee" width="800"></a>

# Leland Multicore

**Leland hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Leland/Leland_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Leland/BAZSET_Leland_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Ironman Ivan Stewart's Super Off-Road, Off-Road Track-Pak, Pig Out, Ataxx, Indy Heat and Brute Force on Leland hardware in one Arcade Multi core. Owner-tested on Analogue Pocket. 6 selectable sets. Pick another game from the core settings menu with **Arcade Game**.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Steer / move (docked analog stick also works) |
| A | Gas / Jump / Punch / Place |
| B | Nitro / Throw / Dive |
| Select | Coin |
| Start | Player 1 start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Leland/Leland_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_Leland_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/leland/common/`.
4. Open openFPGA > Arcade Multi > Leland Multicore.

No game ROMs are included.

## Testing and known limits

All six games owner-tested; timing passes; video is retimed from the arcade 65.95 Hz to 60 Hz; no save file, so settings and high scores are not kept; the operator service menu is not mapped; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Use MAME 0.257 archives; split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Ironman Ivan Stewarts Super Off-Road (rev 4) | offroad.zip | offroad.rom |
| Ironman Ivan Stewarts Super Off-Road Track-Pak (rev 4) | offroadt.zip | offroadt.rom |
| Pig Out Dine Like a Swine (rev 2) | pigout.zip | pigout.rom |
| Ataxx (rev 5) | ataxx.zip | ataxx.rom |
| Danny Sullivans Indy Heat (rev 1) | indyheat.zip | indyheat.rom |
| Brute Force | brutforc.zip | brutforc.rom |

## Credits

- Arcade-Leland core: **shimian5** ([MiSTer-devel/Arcade-Leland_MiSTer](https://github.com/MiSTer-devel/Arcade-Leland_MiSTer)), GPL-3.0-or-later.
- tv80 by Guy Hutchison, jt51 by Jose Tejada, 80x86 by Jamie Iles, KF8253, SDRAM by Kevin Coleman.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
