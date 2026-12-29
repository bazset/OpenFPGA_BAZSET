<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#technos6502"><img src="../docs/assets/arcade/technos6502/marquee-color.jpg" alt="Technos 6502 marquee" width="800"></a>

# Technos 6502

**Technos Japan 6502 boards - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6502/Technos6502_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6502/BAZSET_Technos6502_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Renegade, Super Dodge Ball, U.S. Championship V'Ball, Mat Mania and more of the Technos Japan 6502 boards in one Arcade Multi core. Owner-tested on Analogue Pocket. 26 selectable sets. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X / Y | Buttons 1 to 4, as each game uses them |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6502/Technos6502_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_Technos6502_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/technos6502/common/`.
4. Open openFPGA > Arcade Multi > Technos 6502 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.118 ns worst slack); not every set individually verified; high scores are not saved; no DIP switch menu; Dock and players 2 to 4 not verified. V'Ball starts with its factory setting of 4 players. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Renegade | renegade.zip | renegade.rom |
| Acrobatic Dog-Fight | dogfgt.zip | dogfgt.rom |
| Acrobatic Dog-Fight (USA) | dogfgtu.zip, dogfgt.zip | dogfgtu.rom |
| Bogey Manor | bogeyman.zip | bogeyman.rom |
| But-Ten Ohara's Suit-Cha Luck-A Dog-Fight (Japan) | dogfgtj.zip, dogfgt.zip | dogfgtj.rom |
| Exciting Hour | excthour.zip, matmania.zip | excthour.rom |
| Mania Challenge | maniach.zip | maniach.rom |
| Mania Challenge (Set 2) | maniach2.zip, maniach.zip | maniach2.rom |
| Mat Mania | matmania.zip | matmania.rom |
| Mysterious Stones- Dr. John's Adventure | mystston.zip | mystston.rom |
| Mysterious Stones- Dr. Kick In Adventure | myststono.zip, mystston.zip | myststono.rom |
| Mysterious Stones- Dr. Kick In Adventure (Itisa PCB) | myststonoi.zip, mystston.zip | myststonoi.rom |
| Nekketsu Kouha Kunio-Kun (Japan Bootleg) | kuniokunb.zip, renegade.zip | kuniokunb.rom |
| Nekketsu Kouha Kunio-Kun (Japan) | kuniokun.zip, renegade.zip | kuniokun.rom |
| Nekketsu Koukou Dodgeball Bu (Japan) | nkdodge.zip, spdodgeb.zip | nkdodge.rom |
| Nekketsu Koukou Dodgeball Bu (Japan, Bootleg) | nkdodgeb.zip, spdodgeb.zip | nkdodgeb.rom |
| Renegade (US Bootleg) | renegadeb.zip, renegade.zip | renegadeb.rom |
| Super Dodge Ball | spdodgeb.zip | spdodgeb.rom |
| Syusse Oozumou | ssozumo.zip | ssozumo.rom |
| Tag Team Wrestling | tagteam.zip, bigprowr.zip | tagteam.rom |
| The Big Pro Wrestling! | bigprowr.zip | bigprowr.rom |
| The Big Pro Wrestling! (Set 2) | bigprowra.zip, bigprowr.zip | bigprowra.rom |
| U.S. Championship V'ball | vball.zip | vball.rom |
| U.S. Championship V'ball (Bootleg Of Japan Set) | vball2pjb.zip, vball.zip | vball2pjb.rom |
| U.S. Championship V'ball (Bootleg Of US Set) | vballb.zip, vball.zip | vballb.rom |
| U.S. Championship V'ball (Japan) | vball2pj.zip, vball.zip | vball2pj.rom |

## Credits

- Technos 6502 arcade core and chip cores: **RodimusFVC** ([Arcade-Technos6502_MiSTer](https://github.com/RodimusFVC/Arcade-Technos6502_MiSTer)). Released on Pocket with permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
