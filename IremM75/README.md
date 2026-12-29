<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#iremm75"><img src="../docs/assets/arcade/iremm75/marquee-color.jpg" alt="Irem M75 Multicore marquee" width="800"></a>

# Irem M75 Multicore

**Irem M75 family arcade boards · from 1988 · ANALOGUE POCKET · Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/IremM75/IremM75_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/IremM75/BAZSET_IremM75_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) · [MRA recipes](mra/README.md) · [Source](source/) · [All BAZSET cores](../)

[Controls](#play-controls) &nbsp; · &nbsp; [Setup](#pocket-setup) &nbsp; · &nbsp; [Games](#arcade-board)

</div>

---

## Welcome

Vigilante, Meikyu Jima, Match It, Shisensho, Sichuan II, Buccaneers, Captain X and Bowmen in one Arcade Multi core. Owner-tested on Analogue Pocket. 21 selectable sets. Pick another game from the core settings menu with **Arcade Game**.

**Content note:** Shisensho and Sichuan II include nude artwork.

<div align="center">

<img src="../docs/assets/references/iremm75/vigilante.png" alt="Vigilante, simulation capture" width="390">
<img src="../docs/assets/references/iremm75/meikyujima.png" alt="Meikyu Jima, simulation capture" width="390">
<img src="../docs/assets/references/iremm75/matchit.png" alt="Match It, simulation capture" width="390">
<img src="../docs/assets/references/iremm75/buccaneers.png" alt="Buccaneers, simulation capture" width="390">

<sub>Captured from simulation of this Pocket build. They are not Pocket captures.</sub>

</div>

## Did you know?

- Vigilante (1988) is widely seen as Irem's follow-up to Kung-Fu Master.
- Meikyu Jima is better known outside Japan as Kickle Cubicle, the name of its NES version.
- Match It is Shisensho, a puzzle that pairs mahjong tiles. This version's title screen credits Tamtex.
- Buccaneers carries the Duintronic name on its title screen.

## Playing tips

- Meikyu Jima ignores coins while its opening warning is on screen.
- R pauses the game. Opening the Pocket menu also pauses it.

## Original hardware

| Board | Games | Processors | Sound |
|---|---|---|---|
| Irem M75 | Vigilante | 2 x Z80 | YM2151 + samples |
| Irem M77 | Meikyu Jima | 2 x Z80 | YM2151 + samples |
| Irem M80 | Match It, Shisensho, Sichuan II | 2 x Z80 | YM2151 + samples |
| M75-based conversions | Buccaneers, Captain X, Bowmen | 2 x Z80 | 2 x YM2203 |

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X | Buttons 1 / 2 / 3 (X only where the game has it) |
| Select | Coin |
| Start | Player 1 start |
| L | Player 2 start |
| R | Pause on / off |

<a name="pocket-setup"></a>

## Installation

1. Download the [core ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/IremM75/IremM75_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Download [`BAZSET_IremM75_ROM_Builder.exe`](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/IremM75/BAZSET_IremM75_ROM_Builder.exe), choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/iremm75/common/`.
4. Open openFPGA > Arcade Multi > Irem M75 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+1.249 ns worst setup slack); not every set individually verified; high scores are not saved; games use their default DIP settings; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Vigilante | vigilant.zip | vigilant.rom |
| Meikyu Jima | kikcubic.zip | kikcubic.rom |
| Match It | matchit.zip | matchit.rom |
| Buccaneers | buccanrs.zip | buccanrs.rom |
| Bowmen | bowmen.zip | bowmen.rom |
| Buccaneers (Set 2) | buccanrsa.zip, buccanrs.zip | buccanrsa.rom |
| Buccaneers (Set 3, Harder) | buccanrsb.zip, buccanrs.zip | buccanrsb.rom |
| Captain X | captainx.zip, buccanrs.zip | captainx.rom |
| Kickle Cubele | kikcubicb.zip, kikcubic.zip | kikcubicb.rom |
| Match It (Bootleg) | matchitb.zip, matchit.zip | matchitb.rom |
| Shisensho - Joshiryo-Hen (Japan, Set 1) | shisen.zip, matchit.zip | shisen.rom |
| Shisensho - Joshiryo-Hen (Japan, Set 2) | shisena.zip, matchit.zip | shisena.rom |
| Sichuan II (Bootleg, Set 1) | sichuan2.zip, matchit.zip | sichuan2.rom |
| Sichuan II (Bootleg, Set 2) | sichuan2a.zip, matchit.zip | sichuan2a.rom |
| Vigilante (Bootleg) | vigilantbl.zip, vigilant.zip | vigilantbl.rom |
| Vigilante (Japan, Rev D) | vigilantd.zip, vigilant.zip | vigilantd.rom |
| Vigilante (US) | vigilanto.zip, vigilant.zip | vigilanto.rom |
| Vigilante (US, Rev B) | vigilantb.zip, vigilant.zip | vigilantb.rom |
| Vigilante (US, Rev G) | vigilantg.zip, vigilant.zip | vigilantg.rom |
| Vigilante (World, Rev A) | vigilanta.zip, vigilant.zip | vigilanta.rom |
| Vigilante (World, Rev C) | vigilantc.zip, vigilant.zip | vigilantc.rom |

## Credits

- Irem M75 arcade core: **Rodimus** ([Arcade-IremM75_MiSTer](https://github.com/RodimusFVC/Arcade-IremM75_MiSTer)). Released on Pocket with his permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Chip models include work based on MAME, ymfm and T80; see [NOTICE](NOTICE.txt) and the source headers.

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) · [Release receipt](RELEASE_RECEIPT.json) · [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
