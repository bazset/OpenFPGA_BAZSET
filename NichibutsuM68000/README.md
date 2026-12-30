<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#nichibutsum68000"><img src="../docs/assets/arcade/nichibutsum68000/marquee-color.jpg" alt="Nichibutsu M68000 Multicore marquee" width="800"></a>

# Nichibutsu M68000 Multicore

**Nichibutsu 68000 hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuM68000/NichibutsuM68000_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuM68000/BAZSET_NichibutsuM68000_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Terra Cresta, Soldier Girl Amazon and Kid no Hore Hore Daisakusen on Nichibutsu's 68000 hardware in one Arcade Multi core. Owner-tested on Analogue Pocket. 10 selectable sets, shown in their original vertical orientation.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A | Cannon Beam / Sword Beam / Dig or Bury |
| B | Formation / Stop Bullet / Open or Close Door |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |
| L | Pause |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuM68000/NichibutsuM68000_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_NichibutsuM68000_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/nichibutsu68k/common/`.
4. Open openFPGA > Arcade Multi > Nichibutsu M68000 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested on Analogue Pocket; timing passes; no save file, so high scores are not kept; Terra Cresta YM2203 (terracren) is not supported; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Use MAME 0.288 archives; split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Terra Cresta (YM3526 set 1) | terracre.zip | terracre.rom |
| Terra Cresta (YM3526 set 2) | terracreo.zip, terracre.zip | terracreo.rom |
| Terra Cresta (YM3526 set 3) | terracrea.zip, terracre.zip | terracrea.rom |
| Soldier Girl Amazon | amazon.zip | amazon.rom |
| Soldier Girl Amazon (Tecfri license) | amazont.zip, amazon.zip | amazont.rom |
| Sei Senshi Amatelass | amatelas.zip, amazon.zip | amatelas.rom |
| Kid no Hore Hore Daisakusen | horekid.zip | horekid.rom |
| Kid no Hore Hore Daisakusen (bootleg set 1) | horekidb.zip, horekid.zip | horekidb.rom |
| Kid no Hore Hore Daisakusen (bootleg set 2) | horekidb2.zip, horekid.zip | horekidb2.rom |
| Booby Kids (Italian manufactured graphic hack - bootleg of Kid no Hore Hore Daisakusen (bootleg)) | boobhack.zip, horekid.zip | boobhack.rom |

## Credits

- Arcade-TerraCresta core: **Erin / Darren Olafson (va7deo)** with **atrac17**, maintained by **TheJesusfish** ([MiSTer-devel/Arcade-TerraCresta_MiSTer](https://github.com/MiSTer-devel/Arcade-TerraCresta_MiSTer)), GPL-2.0.
- fx68k by Jorge Cwik, jtopl by Jose Tejada, T80 by Daniel Wallner.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
