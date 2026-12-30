<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#konami_scramble"><img src="../docs/assets/arcade/konami_scramble/marquee-color.jpg" alt="Konami Scramble marquee" width="800"></a>

# Konami Scramble

**Konami Scramble hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami_Scramble/KonamiScramble_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami_Scramble/BAZSET_KonamiScramble_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Scramble, Super Cobra, Frogger, Amidar, The End and more of Konami's early-80s Scramble hardware family in one Arcade Multi core. Owner-tested on Analogue Pocket. 22 selectable sets; pick the game when the core starts. Vertical games keep their shape; Dark Planet and Strategy X are horizontal.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 22 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/superbona"><img src="../docs/assets/references/konami_scramble/mame/superbona.png" alt="Agent Super Bond (Super Cobra conversion, not encrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Agent Super Bond (Super Cobra conversion, not encrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/superbona">MAME set: superbona</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/amidars"><img src="../docs/assets/references/konami_scramble/mame/amidars.png" alt="Amidar (Scramble) — original arcade gameplay screenshot" width="220"></a><br><b>Amidar (Scramble)</b><br><a href="https://data.spludlow.co.uk/mame/machine/amidars">MAME set: amidars</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/anteater"><img src="../docs/assets/references/konami_scramble/mame/anteater.png" alt="Anteater — original arcade gameplay screenshot" width="220"></a><br><b>Anteater</b><br><a href="https://data.spludlow.co.uk/mame/machine/anteater">MAME set: anteater</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/armorcar"><img src="../docs/assets/references/konami_scramble/mame/armorcar.png" alt="Armored Car — original arcade gameplay screenshot" width="220"></a><br><b>Armored Car</b><br><a href="https://data.spludlow.co.uk/mame/machine/armorcar">MAME set: armorcar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/atlantis2"><img src="../docs/assets/references/konami_scramble/mame/atlantis2.png" alt="Battle of Atlantis — original arcade gameplay screenshot" width="220"></a><br><b>Battle of Atlantis</b><br><a href="https://data.spludlow.co.uk/mame/machine/atlantis2">MAME set: atlantis2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/calipso"><img src="../docs/assets/references/konami_scramble/mame/calipso.png" alt="Calipso — original arcade gameplay screenshot" width="220"></a><br><b>Calipso</b><br><a href="https://data.spludlow.co.uk/mame/machine/calipso">MAME set: calipso</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/cavelon"><img src="../docs/assets/references/konami_scramble/mame/cavelon.png" alt="Cavelon — original arcade gameplay screenshot" width="220"></a><br><b>Cavelon</b><br><a href="https://data.spludlow.co.uk/mame/machine/cavelon">MAME set: cavelon</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/darkplnt"><img src="../docs/assets/references/konami_scramble/mame/darkplnt.png" alt="Dark Planet — original arcade gameplay screenshot" width="220"></a><br><b>Dark Planet</b><br><a href="https://data.spludlow.co.uk/mame/machine/darkplnt">MAME set: darkplnt</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/frogger"><img src="../docs/assets/references/konami_scramble/mame/frogger.png" alt="Frogger (Konami Bugfixed) — original arcade gameplay screenshot" width="220"></a><br><b>Frogger (Konami Bugfixed)</b><br><a href="https://data.spludlow.co.uk/mame/machine/frogger">MAME set: frogger</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/losttomb"><img src="../docs/assets/references/konami_scramble/mame/losttomb.png" alt="Lost Tomb — original arcade gameplay screenshot" width="220"></a><br><b>Lost Tomb</b><br><a href="https://data.spludlow.co.uk/mame/machine/losttomb">MAME set: losttomb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mars"><img src="../docs/assets/references/konami_scramble/mame/mars.png" alt="Mars — original arcade gameplay screenshot" width="220"></a><br><b>Mars</b><br><a href="https://data.spludlow.co.uk/mame/machine/mars">MAME set: mars</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mimonscr"><img src="../docs/assets/references/konami_scramble/mame/mimonscr.png" alt="Mighty Monkey (Scramble Hardware) [bl] — original arcade gameplay screenshot" width="220"></a><br><b>Mighty Monkey (Scramble Hardware) [bl]</b><br><a href="https://data.spludlow.co.uk/mame/machine/mimonscr">MAME set: mimonscr</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/minefld"><img src="../docs/assets/references/konami_scramble/mame/minefld.png" alt="Minefield — original arcade gameplay screenshot" width="220"></a><br><b>Minefield</b><br><a href="https://data.spludlow.co.uk/mame/machine/minefld">MAME set: minefld</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/moonwar"><img src="../docs/assets/references/konami_scramble/mame/moonwar.png" alt="Moon War — original arcade gameplay screenshot" width="220"></a><br><b>Moon War</b><br><a href="https://data.spludlow.co.uk/mame/machine/moonwar">MAME set: moonwar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rescue"><img src="../docs/assets/references/konami_scramble/mame/rescue.png" alt="Rescue — original arcade gameplay screenshot" width="220"></a><br><b>Rescue</b><br><a href="https://data.spludlow.co.uk/mame/machine/rescue">MAME set: rescue</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/scramble"><img src="../docs/assets/references/konami_scramble/mame/scramble.png" alt="Scramble (Stern, Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Scramble (Stern, Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/scramble">MAME set: scramble</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spdcoin"><img src="../docs/assets/references/konami_scramble/mame/spdcoin.png" alt="Speed Coin — original arcade gameplay screenshot" width="220"></a><br><b>Speed Coin</b><br><a href="https://data.spludlow.co.uk/mame/machine/spdcoin">MAME set: spdcoin</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/stratgyx"><img src="../docs/assets/references/konami_scramble/mame/stratgyx.png" alt="Strategy X — original arcade gameplay screenshot" width="220"></a><br><b>Strategy X</b><br><a href="https://data.spludlow.co.uk/mame/machine/stratgyx">MAME set: stratgyx</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/scobra"><img src="../docs/assets/references/konami_scramble/mame/scobra.png" alt="Super Cobra — original arcade gameplay screenshot" width="220"></a><br><b>Super Cobra</b><br><a href="https://data.spludlow.co.uk/mame/machine/scobra">MAME set: scobra</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tazmania"><img src="../docs/assets/references/konami_scramble/mame/tazmania.png" alt="Tazz-Mania (Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Tazz-Mania (Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tazmania">MAME set: tazmania</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/theend"><img src="../docs/assets/references/konami_scramble/mame/theend.png" alt="The End — original arcade gameplay screenshot" width="220"></a><br><b>The End</b><br><a href="https://data.spludlow.co.uk/mame/machine/theend">MAME set: theend</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/turtles"><img src="../docs/assets/references/konami_scramble/mame/turtles.png" alt="Turtles — original arcade gameplay screenshot" width="220"></a><br><b>Turtles</b><br><a href="https://data.spludlow.co.uk/mame/machine/turtles">MAME set: turtles</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Scramble (1981) was the first side-scrolling shooter with forced scrolling and several distinct levels. ([source](https://en.wikipedia.org/wiki/Scramble_(video_game)))
- Scramble was Konami's first major worldwide hit. ([source](https://en.wikipedia.org/wiki/Scramble_(video_game)))
- Frogger was developed by Konami and distributed in North America by Sega/Gremlin. ([source](https://en.wikipedia.org/wiki/Frogger))

<a name="play-tips"></a>

## Playing tips

- In Scramble, keep bombing fuel tanks or you will run dry.
- In Frogger, plan the river crossing before you leave the middle bank.
- In The End, stop the enemies stealing your bricks.

## The hardware

Konami's Scramble board family: two Z80 processors and AY-3-8910 sound.

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move (also turns the dial in dial games) |
| A / B / X / Y | Buttons 1 to 4, as each game uses them |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami_Scramble/KonamiScramble_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_KonamiScramble_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/konami_scramble/common/`.
4. Open openFPGA > Arcade Multi > Konami Scramble.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.107 ns worst slack); not every set individually verified on hardware; dial games use the D-pad; high scores are not saved; no DIP switch menu; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Agent Super Bond (Super Cobra conversion, not encrypted) | superbon.zip, superbona.zip | superbona.rom |
| Amidar (Scramble) | amidar.zip, amidars.zip | amidars.rom |
| Anteater | anteater.zip | anteater.rom |
| Armored Car | armorcar.zip | armorcar.rom |
| Battle of Atlantis | atlantis.zip, atlantis2.zip | atlantis2.rom |
| Calipso | calipso.zip | calipso.rom |
| Cavelon | cavelon.zip | cavelon.rom |
| Dark Planet | darkplnt.zip | darkplnt.rom |
| Frogger (Konami Bugfixed) | frogger.zip, froggers2.zip | frogger.rom |
| Lost Tomb | losttomb.zip | losttomb.rom |
| Mars | mars.zip | mars.rom |
| Mighty Monkey (Scramble Hardware) [bl] | mimonkey.zip | mimonscr.rom |
| Minefield | minefld.zip | minefld.rom |
| Moon War | moonwar.zip | moonwar.rom |
| Rescue | rescue.zip | rescue.rom |
| Scramble (Stern, Set 1) | scramble.zip, scrambles.zip | scramble.rom |
| Speed Coin | spdcoin.zip | spdcoin.rom |
| Strategy X | stratgyx.zip | stratgyx.rom |
| Super Cobra | scobra.zip | scobra.rom |
| Tazz-Mania (Set 1) | tazmania.zip | tazmania.rom |
| The End | theend.zip | theend.rom |
| Turtles | turtles.zip | turtles.rom |

## Credits

- Scramble hardware model: **MikeJ** (fpgaarcade). MiSTer port: **Sorgelig** ([Arcade-Scramble_MiSTer](https://github.com/MiSTer-devel/Arcade-Scramble_MiSTer)).
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream notices are in [NOTICE](NOTICE.txt); the licence is [GPL v3](COPYING-GPL-3.0.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
