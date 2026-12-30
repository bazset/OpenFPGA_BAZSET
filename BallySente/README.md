<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#ballysente"><img src="../docs/assets/arcade/ballysente/marquee-color.jpg" alt="Bally/Sente SAC-1 Multicore marquee" width="800"></a>

# Bally/Sente SAC-1 Multicore

**Bally Sente - 1984-1987 - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/BallySente/BallySente_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/BallySente/BAZSET_BallySente_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Chicken Shift, Snake Pit, Mini Golf, Stocker, Trivial Pursuit, Rescue Raider and more Bally/Sente SAC-1 arcade cartridges in one Arcade Multi core with 40 selectable sets. Pick a set from the list when you open the core. The picture is 4:3.

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 40 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/cshift"><img src="../docs/assets/references/bally_sente/mame/cshift.png" alt="Chicken Shift — original arcade gameplay screenshot" width="220"></a><br><b>Chicken Shift</b><br><a href="https://data.spludlow.co.uk/mame/machine/cshift">MAME set: cshift</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gimeabrk"><img src="../docs/assets/references/bally_sente/mame/gimeabrk.png" alt="Gimme A Break — original arcade gameplay screenshot" width="220"></a><br><b>Gimme A Break</b><br><a href="https://data.spludlow.co.uk/mame/machine/gimeabrk">MAME set: gimeabrk</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gghost"><img src="../docs/assets/references/bally_sente/mame/gghost.png" alt="Goalie Ghost — original arcade gameplay screenshot" width="220"></a><br><b>Goalie Ghost</b><br><a href="https://data.spludlow.co.uk/mame/machine/gghost">MAME set: gghost</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/grudge"><img src="../docs/assets/references/bally_sente/mame/grudge.png" alt="Grudge Match — original arcade gameplay screenshot" width="220"></a><br><b>Grudge Match</b><br><a href="https://data.spludlow.co.uk/mame/machine/grudge">MAME set: grudge</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/grudgep"><img src="../docs/assets/references/bally_sente/mame/grudgep.png" alt="Grudge Match (V00.80, Prototype) — original arcade gameplay screenshot" width="220"></a><br><b>Grudge Match (V00.80, Prototype)</b><br><a href="https://data.spludlow.co.uk/mame/machine/grudgep">MAME set: grudgep</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/grudgei"><img src="../docs/assets/references/bally_sente/mame/grudgei.png" alt="Grudge Match (V00.90, Italy, Location Test) — original arcade gameplay screenshot" width="220"></a><br><b>Grudge Match (V00.90, Italy, Location Test)</b><br><a href="https://data.spludlow.co.uk/mame/machine/grudgei">MAME set: grudgei</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hattrick"><img src="../docs/assets/references/bally_sente/mame/hattrick.png" alt="Hat Trick — original arcade gameplay screenshot" width="220"></a><br><b>Hat Trick</b><br><a href="https://data.spludlow.co.uk/mame/machine/hattrick">MAME set: hattrick</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/minigolf"><img src="../docs/assets/references/bally_sente/mame/minigolf.png" alt="Mini Golf — original arcade gameplay screenshot" width="220"></a><br><b>Mini Golf</b><br><a href="https://data.spludlow.co.uk/mame/machine/minigolf">MAME set: minigolf</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/minigolfb"><img src="../docs/assets/references/bally_sente/mame/minigolfb.png" alt="Mini Golf (10 - 8 - 85) — original arcade gameplay screenshot" width="220"></a><br><b>Mini Golf (10 - 8 - 85)</b><br><a href="https://data.spludlow.co.uk/mame/machine/minigolfb">MAME set: minigolfb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/minigolfa"><img src="../docs/assets/references/bally_sente/mame/minigolfa.png" alt="Mini Golf (11 - 25 - 85) — original arcade gameplay screenshot" width="220"></a><br><b>Mini Golf (11 - 25 - 85)</b><br><a href="https://data.spludlow.co.uk/mame/machine/minigolfa">MAME set: minigolfa</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/minigolfct"><img src="../docs/assets/references/bally_sente/mame/minigolfct.png" alt="Mini Golf (Cocktail, 10 - 18 - 85) — original arcade gameplay screenshot" width="220"></a><br><b>Mini Golf (Cocktail, 10 - 18 - 85)</b><br><a href="https://data.spludlow.co.uk/mame/machine/minigolfct">MAME set: minigolfct</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nametune"><img src="../docs/assets/references/bally_sente/mame/nametune.png" alt="Name That Tune — original arcade gameplay screenshot" width="220"></a><br><b>Name That Tune</b><br><a href="https://data.spludlow.co.uk/mame/machine/nametune">MAME set: nametune</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nametunea"><img src="../docs/assets/references/bally_sente/mame/nametunea.png" alt="Name That Tune (Bally, 3 - 23 - 86) — original arcade gameplay screenshot" width="220"></a><br><b>Name That Tune (Bally, 3 - 23 - 86)</b><br><a href="https://data.spludlow.co.uk/mame/machine/nametunea">MAME set: nametunea</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nstocker"><img src="../docs/assets/references/bally_sente/mame/nstocker.png" alt="Night Stocker — original arcade gameplay screenshot" width="220"></a><br><b>Night Stocker</b><br><a href="https://data.spludlow.co.uk/mame/machine/nstocker">MAME set: nstocker</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nstockera"><img src="../docs/assets/references/bally_sente/mame/nstockera.png" alt="Night Stocker (8 - 27 - 86) — original arcade gameplay screenshot" width="220"></a><br><b>Night Stocker (8 - 27 - 86)</b><br><a href="https://data.spludlow.co.uk/mame/machine/nstockera">MAME set: nstockera</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/otwalls"><img src="../docs/assets/references/bally_sente/mame/otwalls.png" alt="Off The Wall — original arcade gameplay screenshot" width="220"></a><br><b>Off The Wall</b><br><a href="https://data.spludlow.co.uk/mame/machine/otwalls">MAME set: otwalls</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rescraid"><img src="../docs/assets/references/bally_sente/mame/rescraid.png" alt="Rescue Raider — original arcade gameplay screenshot" width="220"></a><br><b>Rescue Raider</b><br><a href="https://data.spludlow.co.uk/mame/machine/rescraid">MAME set: rescraid</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rescraida"><img src="../docs/assets/references/bally_sente/mame/rescraida.png" alt="Rescue Raider (Stand-Alone) — original arcade gameplay screenshot" width="220"></a><br><b>Rescue Raider (Stand-Alone)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rescraida">MAME set: rescraida</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sentetst"><img src="../docs/assets/references/bally_sente/mame/sentetst.png" alt="Sente Diagnostic Cartridge — original arcade gameplay screenshot" width="220"></a><br><b>Sente Diagnostic Cartridge</b><br><a href="https://data.spludlow.co.uk/mame/machine/sentetst">MAME set: sentetst</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/shrike"><img src="../docs/assets/references/bally_sente/mame/shrike.png" alt="Shrike Avenger — original arcade gameplay screenshot" width="220"></a><br><b>Shrike Avenger</b><br><a href="https://data.spludlow.co.uk/mame/machine/shrike">MAME set: shrike</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/snakjack"><img src="../docs/assets/references/bally_sente/mame/snakjack.png" alt="Snacks&#x27;n Jaxson — original arcade gameplay screenshot" width="220"></a><br><b>Snacks&#x27;n Jaxson</b><br><a href="https://data.spludlow.co.uk/mame/machine/snakjack">MAME set: snakjack</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/snakepit"><img src="../docs/assets/references/bally_sente/mame/snakepit.png" alt="Snake Pit — original arcade gameplay screenshot" width="220"></a><br><b>Snake Pit</b><br><a href="https://data.spludlow.co.uk/mame/machine/snakepit">MAME set: snakepit</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/snakepita"><img src="../docs/assets/references/bally_sente/mame/snakepita.png" alt="Snake Pit (9 - 14 - 84) — original arcade gameplay screenshot" width="220"></a><br><b>Snake Pit (9 - 14 - 84)</b><br><a href="https://data.spludlow.co.uk/mame/machine/snakepita">MAME set: snakepita</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spiker"><img src="../docs/assets/references/bally_sente/mame/spiker.png" alt="Spiker — original arcade gameplay screenshot" width="220"></a><br><b>Spiker</b><br><a href="https://data.spludlow.co.uk/mame/machine/spiker">MAME set: spiker</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spikera"><img src="../docs/assets/references/bally_sente/mame/spikera.png" alt="Spiker (5 - 5 - 86) — original arcade gameplay screenshot" width="220"></a><br><b>Spiker (5 - 5 - 86)</b><br><a href="https://data.spludlow.co.uk/mame/machine/spikera">MAME set: spikera</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spikerb"><img src="../docs/assets/references/bally_sente/mame/spikerb.png" alt="Spiker (Earliest) — original arcade gameplay screenshot" width="220"></a><br><b>Spiker (Earliest)</b><br><a href="https://data.spludlow.co.uk/mame/machine/spikerb">MAME set: spikerb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/stocker"><img src="../docs/assets/references/bally_sente/mame/stocker.png" alt="Stocker — original arcade gameplay screenshot" width="220"></a><br><b>Stocker</b><br><a href="https://data.spludlow.co.uk/mame/machine/stocker">MAME set: stocker</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/stompin"><img src="../docs/assets/references/bally_sente/mame/stompin.png" alt="Stompin&#x27; — original arcade gameplay screenshot" width="220"></a><br><b>Stompin&#x27;</b><br><a href="https://data.spludlow.co.uk/mame/machine/stompin">MAME set: stompin</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/stompina"><img src="../docs/assets/references/bally_sente/mame/stompina.png" alt="Stompin&#x27; (Prototype) — original arcade gameplay screenshot" width="220"></a><br><b>Stompin&#x27; (Prototype)</b><br><a href="https://data.spludlow.co.uk/mame/machine/stompina">MAME set: stompina</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sfootbal"><img src="../docs/assets/references/bally_sente/mame/sfootbal.png" alt="Street Football — original arcade gameplay screenshot" width="220"></a><br><b>Street Football</b><br><a href="https://data.spludlow.co.uk/mame/machine/sfootbal">MAME set: sfootbal</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/teamht"><img src="../docs/assets/references/bally_sente/mame/teamht.png" alt="Team Hat Trick — original arcade gameplay screenshot" width="220"></a><br><b>Team Hat Trick</b><br><a href="https://data.spludlow.co.uk/mame/machine/teamht">MAME set: teamht</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/toggle"><img src="../docs/assets/references/bally_sente/mame/toggle.png" alt="Toggle — original arcade gameplay screenshot" width="220"></a><br><b>Toggle</b><br><a href="https://data.spludlow.co.uk/mame/machine/toggle">MAME set: toggle</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/triviasp"><img src="../docs/assets/references/bally_sente/mame/triviasp.png" alt="Trivial Pursuit (All Star Sports Edition) — original arcade gameplay screenshot" width="220"></a><br><b>Trivial Pursuit (All Star Sports Edition)</b><br><a href="https://data.spludlow.co.uk/mame/machine/triviasp">MAME set: triviasp</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/triviabb"><img src="../docs/assets/references/bally_sente/mame/triviabb.png" alt="Trivial Pursuit (Baby Boomer Edition) — original arcade gameplay screenshot" width="220"></a><br><b>Trivial Pursuit (Baby Boomer Edition)</b><br><a href="https://data.spludlow.co.uk/mame/machine/triviabb">MAME set: triviabb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/triviag2"><img src="../docs/assets/references/bally_sente/mame/triviag2.png" alt="Trivial Pursuit (Genus II Edition) — original arcade gameplay screenshot" width="220"></a><br><b>Trivial Pursuit (Genus II Edition)</b><br><a href="https://data.spludlow.co.uk/mame/machine/triviag2">MAME set: triviag2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/triviag1"><img src="../docs/assets/references/bally_sente/mame/triviag1.png" alt="Trivial Pursuit (Think Tank - Genus Edition) — original arcade gameplay screenshot" width="220"></a><br><b>Trivial Pursuit (Think Tank - Genus Edition)</b><br><a href="https://data.spludlow.co.uk/mame/machine/triviag1">MAME set: triviag1</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/triviag1a"><img src="../docs/assets/references/bally_sente/mame/triviag1a.png" alt="Trivial Pursuit (Think Tank - Genus Edition) (12 - 14 - 84) — original arcade gameplay screenshot" width="220"></a><br><b>Trivial Pursuit (Think Tank - Genus Edition) (12 - 14 - 84)</b><br><a href="https://data.spludlow.co.uk/mame/machine/triviag1a">MAME set: triviag1a</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/triviaes2"><img src="../docs/assets/references/bally_sente/mame/triviaes2.png" alt="Trivial Pursuit (Volumen II, Spanish, Maibesa License) — original arcade gameplay screenshot" width="220"></a><br><b>Trivial Pursuit (Volumen II, Spanish, Maibesa License)</b><br><a href="https://data.spludlow.co.uk/mame/machine/triviaes2">MAME set: triviaes2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/triviaes"><img src="../docs/assets/references/bally_sente/mame/triviaes.png" alt="Trivial Pursuit (Volumen III, Spanish, Maibesa License) — original arcade gameplay screenshot" width="220"></a><br><b>Trivial Pursuit (Volumen III, Spanish, Maibesa License)</b><br><a href="https://data.spludlow.co.uk/mame/machine/triviaes">MAME set: triviaes</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/triviayp"><img src="../docs/assets/references/bally_sente/mame/triviayp.png" alt="Trivial Pursuit (Young Players Edition) — original arcade gameplay screenshot" width="220"></a><br><b>Trivial Pursuit (Young Players Edition)</b><br><a href="https://data.spludlow.co.uk/mame/machine/triviayp">MAME set: triviayp</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- **Named after a move in Go:** "sente" means having the initiative, the same source of words that gave Atari its name ([Arcade Blogger](https://arcadeblogger.com/2019/11/10/bally-sente-saviour-of-the-arcades)).
- **Started by ex-Atari people:** the studio began in 1982 as Videa, before Nolan Bushnell bought it ([Wikipedia](https://en.wikipedia.org/wiki/Sente_Technologies)).
- **Built to swap games:** the SAC-1 takes game cartridges, so an arcade could change title cheaply ([Wikipedia](https://en.wikipedia.org/wiki/Sente_Technologies)).

## Playing tips

- **Snake Pit:** you move and whip separately. The face buttons whip in four directions.
- **Rescue Raider:** moving and aiming are separate. Face buttons aim, R1 fires.
- **Stompin':** combine two D-pad directions to stomp the diagonal squares.

## Inside the arcade hardware

A 6809E CPU board with a 4bpp framebuffer and sprites, and the Sente 6VB sound board: a Z80 driving six CEM3394 analog synthesizer voices with a noise source. Shrike Avenger adds a 68000. The core uses two bitstreams and picks the right one for each game. A repeating whoop at power-up is the sound board tuning its voices, as it does in MAME.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Arcade |
|---|---|
| D-pad | Move / trackball / dial / crosshair (a docked left stick also works) |
| A / B / X / Y | Buttons 1 to 4 |
| Select | Coin |
| Start | 1 player start |
| R1 | 2 player start |
| L1 | Button 5 |

**Snake Pit, Rescue Raider, Sente Diagnostic:** D-pad moves; X / B / Y / A aim or whip up, down, left, right; R1 fires; L1 is 2 player start. A docked right stick also aims.

**Off The Wall:** D-pad is the joystick; Y / A turn the dial left and right; L1 is 2 player start.

**Trivial Pursuit:** A green, B red. **Name That Tune:** A red, B yellow, X green, Y blue.

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/BallySente/BallySente_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_BallySente_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/ballysente/common/`.
4. Open openFPGA > Arcade Multi > Bally/Sente SAC-1 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-played on Analogue Pocket; timing passes; not every set verified on hardware; Shrike Avenger has not been confirmed to boot (it did not in simulation); sound was compared with MAME in simulation for Chicken Shift only; trackball, dial, stick and gun games use the D-pad or a docked controller stick; no save file, so high scores and operator settings are not kept; no mouse, spinner, screen flip or cabinet artwork; no DIP switch menu; players 2-4 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Use MAME 0.289 archives. Every game also needs `sente6vb.zip`.

| Game | MAME archives | Pocket output |
|---|---|---|
| Chicken Shift | cshift.zip, sente6vb.zip | cshift.rom |
| Gimme A Break | gimeabrk.zip, sente6vb.zip | gimeabrk.rom |
| Goalie Ghost | gghost.zip, sente6vb.zip | gghost.rom |
| Grudge Match | grudge.zip, sente6vb.zip | grudge.rom |
| Hat Trick | hattrick.zip, sente6vb.zip | hattrick.rom |
| Mini Golf | minigolf.zip, sente6vb.zip | minigolf.rom |
| Name That Tune | nametune.zip, sente6vb.zip | nametune.rom |
| Night Stocker | nstocker.zip, sente6vb.zip | nstocker.rom |
| Off The Wall | otwalls.zip, sente6vb.zip | otwalls.rom |
| Rescue Raider | rescraid.zip, sente6vb.zip | rescraid.rom |
| Sente Diagnostic Cartridge | sentetst.zip, sente6vb.zip | sentetst.rom |
| Shrike Avenger | shrike.zip, sente6vb.zip | shrike.rom |
| Snacks'n Jaxson | snakjack.zip, sente6vb.zip | snakjack.rom |
| Snake Pit | snakepit.zip, sente6vb.zip | snakepit.rom |
| Spiker | spiker.zip, sente6vb.zip | spiker.rom |
| Stocker | stocker.zip, sente6vb.zip | stocker.rom |
| Stompin' | stompin.zip, sente6vb.zip | stompin.rom |
| Street Football | sfootbal.zip, sente6vb.zip | sfootbal.rom |
| Team Hat Trick | teamht.zip, sente6vb.zip | teamht.rom |
| Toggle | toggle.zip, sente6vb.zip | toggle.rom |
| Trivial Pursuit (All Star Sports Edition) | triviasp.zip, sente6vb.zip | triviasp.rom |
| Trivial Pursuit (Baby Boomer Edition) | triviabb.zip, sente6vb.zip | triviabb.rom |
| Trivial Pursuit (Genus II Edition) | triviag2.zip, sente6vb.zip | triviag2.rom |
| Trivial Pursuit (Think Tank - Genus Edition) | triviag1.zip, sente6vb.zip | triviag1.rom |
| Trivial Pursuit (Volumen III, Spanish, Maibesa License) | triviaes.zip, sente6vb.zip | triviaes.rom |
| Trivial Pursuit (Young Players Edition) | triviayp.zip, sente6vb.zip | triviayp.rom |
| Grudge Match (V00.80, Prototype) | grudgep.zip, grudge.zip, sente6vb.zip | grudgep.rom |
| Grudge Match (V00.90, Italy, Location Test) | grudgei.zip, grudge.zip, sente6vb.zip | grudgei.rom |
| Mini Golf (10 - 8 - 85) | minigolfb.zip, minigolf.zip, sente6vb.zip | minigolfb.rom |
| Mini Golf (11 - 25 - 85) | minigolfa.zip, minigolf.zip, sente6vb.zip | minigolfa.rom |
| Mini Golf (Cocktail, 10 - 18 - 85) | minigolfct.zip, minigolf.zip, sente6vb.zip | minigolfct.rom |
| Name That Tune (Bally, 3 - 23 - 86) | nametunea.zip, nametune.zip, sente6vb.zip | nametunea.rom |
| Night Stocker (8 - 27 - 86) | nstockera.zip, nstocker.zip, sente6vb.zip | nstockera.rom |
| Rescue Raider (Stand-Alone) | rescraida.zip, rescraid.zip, sente6vb.zip | rescraida.rom |
| Snake Pit (9 - 14 - 84) | snakepita.zip, snakepit.zip, sente6vb.zip | snakepita.rom |
| Spiker (5 - 5 - 86) | spikera.zip, spiker.zip, sente6vb.zip | spikera.rom |
| Spiker (Earliest) | spikerb.zip, spiker.zip, sente6vb.zip | spikerb.rom |
| Stompin' (Prototype) | stompina.zip, stompin.zip, sente6vb.zip | stompina.rom |
| Trivial Pursuit (Think Tank - Genus Edition) (12 - 14 - 84) | triviag1a.zip, triviag1.zip, sente6vb.zip | triviag1a.rom |
| Trivial Pursuit (Volumen II, Spanish, Maibesa License) | triviaes2.zip, triviaes.zip, sente6vb.zip | triviaes2.rom |

## Credits

- Original FPGA core: **Rodimus (RodimusFVC)** ([Arcade-BallySenteSAC1_MiSTer](https://github.com/RodimusFVC/Arcade-BallySenteSAC1_MiSTer)). [Tip him on Ko-fi](https://ko-fi.com/rodimusfvc).
- Thanks to the **MAME team** for the hardware reference.
- Analogue Pocket port and Windows ROM Builder: **BAZSET**.
- Licence texts are in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
