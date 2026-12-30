<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#williams"><img src="../docs/assets/arcade/williams/marquee-color.jpg" alt="Williams Multicore marquee" width="800"></a>

# Williams Multicore

**Williams 6809 arcade hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-233336?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Williams/Williams_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-233336?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Williams/BAZSET_Williams_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Defender, Stargate, Joust, Robotron 2084, Sinistar, Bubbles, Splat, Blaster and more Williams arcade games in one Arcade Multi core. 20 games. Owner-tested on Analogue Pocket. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 20 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/alienar"><img src="../docs/assets/references/williams/mame/alienar.png" alt="Alien Arena — original arcade gameplay screenshot" width="220"></a><br><b>Alien Arena</b><br><a href="https://data.spludlow.co.uk/mame/machine/alienar">MAME set: alienar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blaster"><img src="../docs/assets/references/williams/mame/blaster.png" alt="Blaster — original arcade gameplay screenshot" width="220"></a><br><b>Blaster</b><br><a href="https://data.spludlow.co.uk/mame/machine/blaster">MAME set: blaster</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bubbles"><img src="../docs/assets/references/williams/mame/bubbles.png" alt="Bubbles — original arcade gameplay screenshot" width="220"></a><br><b>Bubbles</b><br><a href="https://data.spludlow.co.uk/mame/machine/bubbles">MAME set: bubbles</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/colony7"><img src="../docs/assets/references/williams/mame/colony7.png" alt="Colony 7 — original arcade gameplay screenshot" width="220"></a><br><b>Colony 7</b><br><a href="https://data.spludlow.co.uk/mame/machine/colony7">MAME set: colony7</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/conquest"><img src="../docs/assets/references/williams/mame/conquest.png" alt="Conquest — original arcade gameplay screenshot" width="220"></a><br><b>Conquest</b><br><a href="https://data.spludlow.co.uk/mame/machine/conquest">MAME set: conquest</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/defender"><img src="../docs/assets/references/williams/mame/defender.png" alt="Defender — original arcade gameplay screenshot" width="220"></a><br><b>Defender</b><br><a href="https://data.spludlow.co.uk/mame/machine/defender">MAME set: defender</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/inferno"><img src="../docs/assets/references/williams/mame/inferno.png" alt="Inferno — original arcade gameplay screenshot" width="220"></a><br><b>Inferno</b><br><a href="https://data.spludlow.co.uk/mame/machine/inferno">MAME set: inferno</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/jin"><img src="../docs/assets/references/williams/mame/jin.png" alt="Jin — original arcade gameplay screenshot" width="220"></a><br><b>Jin</b><br><a href="https://data.spludlow.co.uk/mame/machine/jin">MAME set: jin</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/joust"><img src="../docs/assets/references/williams/mame/joust.png" alt="Joust — original arcade gameplay screenshot" width="220"></a><br><b>Joust</b><br><a href="https://data.spludlow.co.uk/mame/machine/joust">MAME set: joust</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/joust2"><img src="../docs/assets/references/williams/mame/joust2.png" alt="Joust 2 - Survival Of The Fittest — original arcade gameplay screenshot" width="220"></a><br><b>Joust 2 - Survival Of The Fittest</b><br><a href="https://data.spludlow.co.uk/mame/machine/joust2">MAME set: joust2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lottofun"><img src="../docs/assets/references/williams/mame/lottofun.png" alt="Lotto Fun — original arcade gameplay screenshot" width="220"></a><br><b>Lotto Fun</b><br><a href="https://data.spludlow.co.uk/mame/machine/lottofun">MAME set: lottofun</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mayday"><img src="../docs/assets/references/williams/mame/mayday.png" alt="Mayday — original arcade gameplay screenshot" width="220"></a><br><b>Mayday</b><br><a href="https://data.spludlow.co.uk/mame/machine/mayday">MAME set: mayday</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mysticm"><img src="../docs/assets/references/williams/mame/mysticm.png" alt="Mystic Marathon — original arcade gameplay screenshot" width="220"></a><br><b>Mystic Marathon</b><br><a href="https://data.spludlow.co.uk/mame/machine/mysticm">MAME set: mysticm</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/playball"><img src="../docs/assets/references/williams/mame/playball.png" alt="PlayBall — original arcade gameplay screenshot" width="220"></a><br><b>PlayBall</b><br><a href="https://data.spludlow.co.uk/mame/machine/playball">MAME set: playball</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/robotron"><img src="../docs/assets/references/williams/mame/robotron.png" alt="Robotron 2084 — original arcade gameplay screenshot" width="220"></a><br><b>Robotron 2084</b><br><a href="https://data.spludlow.co.uk/mame/machine/robotron">MAME set: robotron</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sinistar"><img src="../docs/assets/references/williams/mame/sinistar.png" alt="Sinistar — original arcade gameplay screenshot" width="220"></a><br><b>Sinistar</b><br><a href="https://data.spludlow.co.uk/mame/machine/sinistar">MAME set: sinistar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spdball"><img src="../docs/assets/references/williams/mame/spdball.png" alt="Speed Ball — original arcade gameplay screenshot" width="220"></a><br><b>Speed Ball</b><br><a href="https://data.spludlow.co.uk/mame/machine/spdball">MAME set: spdball</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/splat"><img src="../docs/assets/references/williams/mame/splat.png" alt="Splat — original arcade gameplay screenshot" width="220"></a><br><b>Splat</b><br><a href="https://data.spludlow.co.uk/mame/machine/splat">MAME set: splat</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/stargate"><img src="../docs/assets/references/williams/mame/stargate.png" alt="Stargate — original arcade gameplay screenshot" width="220"></a><br><b>Stargate</b><br><a href="https://data.spludlow.co.uk/mame/machine/stargate">MAME set: stargate</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tshoot"><img src="../docs/assets/references/williams/mame/tshoot.png" alt="Turkey Shoot — original arcade gameplay screenshot" width="220"></a><br><b>Turkey Shoot</b><br><a href="https://data.spludlow.co.uk/mame/machine/tshoot">MAME set: tshoot</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Defender (1981) was Eugene Jarvis's first video game; he had been a pinball programmer. ([source](https://en.wikipedia.org/wiki/Defender_(1981_video_game)))
- Robotron: 2084, by Jarvis and Larry DeMar, popularised twin-stick controls. ([source](https://en.wikipedia.org/wiki/Robotron:_2084))
- Joust (1982) was led by designer John Newcomer. ([source](https://en.wikipedia.org/wiki/Joust_(video_game)))

<a name="play-tips"></a>

## Playing tips

- In Defender, watch the scanner as much as the screen.
- In Joust, the higher lance wins: flap to get above your opponent.
- In Robotron, keep moving and rescue the family for points.

## The hardware

Williams' 6809-based arcade boards of the early 1980s.

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move; stands in for the Speed Ball trackball, Turkey Shoot gun and Conquest dial. Defender and Stargate: up / down |
| A / B / X / Y | Buttons 1 to 4, as each game uses them (Defender: Thrust, Fire, Smart Bomb, Hyperspace) |
| X / B / Y / A | Robotron 2084, Splat, Inferno: fire or throw up / down / left / right |
| R | Defender and Stargate: Reverse. Other games: 2P start / extra |
| L | Stargate: Inviso. Most other games: pause |
| Select | Coin |
| Start | Player 1 start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Williams/Williams_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_Williams_ROM_Builder.exe`, choose a game and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/williamsmulti/common/`.
4. Open openFPGA > Arcade Multi > Williams Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.120 ns worst slack); not every game individually verified; Speed Ball, Turkey Shoot and Conquest use the D-pad in place of trackball, gun and dial; high scores and game settings are not saved; no DIP switch menu; the alternate and bootleg versions from the MiSTer core are not included; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | Year | MAME archives | Pocket output |
|---|---|---|---|
| Alien Arena | 1985 | alienar.zip | alienar.rom |
| Blaster | 1983 | blaster.zip | blaster.rom |
| Bubbles | 1982 | bubbles.zip | bubbles.rom |
| Colony 7 | 1981 | colony7.zip | colony7.rom |
| Conquest | 1982 | conquest.zip | conquest.rom |
| Defender | 1980 | defender.zip | defender.rom |
| Inferno | 1984 | inferno.zip | inferno.rom |
| Jin | 1982 | jin.zip | jin.rom |
| Joust 2 - Survival Of The Fittest | 1986 | joust2.zip | joust2.rom |
| Joust | 1982 | joust.zip | joust.rom |
| Lotto Fun | 1987 | lottofun.zip | lottofun.rom |
| Mayday | 1980 | mayday.zip | mayday.rom |
| Mystic Marathon | 1983 | mysticm.zip | mysticm.rom |
| PlayBall | 1983 | playball.zip | playball.rom |
| Robotron 2084 | 1982 | robotron.zip | robotron.rom |
| Sinistar | 1982 | sinistar.zip | sinistar.rom |
| Speed Ball | 1985 | spdball.zip | spdball.rom |
| Splat | 1982 | splat.zip | splat.rom |
| Stargate | 1981 | stargate.zip | stargate.rom |
| Turkey Shoot | 1984 | tshoot.zip | tshoot.rom |

## Credits

- Williams arcade core: **RodimusFVC** ([Arcade-Williams_MiSTer](https://github.com/RodimusFVC/Arcade-Williams_MiSTer)). Released on Pocket with permission.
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
