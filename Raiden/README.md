<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#raiden"><img src="../docs/assets/arcade/raiden/marquee-color.jpg" alt="Raiden Multicore marquee" width="800"></a>

# Raiden Multicore

**Seibu Kaihatsu · ANALOGUE POCKET · Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Raiden/Raiden_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Raiden/BAZSET_Raiden_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) · [MRA recipes](mra/README.md) · [Source](source/) · [All BAZSET cores](../)

</div>

---

## Welcome

Raiden, Raiden II and Raiden DX in one Arcade Multi core. Owner-tested on Analogue Pocket. Eight selectable sets. Pick another game from the core settings menu with **Arcade Game**.

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/raidenj"><img src="../docs/assets/references/raiden/mame/raidenj.png" alt="Raiden (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/raidenj">MAME set: raidenj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/raidenk"><img src="../docs/assets/references/raiden/mame/raidenk.png" alt="Raiden (Korea) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden (Korea)</b><br><a href="https://data.spludlow.co.uk/mame/machine/raidenk">MAME set: raidenk</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/raident"><img src="../docs/assets/references/raiden/mame/raident.png" alt="Raiden (Taiwan) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden (Taiwan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/raident">MAME set: raident</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/raidenu"><img src="../docs/assets/references/raiden/mame/raidenu.png" alt="Raiden (US) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/raidenu">MAME set: raidenu</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/raidenb"><img src="../docs/assets/references/raiden/mame/raidenb.png" alt="Raiden (World set 2, newer hardware) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden (World set 2, newer hardware)</b><br><a href="https://data.spludlow.co.uk/mame/machine/raidenb">MAME set: raidenb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/raiden"><img src="../docs/assets/references/raiden/mame/raiden.png" alt="Raiden (World) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden (World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/raiden">MAME set: raiden</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/raidendx"><img src="../docs/assets/references/raiden/mame/raidendx.png" alt="Raiden DX (UK) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden DX (UK)</b><br><a href="https://data.spludlow.co.uk/mame/machine/raidendx">MAME set: raidendx</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/raiden2"><img src="../docs/assets/references/raiden/mame/raiden2.png" alt="Raiden II (US, set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden II (US, set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/raiden2">MAME set: raiden2</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Raiden reached arcades in April 1990, published by Tecmo in Japan ([Wikipedia](https://en.wikipedia.org/wiki/Raiden_(video_game))).
- Its story is set in 2090, after an alien race called the Crystals invades Earth ([Wikipedia](https://en.wikipedia.org/wiki/Raiden_(video_game))).
- Raiden II followed in 1993, and Raiden DX, an alternate version of it, in 1994 ([Wikipedia](https://en.wikipedia.org/wiki/Raiden_II)).

## Playing tips

- Save a bomb for when the screen fills up; it is your escape button.
- Learn one stage at a time. Enemy waves arrive in the same places each run.
- In Raiden DX, start with the training course to get used to the game.

## Original arcade hardware

Seibu Kaihatsu boards with NEC V30 processors and a Z80 for sound. Raiden II and DX add Seibu's COP co-processor.

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A | Fire |
| B | Bomb |
| Select | Coin |
| Start | Start |

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Raiden/Raiden_Pocket.zip) and unzip it to the root of your Pocket SD card.
2. Run `BAZSET_Raiden_ROM_Builder.exe`, choose a game and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/raiden/common/`.
4. Open openFPGA > Arcade Multi > Seibu Raiden Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; not every set individually verified. FPGA timing is not fully met (worst setup slack -0.746 ns Raiden, -9.050 ns Raiden II / DX), so behaviour may vary between units; high scores are not saved; player 2 and Dock not verified. See the [verification notes](verification/README.md).

## Supported games and ROMs

| Game | MAME archives | Pocket output |
|---|---|---|
| Raiden (World) | raiden.zip | Raiden (World).rom |
| Raiden (World set 2, newer hardware) | raidenb.zip, raiden.zip | Raiden (World set 2, newer hardware).rom |
| Raiden (Japan) | raidenj.zip, raiden.zip | Raiden (Japan).rom |
| Raiden (US) | raidenu.zip, raiden.zip | Raiden (US).rom |
| Raiden (Korea) | raidenk.zip, raiden.zip | Raiden (Korea).rom |
| Raiden (Taiwan) | raident.zip, raiden.zip | Raiden (Taiwan).rom |
| Raiden II (US, set 1) | raiden2.zip | Raiden II (US, set 1).rom |
| Raiden DX (UK) | raidendx.zip, raiden2.zip | Raiden DX (UK).rom |

## Credits

- Raiden and Raiden II / DX arcade cores: **rmonic79** ([rm-Raiden_MiSTer](https://github.com/rmonic79/rm-Raiden_MiSTer), [Arcade-Raiden2_MiSTer](https://github.com/rmonic79/Arcade-Raiden2_MiSTer)), GPL-3.0.
- V30 CPU (x86sv): **Rodimus**, used with permission. [Tip him on Ko-fi](https://ko-fi.com/rodimusfvc).
- Sound chips: Jose Tejada (jtopl, jt51, jt6295). Z80: T80 authors.
- Analogue Pocket port and Windows ROM Builder: BAZSET.

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) · [Release receipt](RELEASE_RECEIPT.json) · [Notices](NOTICE.txt)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
