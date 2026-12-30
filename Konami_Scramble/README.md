<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#konami_scramble"><img src="../docs/assets/arcade/konami_scramble/marquee-color.jpg" alt="Konami Scramble marquee" width="800"></a>

# Konami Scramble

**Konami Scramble hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami_Scramble/KonamiScramble_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami_Scramble/BAZSET_KonamiScramble_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Scramble, Super Cobra, Frogger, Amidar, The End and more of Konami's early-80s Scramble hardware family in one Arcade Multi core. Owner-tested on Analogue Pocket. 22 selectable sets; pick the game when the core starts. Vertical games keep their shape; Dark Planet and Strategy X are horizontal.

<a name="play-controls"></a>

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
