<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#nichibutsuarmedf"><img src="../docs/assets/arcade/nichibutsuarmedf/marquee-color.jpg" alt="Nichibutsu Armed F marquee" width="800"></a>

# Nichibutsu Armed F

**Nichibutsu Armed F hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuArmedF/NichibutsuArmedF_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuArmedF/BAZSET_NichibutsuArmedF_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Armed F, Terra Force, Legion, Kozure Ookami, Crazy Climber 2 and Big Fighter on Nichibutsu's Armed F hardware in one Arcade Multi core. Owner-tested on Analogue Pocket. 12 selectable sets. Armed F and Legion are shown vertically; the others are horizontal.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/armedff"><img src="../docs/assets/references/nichibutsu_armed_f/mame/armedff.png" alt="Armed F (Fillmore license) — original arcade gameplay screenshot" width="220"></a><br><b>Armed F (Fillmore license)</b><br><a href="https://data.spludlow.co.uk/mame/machine/armedff">MAME set: armedff</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/armedf"><img src="../docs/assets/references/nichibutsu_armed_f/mame/armedf.png" alt="Armed F (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Armed F (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/armedf">MAME set: armedf</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/legionj2"><img src="../docs/assets/references/nichibutsu_armed_f/mame/legionj2.png" alt="Chouji Meikyuu Legion (Japan ver 1.05, set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Chouji Meikyuu Legion (Japan ver 1.05, set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/legionj2">MAME set: legionj2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/cclimbr2"><img src="../docs/assets/references/nichibutsu_armed_f/mame/cclimbr2.png" alt="Crazy Climber 2 (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Crazy Climber 2 (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/cclimbr2">MAME set: cclimbr2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/cclimbr2a"><img src="../docs/assets/references/nichibutsu_armed_f/mame/cclimbr2a.png" alt="Crazy Climber 2 (Japan, Harder) — original arcade gameplay screenshot" width="220"></a><br><b>Crazy Climber 2 (Japan, Harder)</b><br><a href="https://data.spludlow.co.uk/mame/machine/cclimbr2a">MAME set: cclimbr2a</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/kozure"><img src="../docs/assets/references/nichibutsu_armed_f/mame/kozure.png" alt="Kozure Ookami (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Kozure Ookami (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/kozure">MAME set: kozure</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/legion"><img src="../docs/assets/references/nichibutsu_armed_f/mame/legion.png" alt="Legion - Spinner-87 (World ver 2.03) — original arcade gameplay screenshot" width="220"></a><br><b>Legion - Spinner-87 (World ver 2.03)</b><br><a href="https://data.spludlow.co.uk/mame/machine/legion">MAME set: legion</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/skyrobo"><img src="../docs/assets/references/nichibutsu_armed_f/mame/skyrobo.png" alt="Sky Robo — original arcade gameplay screenshot" width="220"></a><br><b>Sky Robo</b><br><a href="https://data.spludlow.co.uk/mame/machine/skyrobo">MAME set: skyrobo</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bigfghtr"><img src="../docs/assets/references/nichibutsu_armed_f/mame/bigfghtr.png" alt="Tatakae! Big Fighter (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Tatakae! Big Fighter (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/bigfghtr">MAME set: bigfghtr</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/terraf"><img src="../docs/assets/references/nichibutsu_armed_f/mame/terraf.png" alt="Terra Force — original arcade gameplay screenshot" width="220"></a><br><b>Terra Force</b><br><a href="https://data.spludlow.co.uk/mame/machine/terraf">MAME set: terraf</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/terrafj"><img src="../docs/assets/references/nichibutsu_armed_f/mame/terrafj.png" alt="Terra Force (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Terra Force (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/terrafj">MAME set: terrafj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/terrafu"><img src="../docs/assets/references/nichibutsu_armed_f/mame/terrafu.png" alt="Terra Force (US) — original arcade gameplay screenshot" width="220"></a><br><b>Terra Force (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/terrafu">MAME set: terrafu</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A | Beam / Cannon Beam / Attack / Weapon |
| B | Formation / Hyper Missile / Time Bomb / Block / Transform |
| X, B, Y, A (Crazy Climber 2) | Right stick: up, down, left, right |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |
| L | Pause |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuArmedF/NichibutsuArmedF_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_NichibutsuArmedF_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/armedf/common/`.
4. Open openFPGA > Arcade Multi > Nichibutsu Armed F.

No game ROMs are included.

## Testing and known limits

Owner-tested on Analogue Pocket; timing passes; no save file, so high scores are not kept; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Use MAME 0.288 archives; split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Armed F (Japan) | armedf.zip | armedf.rom |
| Armed F (Fillmore license) | armedff.zip, armedf.zip | armedff.rom |
| Terra Force | terraf.zip | terraf.rom |
| Terra Force (US) | terrafu.zip, terraf.zip | terrafu.rom |
| Terra Force (Japan) | terrafj.zip, terraf.zip | terrafj.rom |
| Legion - Spinner-87 (World ver 2.03) | legion.zip | legion.rom |
| Chouji Meikyuu Legion (Japan ver 1.05, set 2) | legionj2.zip, legion.zip | legionj2.rom |
| Kozure Ookami (Japan) | kozure.zip | kozure.rom |
| Crazy Climber 2 (Japan) | cclimbr2.zip | cclimbr2.rom |
| Crazy Climber 2 (Japan, Harder) | cclimbr2a.zip, cclimbr2.zip | cclimbr2a.rom |
| Tatakae! Big Fighter (Japan) | bigfghtr.zip, skyrobo.zip | bigfghtr.rom |
| Sky Robo | skyrobo.zip | skyrobo.rom |

## Did you know?

- Kozure Ookami is based on the manga [Lone Wolf and Cub](https://en.wikipedia.org/wiki/Lone_Wolf_and_Cub).

## Playing tips

- Crazy Climber 2 is a two-stick game: move one hand with the D-pad and the other with the face buttons, and alternate them to climb.

## Hardware notes

- 68000 main CPU, Z80 sound CPU with a Yamaha YM3812, and the Nichibutsu NB1414M4 text chip on the boards that use it.

## Credits

- ArmedF core: **Darren Olafson (va7deo)** and **atrac17** ([va7deo/ArmedF](https://github.com/va7deo/ArmedF)), GPL-2.0.
- fx68k by Jorge Cwik, jtopl and jtframe by Jose Tejada, T80 by Daniel Wallner, mc8051 by Oregano Systems.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
