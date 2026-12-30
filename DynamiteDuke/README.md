<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#dynamiteduke"><img src="../docs/assets/arcade/dynamiteduke/marquee-color.jpg" alt="Dynamite Duke Multicore marquee" width="800"></a>

# Dynamite Duke Multicore

**Seibu Kaihatsu - 1989 - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/DynamiteDuke/DynamiteDuke_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/DynamiteDuke/BAZSET_DynamiteDuke_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Dynamite Duke and The Double Dynamites, Seibu Kaihatsu's 1989 over-the-shoulder shooter, in one Arcade Multi core with seven selectable sets. Pick a set from the list when you open the core.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dynduke"><img src="../docs/assets/references/dynamite_duke/mame/dynduke.png" alt="Dynamite Duke (Europe, 03SEP89) — original arcade gameplay screenshot" width="220"></a><br><b>Dynamite Duke (Europe, 03SEP89)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dynduke">MAME set: dynduke</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dyndukea"><img src="../docs/assets/references/dynamite_duke/mame/dyndukea.png" alt="Dynamite Duke (Europe, 25JUL89) — original arcade gameplay screenshot" width="220"></a><br><b>Dynamite Duke (Europe, 25JUL89)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dyndukea">MAME set: dyndukea</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dyndukej"><img src="../docs/assets/references/dynamite_duke/mame/dyndukej.png" alt="Dynamite Duke (Japan, 03SEP89) — original arcade gameplay screenshot" width="220"></a><br><b>Dynamite Duke (Japan, 03SEP89)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dyndukej">MAME set: dyndukej</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dyndukeja"><img src="../docs/assets/references/dynamite_duke/mame/dyndukeja.png" alt="Dynamite Duke (Japan, 25JUL89) — original arcade gameplay screenshot" width="220"></a><br><b>Dynamite Duke (Japan, 25JUL89)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dyndukeja">MAME set: dyndukeja</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dyndukeu"><img src="../docs/assets/references/dynamite_duke/mame/dyndukeu.png" alt="Dynamite Duke (US, 25JUL89) — original arcade gameplay screenshot" width="220"></a><br><b>Dynamite Duke (US, 25JUL89)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dyndukeu">MAME set: dyndukeu</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dbldynj"><img src="../docs/assets/references/dynamite_duke/mame/dbldynj.png" alt="The Double Dynamites (Japan, 13NOV89) — original arcade gameplay screenshot" width="220"></a><br><b>The Double Dynamites (Japan, 13NOV89)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dbldynj">MAME set: dbldynj</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dbldynu"><img src="../docs/assets/references/dynamite_duke/mame/dbldynu.png" alt="The Double Dynamites (US, 13NOV89) — original arcade gameplay screenshot" width="220"></a><br><b>The Double Dynamites (US, 13NOV89)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dbldynu">MAME set: dbldynu</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Pocket controls

| Pocket | Arcade |
|---|---|
| D-pad | 8-way stick |
| A | Button 1 |
| B | Button 2 |
| X | Button 3 |
| Select | Coin |
| Start | Start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/DynamiteDuke/DynamiteDuke_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_DynamiteDuke_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/dynduke/common/`.
4. Open openFPGA > Arcade Multi > Dynamite Duke Multicore.

No game ROMs are included.

## Testing and known limits

Timing passes; in simulation Dynamite Duke reaches Mission 1 with sprites and sound and The Double Dynamites boots to title; the other sets were not simulated; per-set hardware results are not recorded; no save file, so high scores are not kept; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Use MAME 0.264 archives; The Double Dynamites sets also need `dynduke.zip`.

| Game | MAME archives | Pocket output |
|---|---|---|
| Dynamite Duke (Europe, 03SEP89) | dynduke.zip | dynduke.rom |
| Dynamite Duke (Europe, 25JUL89) | dynduke.zip | dyndukea.rom |
| Dynamite Duke (Japan, 03SEP89) | dynduke.zip | dyndukej.rom |
| Dynamite Duke (Japan, 25JUL89) | dynduke.zip | dyndukeja.rom |
| Dynamite Duke (US, 25JUL89) | dynduke.zip | dyndukeu.rom |
| The Double Dynamites (Japan, 13NOV89) | dbldynj.zip, dynduke.zip | dbldynj.rom |
| The Double Dynamites (US, 13NOV89) | dbldynj.zip, dynduke.zip | dbldynu.rom |

## Did you know?

- **One game, two names:** The Double Dynamites is the version that lets two players fight at once ([Wikipedia](https://en.wikipedia.org/wiki/Dynamite_Duke)).
- **A memorial:** the game was released in memory of Hironori Watsuo, and was licensed to Fabtek for the US ([Arcade History](https://www.arcade-history.com/game/681/)).
- **Family tree:** it follows Seibu's Cabal-style shooting, after Empire City: 1931 and Dead Angle ([Wikipedia](https://en.wikipedia.org/wiki/Dynamite_Duke)).

## Playing tips

Keep moving while you shoot, and save your stronger attack for when the screen fills up.

## Inside the arcade hardware

Two NEC V30 CPUs, a Seibu sound board with a Z80, YM3812 and OKI M6295.

## Credits

- Original FPGA core: **TomSVR** ([TomSVR-Arcade-Cores](https://github.com/rtype-cpu/TomSVR-Arcade-Cores)), GPL-3.0. An unofficial core, not by jotego.
- JTFRAME, jtopl, jt6295 and the SEI80BU decryption: **Jose Tejada (jotego)**, GPL-3.0.
- x86sv V30 CPU: **Rodimus (RodimusFVC)**. [Tip him on Ko-fi](https://ko-fi.com/rodimusfvc).
- T80 Z80 CPU: **Daniel Wallner** and later maintainers, including Sorgelig.
- Thanks to **Martin Donlon (wickerwaka)**, whose V30 the original core uses (not in this build), and to the **MAME team** for the hardware reference.
- Analogue Pocket port and Windows ROM Builder: **BAZSET**.
- Licence texts are in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
