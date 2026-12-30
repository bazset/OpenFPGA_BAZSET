<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#seibuspi"><img src="../docs/assets/arcade/seibuspi/marquee-color.jpg" alt="Seibu SPI Multicore marquee" width="800"></a>

# Seibu SPI Multicore

**SEIBU KAIHATSU &middot; 1995-1998 &middot; ANALOGUE POCKET &middot; Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SeibuSPI/SeibuSPI_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SeibuSPI/BAZSET_SeibuSPI_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) &nbsp; [ROM details](mra/README.md) &nbsp; [Source](source/) &nbsp; [All BAZSET cores](../)

[Controls](#play-controls) &nbsp; [Setup](#pocket-setup) &nbsp; [Playing tips](#play-tips) &nbsp; [Hardware](#arcade-board)

</div>

---

## Welcome

Raiden Fighters, Raiden Fighters 2, Raiden Fighters Jet, Viper Phase 1 and Senkyu in one Arcade Multi core. Owner-tested on Analogue Pocket.

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rdft"><img src="../docs/assets/references/seibuspi/mame/rdft.png" alt="Raiden Fighters (Germany) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden Fighters (Germany)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rdft">MAME set: rdft</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rdft2"><img src="../docs/assets/references/seibuspi/mame/rdft2.png" alt="Raiden Fighters 2 - Operation Hell Dive (Germany) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden Fighters 2 - Operation Hell Dive (Germany)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rdft2">MAME set: rdft2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rfjet"><img src="../docs/assets/references/seibuspi/mame/rfjet.png" alt="Raiden Fighters Jet (Germany) — original arcade gameplay screenshot" width="220"></a><br><b>Raiden Fighters Jet (Germany)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rfjet">MAME set: rfjet</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/senkyu"><img src="../docs/assets/references/seibuspi/mame/senkyu.png" alt="Senkyu (Japan, newer) — original arcade gameplay screenshot" width="220"></a><br><b>Senkyu (Japan, newer)</b><br><a href="https://data.spludlow.co.uk/mame/machine/senkyu">MAME set: senkyu</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/viprp1"><img src="../docs/assets/references/seibuspi/mame/viprp1.png" alt="Viper Phase 1 (New Version, World) — original arcade gameplay screenshot" width="220"></a><br><b>Viper Phase 1 (New Version, World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/viprp1">MAME set: viprp1</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Raiden Fighters is a spin-off of Seibu Kaihatsu's Raiden shooters.
- Senkyu was also released as Battle Balls.
- The Seibu SPI board took its games on swappable cartridges.

<a name="play-tips"></a>

## Playing tips

- In the shooters, learn where each wave enters and be there first.
- A bomb used to survive is worth more than a bomb carried into a lost life.
- Senkyu is a ball-matching puzzle: check the NEXT window and keep your stack low.
- Raiden Fighters 2 and Jet images are large; the ROM Builder can take a few minutes for each game.

<a name="arcade-board"></a>

## The hardware

Intel 386 class main CPU, Z80 sound CPU and Yamaha YMF271 sound. The vertical games are shown rotated at the correct aspect; Senkyu is horizontal.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X | Shot / Bomb / Button 3 |
| Select | Coin |
| Start | Start |

A second controller is player 2 (not verified).

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SeibuSPI/SeibuSPI_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Download the [Windows ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SeibuSPI/BAZSET_SeibuSPI_ROM_Builder.exe), choose a game and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/seibuspi/common/`.
4. Open openFPGA > Arcade Multi > Seibu SPI Multicore and pick a game.

No game ROMs are included.

## Testing and known limits

All five games owner-tested; timing passes (+0.414 ns worst setup slack); settings and high scores are not saved; no pause; Dock and player 2 not verified; E-Jan High School not included (no mahjong input). See the [verification notes](verification/README.md).

## Supported games and ROMs

| Game | MAME archive | Pocket output |
|---|---|---|
| Raiden Fighters (Germany) | rdft.zip | rdft.rom |
| Raiden Fighters 2 - Operation Hell Dive (Germany) | rdft2.zip | rdft2.rom |
| Raiden Fighters Jet (Germany) | rfjet.zip | rfjet.rom |
| Viper Phase 1 (New Version, World) | viprp1.zip | viprp1.rom |
| Senkyu (Japan, newer) | senkyu.zip | senkyu.rom |

## Credits

- Seibu SPI arcade core: **zakk4223** ([Arcade-SeibuSPI_MiSTer](https://github.com/zakk4223/Arcade-SeibuSPI_MiSTer)), GPL v3.
- 386 CPU core: **nand2mario** ([z386](https://github.com/nand2mario/z386)), Apache 2.0. The recovered Intel microcode it uses is not covered by that licence.
- SDRAM controller: Sorgelig. Z80: Guy Hutchison (tv80). Hardware behaviour: the MAME developers.
- Analogue Pocket port and Windows ROM Builder: BAZSET. See [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) &nbsp; [Release receipt](RELEASE_RECEIPT.json) &nbsp; [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
