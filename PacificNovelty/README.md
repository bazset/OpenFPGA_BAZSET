<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#pacificnovelty"><img src="../docs/assets/arcade/pacificnovelty/marquee-color.jpg" alt="Pacific Novelty Multicore marquee" width="800"></a>

# Pacific Novelty Multicore

**Pacific Novelty 1981-1982 - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PacificNovelty/PacificNovelty_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PacificNovelty/BAZSET_PacificNovelty_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Pacific Novelty's arcade games on Analogue Pocket: Thief, Shark Attack, NATO Defense and The Amazing Adventures of Mr. F. Lea in one Arcade Multi core. Owner-tested.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/natodef"><img src="../docs/assets/references/pacific_novelty/mame/natodef.png" alt="NATO Defense — original arcade gameplay screenshot" width="220"></a><br><b>NATO Defense</b><br><a href="https://data.spludlow.co.uk/mame/machine/natodef">MAME set: natodef</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/natodefa"><img src="../docs/assets/references/pacific_novelty/mame/natodefa.png" alt="NATO Defense (Alternate Mazes) — original arcade gameplay screenshot" width="220"></a><br><b>NATO Defense (Alternate Mazes)</b><br><a href="https://data.spludlow.co.uk/mame/machine/natodefa">MAME set: natodefa</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sharkatt"><img src="../docs/assets/references/pacific_novelty/mame/sharkatt.png" alt="Shark Attack — original arcade gameplay screenshot" width="220"></a><br><b>Shark Attack</b><br><a href="https://data.spludlow.co.uk/mame/machine/sharkatt">MAME set: sharkatt</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mrflea"><img src="../docs/assets/references/pacific_novelty/mame/mrflea.png" alt="The Amazing Adventures Of Mr. F. Lea — original arcade gameplay screenshot" width="220"></a><br><b>The Amazing Adventures Of Mr. F. Lea</b><br><a href="https://data.spludlow.co.uk/mame/machine/mrflea">MAME set: mrflea</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/thief"><img src="../docs/assets/references/pacific_novelty/mame/thief.png" alt="Thief — original arcade gameplay screenshot" width="220"></a><br><b>Thief</b><br><a href="https://data.spludlow.co.uk/mame/machine/thief">MAME set: thief</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Pacific Novelty was founded by Bernie Stolar, who later became president of Sega of America. ([source](https://www.hardcoregaming101.net/shark-attack/))
- Shark Attack began life as Deep Death (1980), and played real speech from a cassette tape. ([source](https://www.hardcoregaming101.net/shark-attack/))
- Thief, a maze chase, was the company's biggest success. ([source](https://en.wikipedia.org/wiki/Pacific_Novelty))

<a name="play-tips"></a>

## Playing tips

- In Thief, use the whole maze to split up the police cars.
- In Shark Attack, mind the spears while you chase divers.
- In NATO Defense, keep an eye on your ammunition.

## The hardware

Pacific Novelty's own early-1980s arcade board.

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X / Y | Game buttons |
| Select | Coin |
| Start | 1 player start |
| R | 2 player start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PacificNovelty/PacificNovelty_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_PacificNovelty_ROM_Builder.exe`, choose a game and your own MAME ZIPs or folder.
3. Choose the SD card root and build. Files go to `Assets/pacificnovelty/common/`.
4. Open openFPGA > Arcade Multi > Pacific Novelty and pick a game.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.119 ns worst slack); nothing is saved (no high scores); two-player controls and Dock not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

| Game | MAME archives | Pocket output |
|---|---|---|
| Thief | thief.zip | thief.rom |
| NATO Defense | natodef.zip | natodef.rom |
| NATO Defense (Alternate Mazes) | natodefa.zip, natodef.zip | natodefa.rom |
| Shark Attack | sharkatt.zip | sharkatt.rom |
| The Amazing Adventures Of Mr. F. Lea | mrflea.zip | mrflea.rom |

## Credits

- Pacific Novelty arcade core and chip cores: **RodimusFVC**. Released on Pocket with permission.
- **Tip RodimusFVC:** [https://ko-fi.com/rodimusfvc](https://ko-fi.com/rodimusfvc)
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
