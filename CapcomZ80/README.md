<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#capcomz80"><img src="../docs/assets/arcade/capcomz80/marquee-color.jpg" alt="Capcom Z80 marquee" width="800"></a>

# Capcom Z80

**Capcom 1942, Commando, Gun.Smoke, Legendary Wings, Black Tiger and more - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CapcomZ80/CapcomZ80_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CapcomZ80/BAZSET_CapcomZ80_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

1942, 1943, Commando, Gun.Smoke, Legendary Wings, Black Tiger, Side Arms and more of the Capcom Z80 boards in one Arcade Multi core. Owner-tested on Analogue Pocket. 85 selectable sets. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape. Gun.Smoke: Y, X and A shoot left, up and right.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X / Y | Buttons 1 to 4, as each game uses them (Gun.Smoke: Y / X / A shoot left / up / right) |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CapcomZ80/CapcomZ80_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_CapcomZ80_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/capcomz80/common/`.
4. Open openFPGA > Arcade Multi > Capcom Z80 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.108 ns worst slack); not every set individually verified; high scores are not saved; no DIP switch menu; Dock and players 2 to 4 not verified; Fire Ball sound was very quiet in simulation. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| 1942 | 1942.zip | 1942.rom |
| 1942 (Bootleg On Vulgus Hardware) | 1942iti.zip, 1942.zip | 1942iti.rom |
| 1942 (First Version) | 1942b.zip, 1942.zip | 1942b.rom |
| 1942 (Revision A) | 1942a.zip, 1942.zip | 1942a.rom |
| 1942 (Revision A, Bootleg) | 1942abl.zip, 1942.zip | 1942abl.rom |
| 1942 (Tecfri PCB, Bootleg) | 1942p.zip, 1942.zip | 1942p.rom |
| 1942 (Williams Electronics License) | 1942w.zip, 1942.zip | 1942w.rom |
| 1943 Kai- Midway Kaisen | 1943kai.zip | 1943kai.rom |
| 1943- Battle Of Midway (Bootleg, Hack Of Japan Set) | 1943b.zip, 1943.zip | 1943b.rom |
| 1943- Midway Kaisen (Bootleg) | 1943bj.zip, 1943.zip | 1943bj.rom |
| 1943- Midway Kaisen (Japan) | 1943ja.zip, 1943.zip | 1943ja.rom |
| 1943- Midway Kaisen (Japan, No Protection Hack) | 1943jah.zip, 1943.zip | 1943jah.rom |
| 1943- Midway Kaisen (Japan, Rev B) | 1943j.zip, 1943.zip | 1943j.rom |
| 1943- The Battle Of Midway | 1943.zip | 1943.rom |
| 1943- The Battle Of Midway (US) | 1943ua.zip, 1943.zip | 1943ua.rom |
| 1943- The Battle Of Midway (US, Rev C) | 1943u.zip, 1943.zip | 1943u.rom |
| 1943- The Battle Of Midway Mark II | 1943mii.zip | 1943mii.rom |
| Ares No Tsubasa (Japan, Rev. A) | lwingsja.zip, lwings.zip | lwingsja.rom |
| Ares No Tsubasa (Japan, Rev. B) | lwingsj.zip, lwings.zip | lwingsj.rom |
| Avengers | avengers.zip | avengers.rom |
| Avengers (US) | avengersc.zip, avengers.zip | avengersc.rom |
| Avengers (US, Rev. A) | avengersb.zip, avengers.zip | avengersb.rom |
| Avengers (US, Rev. C) | avengersa.zip, avengers.zip | avengersa.rom |
| Black Dragon (Bootleg) | blkdrgonb.zip, blktiger.zip | blkdrgonb.rom |
| Black Dragon (Japan) | blkdrgon.zip, blktiger.zip | blkdrgon.rom |
| Black Tiger | blktiger.zip | blktiger.rom |
| Black Tiger (Bootleg Set 1) | blktigerb1.zip, blktiger.zip | blktigerb1.rom |
| Black Tiger (Bootleg Set 2) | blktigerb2.zip, blktiger.zip | blktigerb2.rom |
| Black Tiger (US, Older) | blktigera.zip, blktiger.zip | blktigera.rom |
| Black Tiger - Black Dragon (Mixed Bootleg) | blktigerb3.zip, blktiger.zip | blktigerb3.rom |
| Commando | commando.zip | commando.rom |
| Commando (Bootleg Set 1) | commandob.zip, commando.zip | commandob.rom |
| Commando (Bootleg Set 2) | commandob2.zip, commando.zip | commandob2.rom |
| Commando (Bootleg Set 3) | commandob3.zip, commando.zip | commandob3.rom |
| Commando (US Set 1) | commandou.zip, commando.zip | commandou.rom |
| Commando (US Set 2) | commandou2.zip, commando.zip | commandou2.rom |
| Dyger | dyger.zip | dyger.rom |
| Dyger (Korea, Set 2) | dygera.zip, dyger.zip | dygera.rom |
| Exed Exes | exedexes.zip | exedexes.rom |
| Fire Ball | fball.zip | fball.rom |
| Gun.Smoke | gunsmoke.zip | gunsmoke.rom |
| Gun.Smoke (Germany, 1985-11-15, Censored) | gunsmokeg.zip, gunsmoke.zip | gunsmokeg.rom |
| Gun.Smoke (Japan, 1985-11-15) | gunsmokej.zip, gunsmoke.zip | gunsmokej.rom |
| Gun.Smoke (USA And Canada, 1985-11-15, Set 1) | gunsmokeub.zip, gunsmoke.zip | gunsmokeub.rom |
| Gun.Smoke (USA And Canada, 1985-11-15, Set 2) | gunsmokeuc.zip, gunsmoke.zip | gunsmokeuc.rom |
| Gun.Smoke (USA And Canada, 1986-01-20) | gunsmokeua.zip, gunsmoke.zip | gunsmokeua.rom |
| Gun.Smoke (USA And Canada, 1986-04-08) | gunsmokeu.zip, gunsmoke.zip | gunsmokeu.rom |
| Gun.Smoke (World, 1985-11-15) (Bootleg) | gunsmokeb.zip, gunsmoke.zip | gunsmokeb.rom |
| Hissatsu Buraiken (Japan, Bootleg) | buraikenb.zip, avengers.zip | buraikenb.rom |
| Hissatsu Buraiken (Japan, Rev. A) | buraiken.zip, avengers.zip | buraiken.rom |
| Hyper Dyne Side Arms | sidearms.zip | sidearms.rom |
| Hyper Dyne Side Arms (Japan, 861128) | sidearmsj.zip, sidearms.zip | sidearmsj.rom |
| Hyper Dyne Side Arms (US, 861128) | sidearmsur1.zip, sidearms.zip | sidearmsur1.rom |
| Hyper Dyne Side Arms (US, 861202) | sidearmsu.zip, sidearms.zip | sidearmsu.rom |
| Legendary Wings | lwings.zip | lwings.rom |
| Legendary Wings (Bootleg) | lwingsb.zip, lwings.zip | lwingsb.rom |
| Legendary Wings (US) | lwingsa.zip, lwings.zip | lwingsa.rom |
| Mach-9 (Bootleg Of Vulgus) | mach9.zip, vulgus.zip | mach9.rom |
| Mercenario (Bootleg Of Commando) | mercenario.zip, commando.zip | mercenario.rom |
| Pirate Ship Higemaru | higemaru.zip | higemaru.rom |
| Savage Bees | savgbees.zip, exedexes.zip | savgbees.rom |
| Section Z | sectionz.zip | sectionz.rom |
| Section Z (Japan, Rev. A) | sectionza.zip, sectionz.zip | sectionza.rom |
| Senjou No Ookami (Japan) | commandoj.zip, commando.zip | commandoj.rom |
| Space Invasion (Bootleg) | sinvasnb.zip, commando.zip | sinvasnb.rom |
| Space Invasion (Europe) | sinvasn.zip, commando.zip | sinvasn.rom |
| Supercharger 1942 | 1942h.zip, 1942.zip | 1942h.rom |
| Tatakai No Banka (Japan) | trojanj.zip, trojan.zip | trojanj.rom |
| Tatakai No Banka (Japan, Old Ver.) | trojanjo.zip, trojan.zip | trojanjo.rom |
| Trojan | trojan.zip | trojan.rom |
| Trojan (Bootleg) | trojanb.zip, trojan.zip | trojanb.rom |
| Trojan (Location Test) | trojanlt.zip, trojan.zip | trojanlt.rom |
| Trojan (Romstar, Set 1) | trojanr.zip, trojan.zip | trojanr.rom |
| Trojan (Romstar, Set 2) | trojanra.zip, trojan.zip | trojanra.rom |
| Trojan (US Set 2) | trojana.zip, trojan.zip | trojana.rom |
| Turtle Ship | turtship.zip | turtship.rom |
| Turtle Ship (Japan) | turtshipj.zip, turtship.zip | turtshipj.rom |
| Turtle Ship (Korea) | turtshipk.zip, turtship.zip | turtshipk.rom |
| Turtle Ship (Korea, 88 - 9) | turtshipkn.zip, turtship.zip | turtshipkn.rom |
| Turtle Ship (Korea, Older) | turtshipko.zip, turtship.zip | turtshipko.rom |
| Twin Falcons | twinfalc.zip | twinfalc.rom |
| Vulgus | vulgus.zip | vulgus.rom |
| Vulgus (Japan) | vulgusj.zip, vulgus.zip | vulgusj.rom |
| Vulgus (Set 2) | vulgusa.zip, vulgus.zip | vulgusa.rom |
| Whizz | whizz.zip, twinfalc.zip | whizz.rom |

## Credits

- Capcom Z80 arcade core and chip cores: **RodimusFVC** (support him on [Ko-fi](https://ko-fi.com/rodimusfvc)) ([Arcade-CapcomZ80_MiSTer](https://github.com/RodimusFVC/Arcade-CapcomZ80_MiSTer)). Released on Pocket with permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
