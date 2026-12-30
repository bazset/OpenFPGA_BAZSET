<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#midwaymcr"><img src="../docs/assets/arcade/midwaymcr/marquee-color.jpg" alt="Bally Midway MCR marquee" width="800"></a>

# Bally Midway MCR

**Bally Midway MCR I, II and III arcade boards - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-233336?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/MidwayMCR/MidwayMCR_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-233336?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/MidwayMCR/BAZSET_MidwayMCR_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Tapper, Tron, Discs of Tron, Satan's Hollow, Journey, Timber and more Bally Midway MCR I, II and III games in one Arcade Multi core. Owner-tested on Analogue Pocket. 33 selectable sets. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move; turns the dial or wheel in Kick and Demolition Derby and rolls the Wacko trackball |
| A / B / X / Y | Buttons 1 to 4, as each game uses them |
| Y / X | Turn the aiming spinner in Tron and Kozmik Kroozr |
| L / R | Turn the aiming spinner in Discs of Tron |
| A / B / X / Y | Wacko: fire right / down / up / left |
| L | Button 5 (Draw Poker Hold 5, Two Tigers Dogfight Start) |
| Select | Coin |
| Start | Player 1 start (Draw Poker: Deal) |
| R | Player 2 start (Discs of Tron: R + Start) |

Service, test, tilt and Draw Poker's Stand, Cancel and operator keys are not mapped.

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/MidwayMCR/MidwayMCR_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_MidwayMCR_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/midwaymcr/common/`.
4. Open openFPGA > Arcade Multi > Bally Midway MCR Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.117 ns worst slack); not every set individually verified; Solar Fox (Cabaret) is not included; 480-line interlaced picture modes show half the vertical detail; no Journey or Two Tigers tape music; high scores and game settings are not saved; no DIP switch menu; Dock and players 2 to 4 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Demolition Derby (Cocktail) | demoderbc.zip, demoderb.zip, midssio.zip | demoderbc.rom |
| Demolition Derby | demoderb.zip, midssio.zip | demoderb.rom |
| Discs Of Tron (Environmental, Prototype, 8-9-83) | dotronep.zip, dotron.zip, midssio.zip | dotronep.rom |
| Discs Of Tron (Upright) | dotron.zip, midssio.zip | dotron.rom |
| Discs Of Tron (Upright, 9-22-83) | dotrona.zip, dotron.zip, midssio.zip | dotrona.rom |
| Discs Of Tron | dotrone.zip, dotron.zip, midssio.zip | dotrone.rom |
| Domino Man (Set 2) | dominoa.zip, domino.zip, midssio.zip | dominoa.rom |
| Domino Man | domino.zip, midssio.zip | domino.rom |
| Draw Poker | dpoker.zip, midssio.zip | dpoker.rom |
| Journey | journey.zip, midssio.zip | journey.rom |
| Kick (Cocktail) | kickc.zip, kick.zip, midssio.zip | kickc.rom |
| Kick | kick.zip, midssio.zip | kick.rom |
| Kickman (Upright) | kickman.zip, kick.zip, midssio.zip | kickman.rom |
| Kozmik Kroozr | kroozr.zip, midssio.zip | kroozr.rom |
| Satan's Hollow (Set 2) | shollow2.zip, shollow.zip, midssio.zip | shollow2.rom |
| Satan's Hollow | shollow.zip, midssio.zip | shollow.rom |
| Solar Fox | solarfox.zip, midssio.zip | solarfox.rom |
| Tapper (Budweiser, 1-12-84) | tappera.zip, tapper.zip, midssio.zip | tappera.rom |
| Tapper (Budweiser, 1-27-84 - Alternate Graphics) | tapperg.zip, tapper.zip, midssio.zip | tapperg.rom |
| Tapper (Budweiser, 12-9-83) | tapperb.zip, tapper.zip, midssio.zip | tapperb.rom |
| Tapper (Root Beer) | rbtapper.zip, tapper.zip, midssio.zip | rbtapper.rom |
| Tapper (Suntory) | sutapper.zip, tapper.zip, midssio.zip | sutapper.rom |
| Tapper | tapper.zip, midssio.zip | tapper.rom |
| Timber | timber.zip, midssio.zip | timber.rom |
| Tron (5-12) | tron5.zip, tron.zip, midssio.zip | tron5.rom |
| Tron (6-15) | tron4.zip, tron.zip, midssio.zip | tron4.rom |
| Tron (6-17) | tron3.zip, tron.zip, midssio.zip | tron3.rom |
| Tron (6-25) | tron2.zip, tron.zip, midssio.zip | tron2.rom |
| Tron (Germany) | tronger.zip, tron.zip, midssio.zip | tronger.rom |
| Tron | tron.zip, midssio.zip | tron.rom |
| Two Tigers (Tron Conversion) | twotigerc.zip, twotiger.zip, midssio.zip | twotigerc.rom |
| Two Tigers | twotiger.zip, midssio.zip | twotiger.rom |
| Wacko | wacko.zip, midssio.zip | wacko.rom |

## Credits

- Bally Midway MCR arcade core and chip cores: **RodimusFVC** ([Arcade-BallyMidwayMCR_MiSTer](https://github.com/RodimusFVC/Arcade-BallyMidwayMCR_MiSTer)). Released on Pocket with permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

**Support RodimusFVC:** this core uses his work. If you enjoy it, you can [tip him on Ko-fi](https://ko-fi.com/rodimusfvc).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
