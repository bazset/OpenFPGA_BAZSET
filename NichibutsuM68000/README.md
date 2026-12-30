<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#nichibutsum68000"><img src="../docs/assets/arcade/nichibutsum68000/marquee-color.jpg" alt="Nichibutsu M68000 Multicore marquee" width="800"></a>

# Nichibutsu M68000 Multicore

**Nichibutsu 68000 hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuM68000/NichibutsuM68000_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuM68000/BAZSET_NichibutsuM68000_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Terra Cresta, Soldier Girl Amazon and Kid no Hore Hore Daisakusen on Nichibutsu's 68000 hardware in one Arcade Multi core. Owner-tested on Analogue Pocket. 10 selectable sets, shown in their original vertical orientation.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/boobhack"><img src="../docs/assets/references/nichibutsu_m68000/mame/boobhack.png" alt="Booby Kids (Italian manufactured graphic hack - bootleg of Kid no Hore Hore Daisakusen (bootleg)) [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Booby Kids (Italian manufactured graphic hack - bootleg of Kid no Hore Hore Daisakusen (bootleg)) [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/boobhack">MAME set: boobhack</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/horekidb"><img src="../docs/assets/references/nichibutsu_m68000/mame/horekidb.png" alt="Kid no Hore Hore Daisakusen (bootleg set 1) [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Kid no Hore Hore Daisakusen (bootleg set 1) [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/horekidb">MAME set: horekidb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/horekidb2"><img src="../docs/assets/references/nichibutsu_m68000/mame/horekidb2.png" alt="Kid no Hore Hore Daisakusen (bootleg set 2) [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Kid no Hore Hore Daisakusen (bootleg set 2) [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/horekidb2">MAME set: horekidb2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/horekid"><img src="../docs/assets/references/nichibutsu_m68000/mame/horekid.png" alt="Kid no Hore Hore Daisakusen [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Kid no Hore Hore Daisakusen [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/horekid">MAME set: horekid</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/amatelas"><img src="../docs/assets/references/nichibutsu_m68000/mame/amatelas.png" alt="Sei Senshi Amatelass [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Sei Senshi Amatelass [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/amatelas">MAME set: amatelas</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/amazont"><img src="../docs/assets/references/nichibutsu_m68000/mame/amazont.png" alt="Soldier Girl Amazon (Tecfri license) [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Soldier Girl Amazon (Tecfri license) [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/amazont">MAME set: amazont</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/amazon"><img src="../docs/assets/references/nichibutsu_m68000/mame/amazon.png" alt="Soldier Girl Amazon [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Soldier Girl Amazon [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/amazon">MAME set: amazon</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/terracre"><img src="../docs/assets/references/nichibutsu_m68000/mame/terracre.png" alt="Terra Cresta (YM3526 set 1) [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Terra Cresta (YM3526 set 1) [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/terracre">MAME set: terracre</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/terracreo"><img src="../docs/assets/references/nichibutsu_m68000/mame/terracreo.png" alt="Terra Cresta (YM3526 set 2) [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Terra Cresta (YM3526 set 2) [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/terracreo">MAME set: terracreo</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/terracrea"><img src="../docs/assets/references/nichibutsu_m68000/mame/terracrea.png" alt="Terra Cresta (YM3526 set 3) [MD] — original arcade gameplay screenshot" width="220"></a><br><b>Terra Cresta (YM3526 set 3) [MD]</b><br><a href="https://data.spludlow.co.uk/mame/machine/terracrea">MAME set: terracrea</a></td></tr>
</table>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Terra Cresta (1985) is the sequel to Nichibutsu's 1980 shooter Moon Cresta. ([source](https://en.wikipedia.org/wiki/Terra_Cresta))
- Its signature idea is docking: collect ship sections to combine them and add firepower. ([source](https://www.hardcoregaming101.net/terra-cresta/))
- The Cresta series continued as late as 2022, with PlatinumGames' Sol Cresta. ([source](https://en.wikipedia.org/wiki/Moon_Cresta))

<a name="play-tips"></a>

## Playing tips

- In Terra Cresta, go after the hangar domes so you can dock early.
- In Amazon, watch the ground as well as the sky.
- In Horekid, plan your route before an enemy corners you.

## The hardware

Nichibutsu's mid-1980s Motorola 68000 arcade hardware.

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A | Cannon Beam / Sword Beam / Dig or Bury |
| B | Formation / Stop Bullet / Open or Close Door |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |
| L | Pause |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuM68000/NichibutsuM68000_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_NichibutsuM68000_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/nichibutsu68k/common/`.
4. Open openFPGA > Arcade Multi > Nichibutsu M68000 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested on Analogue Pocket; timing passes; no save file, so high scores are not kept; Terra Cresta YM2203 (terracren) is not supported; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Use MAME 0.288 archives; split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Terra Cresta (YM3526 set 1) | terracre.zip | terracre.rom |
| Terra Cresta (YM3526 set 2) | terracreo.zip, terracre.zip | terracreo.rom |
| Terra Cresta (YM3526 set 3) | terracrea.zip, terracre.zip | terracrea.rom |
| Soldier Girl Amazon | amazon.zip | amazon.rom |
| Soldier Girl Amazon (Tecfri license) | amazont.zip, amazon.zip | amazont.rom |
| Sei Senshi Amatelass | amatelas.zip, amazon.zip | amatelas.rom |
| Kid no Hore Hore Daisakusen | horekid.zip | horekid.rom |
| Kid no Hore Hore Daisakusen (bootleg set 1) | horekidb.zip, horekid.zip | horekidb.rom |
| Kid no Hore Hore Daisakusen (bootleg set 2) | horekidb2.zip, horekid.zip | horekidb2.rom |
| Booby Kids (Italian manufactured graphic hack - bootleg of Kid no Hore Hore Daisakusen (bootleg)) | boobhack.zip, horekid.zip | boobhack.rom |

## Credits

- Arcade-TerraCresta core: **Erin / Darren Olafson (va7deo)** with **atrac17**, maintained by **TheJesusfish** ([MiSTer-devel/Arcade-TerraCresta_MiSTer](https://github.com/MiSTer-devel/Arcade-TerraCresta_MiSTer)), GPL-2.0.
- fx68k by Jorge Cwik, jtopl by Jose Tejada, T80 by Daniel Wallner.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
