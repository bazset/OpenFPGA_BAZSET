<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#midwaymcr"><img src="../docs/assets/arcade/midwaymcr/marquee-color.jpg" alt="Bally Midway MCR marquee" width="800"></a>

# Bally Midway MCR

**Bally Midway MCR I, II and III arcade boards - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-233336?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/MidwayMCR/MidwayMCR_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-233336?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/MidwayMCR/BAZSET_MidwayMCR_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Tapper, Tron, Discs of Tron, Satan's Hollow, Journey, Timber and more Bally Midway MCR I, II and III games in one Arcade Multi core. Owner-tested on Analogue Pocket. 33 selectable sets. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 33 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/demoderb"><img src="../docs/assets/references/midway_mcr/mame/demoderb.png" alt="Demolition Derby — original arcade gameplay screenshot" width="220"></a><br><b>Demolition Derby</b><br><a href="https://data.spludlow.co.uk/mame/machine/demoderb">MAME set: demoderb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/demoderbc"><img src="../docs/assets/references/midway_mcr/mame/demoderbc.png" alt="Demolition Derby (Cocktail) — original arcade gameplay screenshot" width="220"></a><br><b>Demolition Derby (Cocktail)</b><br><a href="https://data.spludlow.co.uk/mame/machine/demoderbc">MAME set: demoderbc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dotrone"><img src="../docs/assets/references/midway_mcr/mame/dotrone.png" alt="Discs Of Tron — original arcade gameplay screenshot" width="220"></a><br><b>Discs Of Tron</b><br><a href="https://data.spludlow.co.uk/mame/machine/dotrone">MAME set: dotrone</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dotronep"><img src="../docs/assets/references/midway_mcr/mame/dotronep.png" alt="Discs Of Tron (Environmental, Prototype, 8-9-83) — original arcade gameplay screenshot" width="220"></a><br><b>Discs Of Tron (Environmental, Prototype, 8-9-83)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dotronep">MAME set: dotronep</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dotron"><img src="../docs/assets/references/midway_mcr/mame/dotron.png" alt="Discs Of Tron (Upright) — original arcade gameplay screenshot" width="220"></a><br><b>Discs Of Tron (Upright)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dotron">MAME set: dotron</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dotrona"><img src="../docs/assets/references/midway_mcr/mame/dotrona.png" alt="Discs Of Tron (Upright, 9-22-83) — original arcade gameplay screenshot" width="220"></a><br><b>Discs Of Tron (Upright, 9-22-83)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dotrona">MAME set: dotrona</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/domino"><img src="../docs/assets/references/midway_mcr/mame/domino.png" alt="Domino Man — original arcade gameplay screenshot" width="220"></a><br><b>Domino Man</b><br><a href="https://data.spludlow.co.uk/mame/machine/domino">MAME set: domino</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dominoa"><img src="../docs/assets/references/midway_mcr/mame/dominoa.png" alt="Domino Man (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Domino Man (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dominoa">MAME set: dominoa</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dpoker"><img src="../docs/assets/references/midway_mcr/mame/dpoker.png" alt="Draw Poker — original arcade gameplay screenshot" width="220"></a><br><b>Draw Poker</b><br><a href="https://data.spludlow.co.uk/mame/machine/dpoker">MAME set: dpoker</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/journey"><img src="../docs/assets/references/midway_mcr/mame/journey.png" alt="Journey — original arcade gameplay screenshot" width="220"></a><br><b>Journey</b><br><a href="https://data.spludlow.co.uk/mame/machine/journey">MAME set: journey</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/kick"><img src="../docs/assets/references/midway_mcr/mame/kick.png" alt="Kick — original arcade gameplay screenshot" width="220"></a><br><b>Kick</b><br><a href="https://data.spludlow.co.uk/mame/machine/kick">MAME set: kick</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/kickc"><img src="../docs/assets/references/midway_mcr/mame/kickc.png" alt="Kick (Cocktail) — original arcade gameplay screenshot" width="220"></a><br><b>Kick (Cocktail)</b><br><a href="https://data.spludlow.co.uk/mame/machine/kickc">MAME set: kickc</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/kickman"><img src="../docs/assets/references/midway_mcr/mame/kickman.png" alt="Kickman (Upright) — original arcade gameplay screenshot" width="220"></a><br><b>Kickman (Upright)</b><br><a href="https://data.spludlow.co.uk/mame/machine/kickman">MAME set: kickman</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/kroozr"><img src="../docs/assets/references/midway_mcr/mame/kroozr.png" alt="Kozmik Kroozr — original arcade gameplay screenshot" width="220"></a><br><b>Kozmik Kroozr</b><br><a href="https://data.spludlow.co.uk/mame/machine/kroozr">MAME set: kroozr</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/shollow"><img src="../docs/assets/references/midway_mcr/mame/shollow.png" alt="Satan&#x27;s Hollow — original arcade gameplay screenshot" width="220"></a><br><b>Satan&#x27;s Hollow</b><br><a href="https://data.spludlow.co.uk/mame/machine/shollow">MAME set: shollow</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/shollow2"><img src="../docs/assets/references/midway_mcr/mame/shollow2.png" alt="Satan&#x27;s Hollow (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Satan&#x27;s Hollow (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/shollow2">MAME set: shollow2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/solarfox"><img src="../docs/assets/references/midway_mcr/mame/solarfox.png" alt="Solar Fox — original arcade gameplay screenshot" width="220"></a><br><b>Solar Fox</b><br><a href="https://data.spludlow.co.uk/mame/machine/solarfox">MAME set: solarfox</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tapper"><img src="../docs/assets/references/midway_mcr/mame/tapper.png" alt="Tapper — original arcade gameplay screenshot" width="220"></a><br><b>Tapper</b><br><a href="https://data.spludlow.co.uk/mame/machine/tapper">MAME set: tapper</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tappera"><img src="../docs/assets/references/midway_mcr/mame/tappera.png" alt="Tapper (Budweiser, 1-12-84) — original arcade gameplay screenshot" width="220"></a><br><b>Tapper (Budweiser, 1-12-84)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tappera">MAME set: tappera</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tapperg"><img src="../docs/assets/references/midway_mcr/mame/tapperg.png" alt="Tapper (Budweiser, 1-27-84 - Alternate Graphics) — original arcade gameplay screenshot" width="220"></a><br><b>Tapper (Budweiser, 1-27-84 - Alternate Graphics)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tapperg">MAME set: tapperg</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tapperb"><img src="../docs/assets/references/midway_mcr/mame/tapperb.png" alt="Tapper (Budweiser, 12-9-83) — original arcade gameplay screenshot" width="220"></a><br><b>Tapper (Budweiser, 12-9-83)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tapperb">MAME set: tapperb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rbtapper"><img src="../docs/assets/references/midway_mcr/mame/rbtapper.png" alt="Tapper (Root Beer) — original arcade gameplay screenshot" width="220"></a><br><b>Tapper (Root Beer)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rbtapper">MAME set: rbtapper</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sutapper"><img src="../docs/assets/references/midway_mcr/mame/sutapper.png" alt="Tapper (Suntory) — original arcade gameplay screenshot" width="220"></a><br><b>Tapper (Suntory)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sutapper">MAME set: sutapper</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/timber"><img src="../docs/assets/references/midway_mcr/mame/timber.png" alt="Timber — original arcade gameplay screenshot" width="220"></a><br><b>Timber</b><br><a href="https://data.spludlow.co.uk/mame/machine/timber">MAME set: timber</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tron"><img src="../docs/assets/references/midway_mcr/mame/tron.png" alt="Tron — original arcade gameplay screenshot" width="220"></a><br><b>Tron</b><br><a href="https://data.spludlow.co.uk/mame/machine/tron">MAME set: tron</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tron5"><img src="../docs/assets/references/midway_mcr/mame/tron5.png" alt="Tron (5-12) — original arcade gameplay screenshot" width="220"></a><br><b>Tron (5-12)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tron5">MAME set: tron5</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tron4"><img src="../docs/assets/references/midway_mcr/mame/tron4.png" alt="Tron (6-15) — original arcade gameplay screenshot" width="220"></a><br><b>Tron (6-15)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tron4">MAME set: tron4</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tron3"><img src="../docs/assets/references/midway_mcr/mame/tron3.png" alt="Tron (6-17) — original arcade gameplay screenshot" width="220"></a><br><b>Tron (6-17)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tron3">MAME set: tron3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tron2"><img src="../docs/assets/references/midway_mcr/mame/tron2.png" alt="Tron (6-25) — original arcade gameplay screenshot" width="220"></a><br><b>Tron (6-25)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tron2">MAME set: tron2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tronger"><img src="../docs/assets/references/midway_mcr/mame/tronger.png" alt="Tron (Germany) — original arcade gameplay screenshot" width="220"></a><br><b>Tron (Germany)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tronger">MAME set: tronger</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twotiger"><img src="../docs/assets/references/midway_mcr/mame/twotiger.png" alt="Two Tigers — original arcade gameplay screenshot" width="220"></a><br><b>Two Tigers</b><br><a href="https://data.spludlow.co.uk/mame/machine/twotiger">MAME set: twotiger</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twotigerc"><img src="../docs/assets/references/midway_mcr/mame/twotigerc.png" alt="Two Tigers (Tron Conversion) — original arcade gameplay screenshot" width="220"></a><br><b>Two Tigers (Tron Conversion)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twotigerc">MAME set: twotigerc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/wacko"><img src="../docs/assets/references/midway_mcr/mame/wacko.png" alt="Wacko — original arcade gameplay screenshot" width="220"></a><br><b>Wacko</b><br><a href="https://data.spludlow.co.uk/mame/machine/wacko">MAME set: wacko</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Tron (1982) is built from four smaller games based on the Disney film. ([source](https://en.wikipedia.org/wiki/Tron_(video_game)))
- Early Tapper cabinets used real Budweiser tap handles. Root Beer Tapper later swapped the beer for root beer. ([source](https://en.wikipedia.org/wiki/Tapper_(video_game)))
- The Journey arcade game plays a cassette loop of "Separate Ways" during its concert scene. ([source](https://arcade-museum.com/Videogame/journey))

<a name="play-tips"></a>

## Playing tips

- In Tapper, watch for empty mugs coming back as well as customers coming forward.
- In Tron, learn one of the four games at a time.
- In Satan's Hollow, build the bridge as soon as you safely can.

## The hardware

Bally Midway's MCR arcade board family, built around the Z80.

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move; turns the dial or wheel in Kick and Demolition Derby and rolls the Wacko trackball |
| A / B / X / Y | Buttons 1 to 4, as each game uses them |
| Y / X | Turn the aiming spinner in Tron and Kozmik Kroozr |
| L / R | Turn the aiming spinner in Discs of Tron |
| A / B / X / Y | Wacko: fire right / down / up / left |
| L | Button 5 (Draw Poker Hold 5, Two Tigers Dogfight Start) |
| Select | Coin |
| Start | Player 1 start (Draw Poker: Deal) |
| R | Player 2 start (Discs of Tron: R + Start) |

Service, test, tilt and Draw Poker's Stand, Cancel and operator keys are not mapped.

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/MidwayMCR/MidwayMCR_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_MidwayMCR_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/midwaymcr/common/`.
4. Open openFPGA > Arcade Multi > Bally Midway MCR Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.117 ns worst slack); not every set individually verified; Solar Fox (Cabaret) is not included; 480-line interlaced picture modes show half the vertical detail; no Journey or Two Tigers tape music; high scores and game settings are not saved; no DIP switch menu; Dock and players 2 to 4 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Demolition Derby (Cocktail) | demoderbc.zip, demoderb.zip, midssio.zip | demoderbc.rom |
| Demolition Derby | demoderb.zip, midssio.zip | demoderb.rom |
| Discs Of Tron (Environmental, Prototype, 8-9-83) | dotronep.zip, dotron.zip, midssio.zip | dotronep.rom |
| Discs Of Tron (Upright) | dotron.zip, midssio.zip | dotron.rom |
| Discs Of Tron (Upright, 9-22-83) | dotrona.zip, dotron.zip, midssio.zip | dotrona.rom |
| Discs Of Tron | dotrone.zip, dotron.zip, midssio.zip | dotrone.rom |
| Domino Man (Set 2) | dominoa.zip, domino.zip, midssio.zip | dominoa.rom |
| Domino Man | domino.zip, midssio.zip | domino.rom |
| Draw Poker | dpoker.zip, midssio.zip | dpoker.rom |
| Journey | journey.zip, midssio.zip | journey.rom |
| Kick (Cocktail) | kickc.zip, kick.zip, midssio.zip | kickc.rom |
| Kick | kick.zip, midssio.zip | kick.rom |
| Kickman (Upright) | kickman.zip, kick.zip, midssio.zip | kickman.rom |
| Kozmik Kroozr | kroozr.zip, midssio.zip | kroozr.rom |
| Satan's Hollow (Set 2) | shollow2.zip, shollow.zip, midssio.zip | shollow2.rom |
| Satan's Hollow | shollow.zip, midssio.zip | shollow.rom |
| Solar Fox | solarfox.zip, midssio.zip | solarfox.rom |
| Tapper (Budweiser, 1-12-84) | tappera.zip, tapper.zip, midssio.zip | tappera.rom |
| Tapper (Budweiser, 1-27-84 - Alternate Graphics) | tapperg.zip, tapper.zip, midssio.zip | tapperg.rom |
| Tapper (Budweiser, 12-9-83) | tapperb.zip, tapper.zip, midssio.zip | tapperb.rom |
| Tapper (Root Beer) | rbtapper.zip, tapper.zip, midssio.zip | rbtapper.rom |
| Tapper (Suntory) | sutapper.zip, tapper.zip, midssio.zip | sutapper.rom |
| Tapper | tapper.zip, midssio.zip | tapper.rom |
| Timber | timber.zip, midssio.zip | timber.rom |
| Tron (5-12) | tron5.zip, tron.zip, midssio.zip | tron5.rom |
| Tron (6-15) | tron4.zip, tron.zip, midssio.zip | tron4.rom |
| Tron (6-17) | tron3.zip, tron.zip, midssio.zip | tron3.rom |
| Tron (6-25) | tron2.zip, tron.zip, midssio.zip | tron2.rom |
| Tron (Germany) | tronger.zip, tron.zip, midssio.zip | tronger.rom |
| Tron | tron.zip, midssio.zip | tron.rom |
| Two Tigers (Tron Conversion) | twotigerc.zip, twotiger.zip, midssio.zip | twotigerc.rom |
| Two Tigers | twotiger.zip, midssio.zip | twotiger.rom |
| Wacko | wacko.zip, midssio.zip | wacko.rom |

## Credits

- Bally Midway MCR arcade core and chip cores: **RodimusFVC** ([Arcade-BallyMidwayMCR_MiSTer](https://github.com/RodimusFVC/Arcade-BallyMidwayMCR_MiSTer)). Released on Pocket with permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

**Support RodimusFVC:** this core uses his work. If you enjoy it, you can [tip him on Ko-fi](https://ko-fi.com/rodimusfvc).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
