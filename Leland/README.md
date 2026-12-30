<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#leland"><img src="../docs/assets/arcade/leland/marquee-color.jpg" alt="Leland Multicore marquee" width="800"></a>

# Leland Multicore

**Leland hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Leland/Leland_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Leland/BAZSET_Leland_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Ironman Ivan Stewart's Super Off-Road, Off-Road Track-Pak, Pig Out, Ataxx, Indy Heat and Brute Force on Leland hardware in one Arcade Multi core. Owner-tested on Analogue Pocket. 6 selectable sets. Pick another game from the core settings menu with **Arcade Game**.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ataxx"><img src="../docs/assets/references/leland/mame/ataxx.png" alt="Ataxx (rev 5) — original arcade gameplay screenshot" width="220"></a><br><b>Ataxx (rev 5)</b><br><a href="https://data.spludlow.co.uk/mame/machine/ataxx">MAME set: ataxx</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/brutforc"><img src="../docs/assets/references/leland/mame/brutforc.png" alt="Brute Force — original arcade gameplay screenshot" width="220"></a><br><b>Brute Force</b><br><a href="https://data.spludlow.co.uk/mame/machine/brutforc">MAME set: brutforc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/indyheat"><img src="../docs/assets/references/leland/mame/indyheat.png" alt="Danny Sullivan&#x27;s Indy Heat (rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Danny Sullivan&#x27;s Indy Heat (rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/indyheat">MAME set: indyheat</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/offroad"><img src="../docs/assets/references/leland/mame/offroad.png" alt="Ironman Ivan Stewart&#x27;s Super Off-Road (rev 4) — original arcade gameplay screenshot" width="220"></a><br><b>Ironman Ivan Stewart&#x27;s Super Off-Road (rev 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/offroad">MAME set: offroad</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/offroadt"><img src="../docs/assets/references/leland/mame/offroadt.png" alt="Ironman Ivan Stewart&#x27;s Super Off-Road Track-Pak (rev 4) — original arcade gameplay screenshot" width="220"></a><br><b>Ironman Ivan Stewart&#x27;s Super Off-Road Track-Pak (rev 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/offroadt">MAME set: offroadt</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pigout"><img src="../docs/assets/references/leland/mame/pigout.png" alt="Pig Out Dine Like a Swine! (rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Pig Out Dine Like a Swine! (rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pigout">MAME set: pigout</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- The original Super Off Road cabinet had three steering wheels, so three people could race at once. ([source](https://www.giantbomb.com/games/3030-9509/))
- The game is endorsed by professional off-road racer Ivan "Ironman" Stewart. ([source](https://en.wikipedia.org/wiki/Super_Off-Road))
- The Track-Pak upgrade added eight new arena tracks. ([source](https://arcade-museum.com/Videogame/ironman-ivan-stewarts-super-off-road-track-pak))

<a name="play-tips"></a>

## Playing tips

- In the racing games, spend nitro on the straights and jumps, not in tight corners.
- Buy tyres and acceleration early.
- In Ataxx, think about what your opponent can capture next turn.

## The hardware

The Leland Corporation's late-1980s arcade hardware.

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
