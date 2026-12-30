<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#kanekopandora"><img src="../docs/assets/arcade/kanekopandora/marquee-color.jpg" alt="Kaneko Pandora Multicore marquee" width="800"></a>

# Kaneko Pandora Multicore

**KANEKO &middot; 1988-1990 &middot; ANALOGUE POCKET &middot; Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge) ![LICENSE](https://img.shields.io/badge/OPEN_SOURCE-GPL_v3-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/KanekoPandora/KanekoPandora_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/KanekoPandora/BAZSET_KanekoPandora_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) &nbsp; [MRA recipes](mra/README.md) &nbsp; [Source](source/) &nbsp; [All BAZSET cores](../)

[Controls](#play-controls) &nbsp; [Setup](#pocket-setup) &nbsp; [Playing tips](#play-tips) &nbsp; [Hardware](#arcade-board)

</div>

---

## Welcome

Three Kaneko arcade games in one Pocket core, 13 selectable sets: a roller-skating brawler and two side-scrolling shooters. The core is open source.

| Game | Year | Sets |
|---|---:|---:|
| Air Buster: Trouble Specialty Raid Unit | 1990 | 3 |
| DJ Boy | 1989 | 5 |
| Heavy Unit | 1988 | 5 |

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 13 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/airbustrb"><img src="../docs/assets/references/kaneko_pandora/mame/airbustrb.png" alt="Air Buster - Trouble Specialty Raid Unit (bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Air Buster - Trouble Specialty Raid Unit (bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/airbustrb">MAME set: airbustrb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/airbustrj"><img src="../docs/assets/references/kaneko_pandora/mame/airbustrj.png" alt="Air Buster - Trouble Specialty Raid Unit (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Air Buster - Trouble Specialty Raid Unit (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/airbustrj">MAME set: airbustrj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/airbustr"><img src="../docs/assets/references/kaneko_pandora/mame/airbustr.png" alt="Air Buster - Trouble Specialty Raid Unit (World) — original arcade gameplay screenshot" width="220"></a><br><b>Air Buster - Trouble Specialty Raid Unit (World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/airbustr">MAME set: airbustr</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/djboyj"><img src="../docs/assets/references/kaneko_pandora/mame/djboyj.png" alt="DJ Boy (Japan, set 1) — original arcade gameplay screenshot" width="220"></a><br><b>DJ Boy (Japan, set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/djboyj">MAME set: djboyj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/djboyja"><img src="../docs/assets/references/kaneko_pandora/mame/djboyja.png" alt="DJ Boy (Japan, set 2) — original arcade gameplay screenshot" width="220"></a><br><b>DJ Boy (Japan, set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/djboyja">MAME set: djboyja</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/djboyu"><img src="../docs/assets/references/kaneko_pandora/mame/djboyu.png" alt="DJ Boy (US, set 1) — original arcade gameplay screenshot" width="220"></a><br><b>DJ Boy (US, set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/djboyu">MAME set: djboyu</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/djboyua"><img src="../docs/assets/references/kaneko_pandora/mame/djboyua.png" alt="DJ Boy (US, set 2) — original arcade gameplay screenshot" width="220"></a><br><b>DJ Boy (US, set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/djboyua">MAME set: djboyua</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/djboy"><img src="../docs/assets/references/kaneko_pandora/mame/djboy.png" alt="DJ Boy (World) — original arcade gameplay screenshot" width="220"></a><br><b>DJ Boy (World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/djboy">MAME set: djboy</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hvyunitja"><img src="../docs/assets/references/kaneko_pandora/mame/hvyunitja.png" alt="Heavy Unit (Japan, alternate ROM format) — original arcade gameplay screenshot" width="220"></a><br><b>Heavy Unit (Japan, alternate ROM format)</b><br><a href="https://data.spludlow.co.uk/mame/machine/hvyunitja">MAME set: hvyunitja</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hvyunitj"><img src="../docs/assets/references/kaneko_pandora/mame/hvyunitj.png" alt="Heavy Unit (Japan, newer) — original arcade gameplay screenshot" width="220"></a><br><b>Heavy Unit (Japan, newer)</b><br><a href="https://data.spludlow.co.uk/mame/machine/hvyunitj">MAME set: hvyunitj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hvyunitjo"><img src="../docs/assets/references/kaneko_pandora/mame/hvyunitjo.png" alt="Heavy Unit (Japan, older) — original arcade gameplay screenshot" width="220"></a><br><b>Heavy Unit (Japan, older)</b><br><a href="https://data.spludlow.co.uk/mame/machine/hvyunitjo">MAME set: hvyunitjo</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hvyunit"><img src="../docs/assets/references/kaneko_pandora/mame/hvyunit.png" alt="Heavy Unit (World) — original arcade gameplay screenshot" width="220"></a><br><b>Heavy Unit (World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/hvyunit">MAME set: hvyunit</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hvyunitu"><img src="../docs/assets/references/kaneko_pandora/mame/hvyunitu.png" alt="Heavy Unit -U.S.A. Version- (US) — original arcade gameplay screenshot" width="220"></a><br><b>Heavy Unit -U.S.A. Version- (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/hvyunitu">MAME set: hvyunitu</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- DJ Boy was published by Kaneko in Japan and by Sammy in North America. ([source](https://en.wikipedia.org/wiki/DJ_Boy))
- The overseas version of DJ Boy features the radio DJ Wolfman Jack as its announcer. ([source](https://www.arcade-museum.com/Videogame/dj-boy))
- Heavy Unit was published by Taito, and its ship can turn into a robot. ([source](https://en.wikipedia.org/wiki/Heavy_Unit))
- Air Buster reached the PC Engine as Aero Blasters, published by Hudson Soft. ([source](https://en.wikipedia.org/wiki/Kaneko))

<a name="play-tips"></a>

## Playing tips

- DJ Boy: line up with an enemy before you attack, and use the jump to get out of a crowd.
- Heavy Unit: try both forms. They do not move or shoot the same way.
- Air Buster: keep moving and leave yourself room at the edges of the screen.

<a name="arcade-board"></a>

## The hardware

Three Z80 CPUs, Kaneko's PANDORA sprite chip, Yamaha YM2203 and OKI MSM6295 sound. DJ Boy and Air Buster also use an 8751-family microcontroller.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A | Shot / Punch |
| B | Missile / Kick |
| X | Jump (DJ Boy) |
| Select | Coin |
| Start | Start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/KanekoPandora/KanekoPandora_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Download the [Windows ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/KanekoPandora/BAZSET_KanekoPandora_ROM_Builder.exe), choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/kpandora/common/`.
4. Open openFPGA > Arcade Multi > Kaneko Pandora Multicore and pick a game.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+1.967 ns worst setup slack); not every set individually verified; Dock and two players not verified; the Air Buster bootleg image differs from the upstream MRA checksum (all chips match by CRC); high scores are not saved; no DIP switch menu. See the [verification notes](verification/README.md).

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Air Buster - Trouble Specialty Raid Unit (Japan) | airbustrj.zip, airbustr.zip | airbustrj.rom |
| Air Buster - Trouble Specialty Raid Unit (World) | airbustr.zip | airbustr.rom |
| Air Buster - Trouble Specialty Raid Unit (bootleg) | airbustrb.zip, airbustr.zip | airbustrb.rom |
| DJ Boy (Japan, set 1) | djboyj.zip, djboy.zip | djboyj.rom |
| DJ Boy (Japan, set 2) | djboyja.zip, djboy.zip | djboyja.rom |
| DJ Boy (US, set 1) | djboyu.zip, djboy.zip | djboyu.rom |
| DJ Boy (US, set 2) | djboyua.zip, djboy.zip | djboyua.rom |
| DJ Boy (World) | djboy.zip | djboy.rom |
| Heavy Unit (Japan, alternate ROM format) | hvyunitja.zip, hvyunit.zip | hvyunitja.rom |
| Heavy Unit (Japan, newer) | hvyunitj.zip, hvyunit.zip | hvyunitj.rom |
| Heavy Unit (Japan, older) | hvyunitjo.zip, hvyunit.zip | hvyunitjo.rom |
| Heavy Unit (World) | hvyunit.zip | hvyunit.rom |
| Heavy Unit -U.S.A. Version- (US) | hvyunitu.zip, hvyunit.zip | hvyunitu.rom |

## Credits and licence

- Kaneko Pandora arcade core: **Umberto Parisi (rmonic79)**, [rm-KanekoPandora_MiSTer](https://github.com/rmonic79/rm-KanekoPandora_MiSTer).
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Open source under the GNU GPL v3 or later. See [NOTICE](NOTICE.txt); component notices are in the [source](source/).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) &nbsp; [Release receipt](RELEASE_RECEIPT.json) &nbsp; [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
