<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#snk68"><img src="../docs/assets/arcade/snk68/marquee-color.jpg" alt="SNK 68K marquee" width="800"></a>

# SNK 68K

**SNK 68000 hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SNK68/SNK68_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SNK68/BAZSET_SNK68_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

P.O.W.: Prisoners of War, Ikari III: The Rescue, Street Smart and SAR: Search and Rescue on SNK 68000 hardware in one Arcade Multi core. Owner-tested on Analogue Pocket. 15 selectable sets. Pick another game from the core settings menu with **Arcade Game**. SAR keeps its vertical shape.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A | Kick / Shoot |
| B | Jump |
| X | Punch |
| L / R | Rotate left / right (rotary games) |
| Select | Coin |
| Start | Player 1 start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SNK68/SNK68_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_SNK68_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/snk68/common/`.
4. Open openFPGA > Arcade Multi > SNK 68K Multicore.

No game ROMs are included.

## Testing and known limits

All games owner-tested; timing passes; high scores are not saved; DIP switches are fixed at the arcade factory defaults; rotary control is on L and R; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Datsugoku - Prisoners of War (Japan) | powj.zip, pow.zip | powj.rom |
| Ikari III - The Rescue (US, Rotary Joystick) | ikari3u.zip, ikari3.zip | ikari3u.rom |
| Ikari III - The Rescue (World Version 1, 8-Way Joystick) | ikari3.zip | ikari3.rom |
| Ikari III - The Rescue (World, Rotary Joystick) | ikari3w.zip, ikari3.zip | ikari3w.rom |
| Ikari Three (Japan, Rotary Joystick) | ikari3j.zip, ikari3.zip | ikari3j.rom |
| Ikari Three (Korea, 8-Way Joystick) | ikari3k.zip, ikari3.zip | ikari3k.rom |
| P.O.W. - Prisoners of War (US Version 1) | pow.zip | pow.rom |
| P.O.W. - Prisoners of War (US Version 1, Mask ROM Sprites) | powa.zip, pow.zip | powa.rom |
| SAR - Search And Rescue (Japan version 3) | searcharj.zip, searchar.zip | searcharj.rom |
| SAR - Search And Rescue (US) | searcharu.zip, searchar.zip | searcharu.rom |
| SAR - Search And Rescue (World) | searchar.zip | searchar.rom |
| Street Smart (Japan version 1) | streetsmj.zip, streetsm.zip | streetsmj.rom |
| Street Smart (US Version 2) | streetsm.zip | streetsm.rom |
| Street Smart (US version 1) | streetsm1.zip, streetsm.zip | streetsm1.rom |
| Street Smart (World version 1) | streetsmw.zip, streetsm.zip | streetsmw.rom |

## Credits

- SNK68 arcade core: **Darren Olafson** and **atrac17** ([va7deo/SNK68](https://github.com/va7deo/SNK68)), GPL.
- fx68k by Jorge Cwik, jtopl and jt7759 by Jose Tejada, T80 by Daniel Wallner.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
