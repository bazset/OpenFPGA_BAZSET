<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#snk68"><img src="../docs/assets/arcade/snk68/marquee-color.jpg" alt="SNK 68K marquee" width="800"></a>

# SNK 68K

**SNK 68000 hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SNK68/SNK68_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SNK68/BAZSET_SNK68_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

P.O.W.: Prisoners of War, Ikari III: The Rescue, Street Smart and SAR: Search and Rescue on SNK 68000 hardware in one Arcade Multi core. Owner-tested on Analogue Pocket. 15 selectable sets. Pick another game from the core settings menu with **Arcade Game**. SAR keeps its vertical shape.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 15 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/powj"><img src="../docs/assets/references/snk68/mame/powj.png" alt="Datsugoku - Prisoners of War (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Datsugoku - Prisoners of War (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/powj">MAME set: powj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ikari3u"><img src="../docs/assets/references/snk68/mame/ikari3u.png" alt="Ikari III - The Rescue (US, Rotary Joystick) — original arcade gameplay screenshot" width="220"></a><br><b>Ikari III - The Rescue (US, Rotary Joystick)</b><br><a href="https://data.spludlow.co.uk/mame/machine/ikari3u">MAME set: ikari3u</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ikari3"><img src="../docs/assets/references/snk68/mame/ikari3.png" alt="Ikari III - The Rescue (World Version 1, 8-Way Joystick) — original arcade gameplay screenshot" width="220"></a><br><b>Ikari III - The Rescue (World Version 1, 8-Way Joystick)</b><br><a href="https://data.spludlow.co.uk/mame/machine/ikari3">MAME set: ikari3</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ikari3w"><img src="../docs/assets/references/snk68/mame/ikari3w.png" alt="Ikari III - The Rescue (World, Rotary Joystick) — original arcade gameplay screenshot" width="220"></a><br><b>Ikari III - The Rescue (World, Rotary Joystick)</b><br><a href="https://data.spludlow.co.uk/mame/machine/ikari3w">MAME set: ikari3w</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ikari3j"><img src="../docs/assets/references/snk68/mame/ikari3j.png" alt="Ikari Three (Japan, Rotary Joystick) — original arcade gameplay screenshot" width="220"></a><br><b>Ikari Three (Japan, Rotary Joystick)</b><br><a href="https://data.spludlow.co.uk/mame/machine/ikari3j">MAME set: ikari3j</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ikari3k"><img src="../docs/assets/references/snk68/mame/ikari3k.png" alt="Ikari Three (Korea, 8-Way Joystick) — original arcade gameplay screenshot" width="220"></a><br><b>Ikari Three (Korea, 8-Way Joystick)</b><br><a href="https://data.spludlow.co.uk/mame/machine/ikari3k">MAME set: ikari3k</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pow"><img src="../docs/assets/references/snk68/mame/pow.png" alt="P.O.W. - Prisoners of War (US Version 1) — original arcade gameplay screenshot" width="220"></a><br><b>P.O.W. - Prisoners of War (US Version 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pow">MAME set: pow</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/powa"><img src="../docs/assets/references/snk68/mame/powa.png" alt="P.O.W. - Prisoners of War (US Version 1, Mask ROM Sprites) — original arcade gameplay screenshot" width="220"></a><br><b>P.O.W. - Prisoners of War (US Version 1, Mask ROM Sprites)</b><br><a href="https://data.spludlow.co.uk/mame/machine/powa">MAME set: powa</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/searcharj"><img src="../docs/assets/references/snk68/mame/searcharj.png" alt="SAR - Search And Rescue (Japan version 3) — original arcade gameplay screenshot" width="220"></a><br><b>SAR - Search And Rescue (Japan version 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/searcharj">MAME set: searcharj</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/searcharu"><img src="../docs/assets/references/snk68/mame/searcharu.png" alt="SAR - Search And Rescue (US) — original arcade gameplay screenshot" width="220"></a><br><b>SAR - Search And Rescue (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/searcharu">MAME set: searcharu</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/searchar"><img src="../docs/assets/references/snk68/mame/searchar.png" alt="SAR - Search And Rescue (World) — original arcade gameplay screenshot" width="220"></a><br><b>SAR - Search And Rescue (World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/searchar">MAME set: searchar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/streetsmj"><img src="../docs/assets/references/snk68/mame/streetsmj.png" alt="Street Smart (Japan version 1) — original arcade gameplay screenshot" width="220"></a><br><b>Street Smart (Japan version 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/streetsmj">MAME set: streetsmj</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/streetsm1"><img src="../docs/assets/references/snk68/mame/streetsm1.png" alt="Street Smart (US version 1) — original arcade gameplay screenshot" width="220"></a><br><b>Street Smart (US version 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/streetsm1">MAME set: streetsm1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/streetsm"><img src="../docs/assets/references/snk68/mame/streetsm.png" alt="Street Smart (US Version 2) — original arcade gameplay screenshot" width="220"></a><br><b>Street Smart (US Version 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/streetsm">MAME set: streetsm</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/streetsmw"><img src="../docs/assets/references/snk68/mame/streetsmw.png" alt="Street Smart (World version 1) — original arcade gameplay screenshot" width="220"></a><br><b>Street Smart (World version 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/streetsmw">MAME set: streetsmw</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Ikari III: The Rescue (1989) is the third Ikari Warriors game. ([source](https://www.hardcoregaming101.net/ikari-iii-the-rescue/))
- The original Ikari III and SAR cabinets used rotary joysticks that could be twisted to aim. ([source](https://arcade-museum.com/Videogame/ikari-iii-the-rescue))
- P.O.W. (1988) is known in Japan as Datsugoku, meaning prison break. ([source](https://en.wikipedia.org/wiki/P.O.W.:_Prisoners_of_War))

<a name="play-tips"></a>

## Playing tips

- In P.O.W., pick up dropped weapons while you can.
- In the brawlers, avoid letting enemies get on both sides of you.
- In SAR, keep moving and clear the shooters first.

## The hardware

SNK's 68000 board: Motorola 68000 main CPU, Z80 sound CPU, Yamaha YM3812 and uPD7759 sound.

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
