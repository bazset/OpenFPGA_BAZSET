<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#capcom6809"><img src="../docs/assets/arcade/capcom6809/marquee-color.jpg" alt="Capcom 6809 Multicore marquee" width="800"></a>

# Capcom 6809 Multicore

**Capcom 6809 arcade boards · 1984-1989 · ANALOGUE POCKET · Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Capcom6809/Capcom6809_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Capcom6809/BAZSET_Capcom6809_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) · [MRA recipes](mra/README.md) · [Source](source/) · [All BAZSET cores](../)

[Controls](#play-controls) &nbsp; · &nbsp; [Setup](#pocket-setup) &nbsp; · &nbsp; [Games](#arcade-board)

</div>

---

## Welcome

Ghosts'n Goblins, Son Son, The Speed Rumbler and Diamond Run in one Arcade Multi core. Owner-tested on Analogue Pocket. 21 selectable sets. Pick another game from the core settings menu with **Arcade Game**. The Speed Rumbler is shown upright at the correct shape.

<div align="center">

<img src="../docs/assets/references/capcom6809/GhostsNGoblins.png" alt="Ghosts'n Goblins title screen, reference image" width="390">
<img src="../docs/assets/references/capcom6809/SonSon.png" alt="Son Son title screen, reference image" width="390">
<img src="../docs/assets/references/capcom6809/TheSpeedRumbler.png" alt="The Speed Rumbler title screen, reference image" width="200">
<img src="../docs/assets/references/capcom6809/DiamondRun.png" alt="Diamond Run title screen, reference image" width="390">

<sub>Reference images from <a href="https://github.com/RodimusFVC/Arcade-Capcom6809_MiSTer">Rodimus's MiSTer repository</a>. They are not Pocket captures.</sub>

</div>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 21 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/diamrun"><img src="../docs/assets/references/capcom6809/mame/diamrun.png" alt="Diamond Run — original arcade gameplay screenshot" width="220"></a><br><b>Diamond Run</b><br><a href="https://data.spludlow.co.uk/mame/machine/diamrun">MAME set: diamrun</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gng"><img src="../docs/assets/references/capcom6809/mame/gng.png" alt="Ghosts&#x27;n Goblins — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins</b><br><a href="https://data.spludlow.co.uk/mame/machine/gng">MAME set: gng</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gngbl"><img src="../docs/assets/references/capcom6809/mame/gngbl.png" alt="Ghosts&#x27;n Goblins (Bootleg With Cross) — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins (Bootleg With Cross)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gngbl">MAME set: gngbl</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gngbla"><img src="../docs/assets/references/capcom6809/mame/gngbla.png" alt="Ghosts&#x27;n Goblins (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gngbla">MAME set: gngbla</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gngblita"><img src="../docs/assets/references/capcom6809/mame/gngblita.png" alt="Ghosts&#x27;n Goblins (Italian Bootleg, Harder) — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins (Italian Bootleg, Harder)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gngblita">MAME set: gngblita</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gngprot"><img src="../docs/assets/references/capcom6809/mame/gngprot.png" alt="Ghosts&#x27;n Goblins (Prototype) — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins (Prototype)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gngprot">MAME set: gngprot</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gngt"><img src="../docs/assets/references/capcom6809/mame/gngt.png" alt="Ghosts&#x27;n Goblins (US) — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gngt">MAME set: gngt</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gnga"><img src="../docs/assets/references/capcom6809/mame/gnga.png" alt="Ghosts&#x27;n Goblins (World Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins (World Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gnga">MAME set: gnga</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gngb"><img src="../docs/assets/references/capcom6809/mame/gngb.png" alt="Ghosts&#x27;n Goblins (World Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins (World Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gngb">MAME set: gngb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gngc"><img src="../docs/assets/references/capcom6809/mame/gngc.png" alt="Ghosts&#x27;n Goblins (World Set 4) — original arcade gameplay screenshot" width="220"></a><br><b>Ghosts&#x27;n Goblins (World Set 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gngc">MAME set: gngc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/makaimur"><img src="../docs/assets/references/capcom6809/mame/makaimur.png" alt="Makaimura (Japan Revision A) — original arcade gameplay screenshot" width="220"></a><br><b>Makaimura (Japan Revision A)</b><br><a href="https://data.spludlow.co.uk/mame/machine/makaimur">MAME set: makaimur</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/makaimurbbl"><img src="../docs/assets/references/capcom6809/mame/makaimurbbl.png" alt="Makaimura (Japan Revision B Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Makaimura (Japan Revision B Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/makaimurbbl">MAME set: makaimurbbl</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/makaimurb"><img src="../docs/assets/references/capcom6809/mame/makaimurb.png" alt="Makaimura (Japan Revision B) — original arcade gameplay screenshot" width="220"></a><br><b>Makaimura (Japan Revision B)</b><br><a href="https://data.spludlow.co.uk/mame/machine/makaimurb">MAME set: makaimurb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/makaimurc"><img src="../docs/assets/references/capcom6809/mame/makaimurc.png" alt="Makaimura (Japan Revision C) — original arcade gameplay screenshot" width="220"></a><br><b>Makaimura (Japan Revision C)</b><br><a href="https://data.spludlow.co.uk/mame/machine/makaimurc">MAME set: makaimurc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/makaimurg"><img src="../docs/assets/references/capcom6809/mame/makaimurg.png" alt="Makaimura (Japan Revision G) — original arcade gameplay screenshot" width="220"></a><br><b>Makaimura (Japan Revision G)</b><br><a href="https://data.spludlow.co.uk/mame/machine/makaimurg">MAME set: makaimurg</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rushcrsh"><img src="../docs/assets/references/capcom6809/mame/rushcrsh.png" alt="Rush &amp; Crash (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Rush &amp; Crash (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rushcrsh">MAME set: rushcrsh</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sonson"><img src="../docs/assets/references/capcom6809/mame/sonson.png" alt="Son Son — original arcade gameplay screenshot" width="220"></a><br><b>Son Son</b><br><a href="https://data.spludlow.co.uk/mame/machine/sonson">MAME set: sonson</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sonsonj"><img src="../docs/assets/references/capcom6809/mame/sonsonj.png" alt="Son Son (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Son Son (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sonsonj">MAME set: sonsonj</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/srumbler"><img src="../docs/assets/references/capcom6809/mame/srumbler.png" alt="The Speed Rumbler — original arcade gameplay screenshot" width="220"></a><br><b>The Speed Rumbler</b><br><a href="https://data.spludlow.co.uk/mame/machine/srumbler">MAME set: srumbler</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/srumbler2"><img src="../docs/assets/references/capcom6809/mame/srumbler2.png" alt="The Speed Rumbler (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>The Speed Rumbler (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/srumbler2">MAME set: srumbler2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/srumbler3"><img src="../docs/assets/references/capcom6809/mame/srumbler3.png" alt="The Speed Rumbler (Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>The Speed Rumbler (Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/srumbler3">MAME set: srumbler3</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Son Son (1984) is loosely based on the Chinese novel Journey to the West.
- Ghosts'n Goblins (1985), known in Japan as Makaimura, was designed by Tokuro Fujiwara.
- The Speed Rumbler (1986) was called Rush & Crash in Japan.
- Diamond Run (KH Video, 1989) runs on the Ghosts'n Goblins board.

## Playing tips

- Ghosts'n Goblins runs its self-test for about 8 seconds before the title, and Son Son for about 18 seconds.
- R pauses the game. Opening the Pocket menu also pauses it.

## Original hardware

| Board | Games | Processors | Sound |
|---|---|---|---|
| Capcom 85606 | Ghosts'n Goblins, Diamond Run | Motorola 6809 + Z80 | 2 x YM2203 |
| Capcom 84601 | Son Son | 2 x Motorola 6809 | 2 x AY-3-8910 |
| Capcom 86610 | The Speed Rumbler | Motorola 6809 + Z80 | 2 x YM2203 |

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B | Buttons 1 / 2 |
| Select | Coin |
| Start | Player 1 start |
| L | Player 2 start |
| R | Pause on / off |

<a name="pocket-setup"></a>

## Installation

1. Download the [core ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Capcom6809/Capcom6809_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Download [`BAZSET_Capcom6809_ROM_Builder.exe`](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Capcom6809/BAZSET_Capcom6809_ROM_Builder.exe), choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/capcom6809/common/`.
4. Open openFPGA > Arcade Multi > Capcom 6809 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+1.849 ns worst setup slack); not every set individually verified; high scores are not saved; games use their default DIP settings; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Ghosts'n Goblins | gng.zip | gng.rom |
| Diamond Run | diamrun.zip | diamrun.rom |
| Son Son | sonson.zip | sonson.rom |
| The Speed Rumbler | srumbler.zip | srumbler.rom |
| Ghosts'n Goblins (Bootleg With Cross) | gngbl.zip, gng.zip | gngbl.rom |
| Ghosts'n Goblins (Bootleg) | gngbla.zip, gng.zip | gngbla.rom |
| Ghosts'n Goblins (Italian Bootleg, Harder) | gngblita.zip, gng.zip | gngblita.rom |
| Ghosts'n Goblins (Prototype) | gngprot.zip, gng.zip | gngprot.rom |
| Ghosts'n Goblins (US) | gngt.zip, gng.zip | gngt.rom |
| Ghosts'n Goblins (World Set 2) | gnga.zip, gng.zip | gnga.rom |
| Ghosts'n Goblins (World Set 3) | gngb.zip, gng.zip | gngb.rom |
| Ghosts'n Goblins (World Set 4) | gngc.zip, gng.zip | gngc.rom |
| Makaimura (Japan Revision A) | makaimur.zip, gng.zip | makaimur.rom |
| Makaimura (Japan Revision B Bootleg) | makaimurbbl.zip, gng.zip | makaimurbbl.rom |
| Makaimura (Japan Revision B) | makaimurb.zip, gng.zip | makaimurb.rom |
| Makaimura (Japan Revision C) | makaimurc.zip, gng.zip | makaimurc.rom |
| Makaimura (Japan Revision G) | makaimurg.zip, gng.zip | makaimurg.rom |
| Rush & Crash (Japan) | rushcrsh.zip, srumbler.zip | rushcrsh.rom |
| Son Son (Japan) | sonsonj.zip, sonson.zip | sonsonj.rom |
| The Speed Rumbler (Set 2) | srumbler2.zip, srumbler.zip | srumbler2.rom |
| The Speed Rumbler (Set 3) | srumbler3.zip, srumbler.zip | srumbler3.rom |

## Credits

- Capcom 6809 arcade core: **Rodimus** ([Arcade-Capcom6809_MiSTer](https://github.com/RodimusFVC/Arcade-Capcom6809_MiSTer)). Released on Pocket with his permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Chip models include work based on MAME, ymfm and T80; see [NOTICE](NOTICE.txt) and the source headers.

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) · [Release receipt](RELEASE_RECEIPT.json) · [Compatibility](../docs/COMPATIBILITY.md)

**Support RodimusFVC:** this core uses his work. If you enjoy it, you can [tip him on Ko-fi](https://ko-fi.com/rodimusfvc).

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
