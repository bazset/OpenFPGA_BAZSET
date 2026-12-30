<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#williams"><img src="../docs/assets/arcade/williams/marquee-color.jpg" alt="Williams Multicore marquee" width="800"></a>

# Williams Multicore

**Williams 6809 arcade hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-233336?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Williams/Williams_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-233336?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Williams/BAZSET_Williams_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Defender, Stargate, Joust, Robotron 2084, Sinistar, Bubbles, Splat, Blaster and more Williams arcade games in one Arcade Multi core. 20 games. Owner-tested on Analogue Pocket. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape.

<a name="play-controls"></a>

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
