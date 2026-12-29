<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#technos68k"><img src="../docs/assets/arcade/technos68k/marquee-color.jpg" alt="Technos 68000 Multicore marquee" width="800"></a>

# Technos 68000 Multicore

**TECHNOS JAPAN &middot; 1989-1993 &middot; ANALOGUE POCKET &middot; Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos68K/Technos68K_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos68K/BAZSET_Technos68K_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) &nbsp; [MRA recipes](mra/README.md) &nbsp; [Source](source/) &nbsp; [All BAZSET cores](../)

[Controls](#play-controls) &nbsp; [Setup](#pocket-setup) &nbsp; [Playing tips](#play-tips) &nbsp; [Hardware](#arcade-board) &nbsp; [Gallery](#arcade-gallery)

</div>

---

## Welcome

Seven arcade games on Technos 68000 hardware in one Pocket core, 33 selectable sets: street brawls, two wrestling classics, a 3D block puzzle and a missile strategy game.

| Game | Year | Sets |
|---|---:|---:|
| Double Dragon 3: The Rosetta Stone | 1990 | 4 |
| The Combatribes | 1990 | 6 |
| WWF WrestleFest | 1991 | 6 |
| WWF Superstars | 1989 | 8 |
| Block Out | 1989 | 4 |
| Shadow Force | 1993 | 3 |
| Agress: Missile Daisenryaku | 1991 | 2 |

<a name="arcade-gallery"></a>

## Gallery

<table><tr><td><img src="screenshots/double_dragon_3.png" width="400" alt="Double Dragon 3"><br><sub>Double Dragon 3</sub></td><td><img src="screenshots/combatribes.png" width="400" alt="The Combatribes"><br><sub>The Combatribes</sub></td></tr><tr><td><img src="screenshots/wrestlefest.png" width="400" alt="WWF WrestleFest"><br><sub>WWF WrestleFest</sub></td><td><img src="screenshots/wwf_superstars.png" width="400" alt="WWF Superstars"><br><sub>WWF Superstars</sub></td></tr></table>

*Frames produced by this core's HDL in simulation, not photographs or captures from a Pocket.*

## Did you know?

- Double Dragon 3 lets you spend real coins in its shops, for new moves, weapons, extra fighters and energy.
- WWF Superstars (1989) was Technos' first WWF arcade game. WrestleFest followed in 1991 and added a Royal Rumble mode.
- Block Out turns the falling-block puzzle on its head: you look down into a 3D pit and rotate pieces on three axes.
- The Combatribes gives you three very different brawlers: Berserker, Bullova and Blitz.

<a name="play-tips"></a>

## Playing tips

- In the beat 'em ups, step up or down the screen to line up an attack instead of walking straight at an enemy.
- In the wrestling games, wear an opponent down with strikes before trying a pin.
- In Block Out, keep the layers flat: one deep hole is hard to reach again.
- Shadow Force runs a long ROM check when it starts. Wait for it to finish.

<a name="arcade-board"></a>

## The hardware

Motorola 68000 main CPU, Z80 sound CPU, Yamaha FM and OKI ADPCM sound. The core carries two bitstreams, and the Pocket picks the right one for the game you launch.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X / Y | Buttons 1 / 2 / 3 / 4 |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |
| L | Pause |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos68K/Technos68K_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Download the [Windows ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos68K/BAZSET_Technos68K_ROM_Builder.exe), choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/technos68k/common/`.
4. Open openFPGA > Arcade Multi > Technos 68000 Multicore and pick a game.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+1.127 ns worst setup slack); not every set individually verified; Dock and players 3 and 4 not verified; high scores are not saved; no DIP switch menu. See the [verification notes](verification/README.md).

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Double Dragon 3- The Rosetta Stone | ddragon3.zip | ddragon3.rom |
| Double Dragon 3- The Rosetta Stone (Bootleg) | ddragon3b.zip, ddragon3.zip | ddragon3b.rom |
| Double Dragon 3- The Rosetta Stone (Japan) | ddragon3j.zip, ddragon3.zip | ddragon3j.rom |
| Double Dragon 3- The Rosetta Stone (Prototype) | ddragon3p.zip, ddragon3.zip | ddragon3p.rom |
| Agress - Missile Daisenryaku | agress.zip | agress.rom |
| Agress - Missile Daisenryaku (English Bootleg) | agressb.zip, agress.zip | agressb.rom |
| Block Out | blockout.zip | blockout.rom |
| Block Out (Europe And Oceania) | blockout3.zip, blockout.zip | blockout3.rom |
| Block Out (Japan) | blockoutj.zip, blockout.zip | blockoutj.rom |
| Block Out (Set 2) | blockout2.zip, blockout.zip | blockout2.rom |
| Shadow Force | shadfrce.zip | shadfrce.rom |
| Shadow Force (US, Version 2) | shadfrceu.zip, shadfrce.zip | shadfrceu.rom |
| Shadow Force - Henshin Ninja (Japan, Version 2) | shadfrcej.zip, shadfrce.zip | shadfrcej.rom |
| The Combatribes | ctribe.zip | ctribe.rom |
| The Combatribes (Bootleg Set 1) | ctribeb.zip, ctribe.zip | ctribeb.rom |
| The Combatribes (Bootleg Set 2) | ctribeb2.zip, ctribe.zip | ctribeb2.rom |
| The Combatribes (Japan, Rev 2) | ctribej.zip, ctribe.zip | ctribej.rom |
| The Combatribes (US, Rev 1) | ctribeu1.zip, ctribe.zip | ctribeu1.rom |
| The Combatribes (US, Rev 2, Set 2) | ctribeua.zip, ctribe.zip | ctribeua.rom |
| WWF Superstars | wwfsstar.zip | wwfsstar.rom |
| WWF Superstars (Bootleg With 2xYM2203) | wwfsstarb2.zip, wwfsstar.zip | wwfsstarb2.rom |
| WWF Superstars (Bootleg) | wwfsstarb.zip, wwfsstar.zip | wwfsstarb.rom |
| WWF Superstars (Canada) | wwfsstarc.zip, wwfsstar.zip | wwfsstarc.rom |
| WWF Superstars (Japan) | wwfsstarj.zip, wwfsstar.zip | wwfsstarj.rom |
| WWF Superstars (US Revision 4) | wwfsstaru4.zip, wwfsstar.zip | wwfsstaru4.rom |
| WWF Superstars (US Revision 6) | wwfsstaru6.zip, wwfsstar.zip | wwfsstaru6.rom |
| WWF Superstars (US Revision 7) | wwfsstaru7.zip, wwfsstar.zip | wwfsstaru7.rom |
| WWF WrestleFest | wwfwfest.zip | wwfwfest.rom |
| WWF WrestleFest (Japan) | wwfwfestj.zip, wwfwfest.zip | wwfwfestj.rom |
| WWF WrestleFest (Korea) | wwfwfestk.zip, wwfwfest.zip | wwfwfestk.rom |
| WWF WrestleFest (US Bootleg) | wwfwfestub.zip, wwfwfest.zip | wwfwfestub.rom |
| WWF WrestleFest (US) | wwfwfestu1.zip, wwfwfest.zip | wwfwfestu1.rom |
| WWF WrestleFest (US, Rev 2) | wwfwfestu.zip, wwfwfest.zip | wwfwfestu.rom |

## Credits

- Technos 68000 arcade core: **RodimusFVC** ([Arcade-Technos68K_MiSTer](https://github.com/RodimusFVC/Arcade-Technos68K_MiSTer)). Released on Pocket with permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Component notices: see [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) &nbsp; [Release receipt](RELEASE_RECEIPT.json) &nbsp; [Compatibility](../docs/COMPATIBILITY.md)

**Support RodimusFVC:** this core uses his work. If you enjoy it, you can [tip him on Ko-fi](https://ko-fi.com/rodimusfvc).

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
