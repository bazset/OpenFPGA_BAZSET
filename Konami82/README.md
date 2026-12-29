<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#konami82"><img src="../docs/assets/arcade/konami82/marquee-color.jpg" alt="Konami 82 marquee" width="800"></a>

# Konami 82

**Early-80s Konami arcade boards - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami82/Konami82_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami82/BAZSET_Konami82_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Time Pilot, Gyruss, Track & Field, Green Beret, Yie Ar Kung-Fu, Circus Charlie and many more early-80s Konami-era boards in one Arcade Multi core. Owner-tested on Analogue Pocket. 86 selectable sets. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X / Y / L | Buttons 1 to 5, as each game uses them |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami82/Konami82_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_Konami82_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/konami82/common/`.
4. Open openFPGA > Arcade Multi > Konami 82 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.067 ns worst slack); not every set individually verified; Yie Ar Kung-Fu main set (Version J) and Tutankham II are not included yet; high scores are not saved; no DIP switch menu; Dock and players 2 to 4 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Bikkuri Card | bikkuric.zip | bikkuric.rom |
| Chance Kun | chkun.zip | chkun.rom |
| Circus Charlie (Centuri) | circuscc.zip, circusc.zip | circuscc.rom |
| Circus Charlie (Centuri, Earlier) | circusce.zip, circusc.zip | circusce.rom |
| Circus Charlie (Level Select, Set 2) | circusc2.zip, circusc.zip | circusc2.rom |
| Circus Charlie (Level Select, Set 3) | circusc3.zip, circusc.zip | circusc3.rom |
| Circus Charlie (No Level Select) | circusc4.zip, circusc.zip | circusc4.rom |
| Circus Charlie | circusc.zip | circusc.rom |
| Cotocoto Cottong | cottong.zip, locomotn.zip | cottong.rom |
| Finalizer - Super Transformation (Set 2) | finalizra.zip, finalizr.zip | finalizra.rom |
| Finalizer - Super Transformation | finalizr.zip | finalizr.rom |
| Green Beret (Konami) | gberet.zip | gberet.rom |
| Guttang Gottong (Sega License) | gutangtns.zip, locomotn.zip | gutangtns.rom |
| Guttang Gottong | gutangtn.zip, locomotn.zip | gutangtn.rom |
| Gyruss (Bootleg) | gyrussb.zip, gyruss.zip | gyrussb.rom |
| Gyruss (Centuri) | gyrussce.zip, gyruss.zip | gyrussce.rom |
| Gyruss | gyruss.zip | gyruss.rom |
| Hyper Olympic '84 | hpolym84.zip, hyperspt.zip | hpolym84.rom |
| Hyper Olympic (Bugfixed) | hyprolyma.zip, trackfld.zip | hyprolyma.rom |
| Hyper Olympic | hyprolym.zip, trackfld.zip | hyprolym.rom |
| Hyper Sports | hyperspt.zip | hyperspt.rom |
| Jackler (Bootleg Of Jungler) | jackler.zip, jungler.zip | jackler.rom |
| Jail Break (Bootleg) | jailbrekb.zip, jailbrek.zip | jailbrekb.rom |
| Jail Break | jailbrek.zip | jailbrek.rom |
| Jungler (Olympia) | junglero.zip, jungler.zip | junglero.rom |
| Jungler (Stern Electronics) | junglers.zip, jungler.zip | junglers.rom |
| Jungler | jungler.zip | jungler.rom |
| Juno First (Gottlieb) | junofrstg.zip, junofrst.zip | junofrstg.rom |
| Juno First | junofrst.zip | junofrst.rom |
| Kicker | kicker.zip | kicker.rom |
| Konami's Ping-Pong | pingpong.zip | pingpong.rom |
| Loco-Motion | locomotn.zip | locomotn.rom |
| Manhattan 24 Bunsyo (Japan) | manhatan.zip, jailbrek.zip | manhatan.rom |
| Mega Zone (Unknown Version 1) | megazonea.zip, megazone.zip | megazonea.rom |
| Mega Zone (Unknown Version 2) | megazoneb.zip, megazone.zip | megazoneb.rom |
| Mega Zone (Version H) | megazoneh.zip, megazone.zip | megazoneh.rom |
| Mega Zone (Version I) | megazonei.zip, megazone.zip | megazonei.rom |
| Mega Zone (Version J) | megazonej.zip, megazone.zip | megazonej.rom |
| Mega Zone | megazone.zip | megazone.rom |
| Mikie (High School Graffiti) | mikiehs.zip, mikie.zip | mikiehs.rom |
| Mikie | mikie.zip | mikie.rom |
| Mr. Goemon | mrgoemon.zip | mrgoemon.rom |
| Pandora's Palace | pandoras.zip | pandoras.rom |
| Pootan | pootan.zip, pooyan.zip | pootan.rom |
| Pooyan (Stern Electronics) | pooyans.zip, pooyan.zip | pooyans.rom |
| Pooyan | pooyan.zip | pooyan.rom |
| Power Surge | psurge.zip | psurge.rom |
| Reaktor | reaktor.zip | reaktor.rom |
| Road Fighter (Bootleg GX330 Conversion) | roadfh.zip, roadf.zip | roadfh.rom |
| Road Fighter (Set 2) | roadf2.zip, roadf.zip | roadf2.rom |
| Road Fighter (Set 3, Unencrypted) | roadfu.zip, roadf.zip | roadfu.rom |
| Road Fighter | roadf.zip | roadf.rom |
| Roc'n Rope (Kosuka) | rocnropek.zip, rocnrope.zip | rocnropek.rom |
| Roc'n Rope | rocnrope.zip | rocnrope.rom |
| Ropeman (Bootleg Of Roc'n Rope) | ropeman.zip, rocnrope.zip | ropeman.rom |
| Rush'n Attack (US) | rushatck.zip, gberet.zip | rushatck.rom |
| Savanna (Bootleg Of Jungler) | savanna.zip, jungler.zip | savanna.rom |
| Shao-Lin's Road (Set 1) | shaolins.zip, kicker.zip | shaolins.rom |
| Shao-Lin's Road (Set 2) | shaolinb.zip, kicker.zip | shaolinb.rom |
| Shin-Ip Sawon - Seok Dol-I (Korea) | mikiek.zip, mikie.zip | mikiek.rom |
| Shinnyuu Shain Tooru-Kun (Japan) | mikiej.zip, mikie.zip | mikiej.rom |
| Space Pilot (Set 1) | spaceplt.zip, timeplt.zip | spaceplt.rom |
| Space Pilot (Set 2) | spaceplta.zip, timeplt.zip | spaceplta.rom |
| Super Basketball (Version E, Encrypted) | sbaskete.zip, sbasketb.zip | sbaskete.rom |
| Super Basketball (Version G, Encrypted) | sbasketg.zip, sbasketb.zip | sbasketg.rom |
| Super Basketball (Version H, Unprotected) | sbasketh.zip, sbasketb.zip | sbasketh.rom |
| Super Basketball | sbasketb.zip | sbasketb.rom |
| Tactician (Set 2) | tactcian2.zip, tactcian.zip | tactcian2.rom |
| Tactician | tactcian.zip | tactcian.rom |
| Time Pilot '84 (Set 2) | tp84a.zip, tp84.zip | tp84a.rom |
| Time Pilot '84 (Set 3) | tp84b.zip, tp84.zip | tp84b.rom |
| Time Pilot '84 | tp84.zip | tp84.rom |
| Time Pilot (Atari) | timeplta.zip, timeplt.zip | timeplta.rom |
| Time Pilot (Centuri) | timepltc.zip, timeplt.zip | timepltc.rom |
| Time Pilot | timeplt.zip | timeplt.rom |
| Track & Field (Centuri) | trackfldc.zip, trackfld.zip | trackfldc.rom |
| Track & Field (Centuri, Unencrypted) | trackfldu.zip, trackfld.zip | trackfldu.rom |
| Track & Field (NZ Bootleg) | trackfldnz.zip, trackfld.zip | trackfldnz.rom |
| Track & Field | trackfld.zip | trackfld.rom |
| Tutankham (Bootleg) | tutankhmb.zip, tutankhm.zip | tutankhmb.rom |
| Tutankham (Stern Electronics) | tutankhms.zip, tutankhm.zip | tutankhms.rom |
| Tutankham | tutankhm.zip | tutankhm.rom |
| Venus (Bootleg Of Gyruss) | venus.zip, gyruss.zip | venus.rom |
| Yie Ar Kung-Fu (Bootleg GX361 Conversion) | yieartf.zip, yiear.zip | yieartf.rom |
| Yie Ar Kung-Fu (Version G) | yiearg.zip, yiear.zip | yiearg.rom |
| Yie Ar Kung-Fu (Version I) | yieari.zip, yiear.zip | yieari.rom |

## Credits

- Konami82 arcade core and chip cores: **RodimusFVC** ([Arcade-Konami82_MiSTer](https://github.com/RodimusFVC/Arcade-Konami82_MiSTer)). Released on Pocket with permission.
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
