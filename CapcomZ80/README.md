<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#capcomz80"><img src="../docs/assets/arcade/capcomz80/marquee-color.jpg" alt="Capcom Z80 marquee" width="800"></a>

# Capcom Z80

**Capcom 1942, Commando, Gun.Smoke, Legendary Wings, Black Tiger and more - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CapcomZ80/CapcomZ80_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CapcomZ80/BAZSET_CapcomZ80_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

1942, 1943, Commando, Gun.Smoke, Legendary Wings, Black Tiger, Side Arms and more of the Capcom Z80 boards in one Arcade Multi core. Owner-tested on Analogue Pocket. 85 selectable sets. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape. Gun.Smoke: Y, X and A shoot left, up and right.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 85 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1942"><img src="../docs/assets/references/capcom_z80/mame/1942.png" alt="1942 — original arcade gameplay screenshot" width="220"></a><br><b>1942</b><br><a href="https://data.spludlow.co.uk/mame/machine/1942">MAME set: 1942</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1942iti"><img src="../docs/assets/references/capcom_z80/mame/1942iti.png" alt="1942 (Bootleg On Vulgus Hardware) — original arcade gameplay screenshot" width="220"></a><br><b>1942 (Bootleg On Vulgus Hardware)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1942iti">MAME set: 1942iti</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1942b"><img src="../docs/assets/references/capcom_z80/mame/1942b.png" alt="1942 (First Version) — original arcade gameplay screenshot" width="220"></a><br><b>1942 (First Version)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1942b">MAME set: 1942b</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1942a"><img src="../docs/assets/references/capcom_z80/mame/1942a.png" alt="1942 (Revision A) — original arcade gameplay screenshot" width="220"></a><br><b>1942 (Revision A)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1942a">MAME set: 1942a</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1942abl"><img src="../docs/assets/references/capcom_z80/mame/1942abl.png" alt="1942 (Revision A, Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>1942 (Revision A, Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1942abl">MAME set: 1942abl</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1942p"><img src="../docs/assets/references/capcom_z80/mame/1942p.png" alt="1942 (Tecfri PCB, Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>1942 (Tecfri PCB, Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1942p">MAME set: 1942p</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1942w"><img src="../docs/assets/references/capcom_z80/mame/1942w.png" alt="1942 (Williams Electronics License) — original arcade gameplay screenshot" width="220"></a><br><b>1942 (Williams Electronics License)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1942w">MAME set: 1942w</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943kai"><img src="../docs/assets/references/capcom_z80/mame/1943kai.png" alt="1943 Kai- Midway Kaisen — original arcade gameplay screenshot" width="220"></a><br><b>1943 Kai- Midway Kaisen</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943kai">MAME set: 1943kai</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943b"><img src="../docs/assets/references/capcom_z80/mame/1943b.png" alt="1943- Battle Of Midway (Bootleg, Hack Of Japan Set) — original arcade gameplay screenshot" width="220"></a><br><b>1943- Battle Of Midway (Bootleg, Hack Of Japan Set)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943b">MAME set: 1943b</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943bj"><img src="../docs/assets/references/capcom_z80/mame/1943bj.png" alt="1943- Midway Kaisen (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>1943- Midway Kaisen (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943bj">MAME set: 1943bj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943ja"><img src="../docs/assets/references/capcom_z80/mame/1943ja.png" alt="1943- Midway Kaisen (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>1943- Midway Kaisen (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943ja">MAME set: 1943ja</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943jah"><img src="../docs/assets/references/capcom_z80/mame/1943jah.png" alt="1943- Midway Kaisen (Japan, No Protection Hack) — original arcade gameplay screenshot" width="220"></a><br><b>1943- Midway Kaisen (Japan, No Protection Hack)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943jah">MAME set: 1943jah</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943j"><img src="../docs/assets/references/capcom_z80/mame/1943j.png" alt="1943- Midway Kaisen (Japan, Rev B) — original arcade gameplay screenshot" width="220"></a><br><b>1943- Midway Kaisen (Japan, Rev B)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943j">MAME set: 1943j</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943"><img src="../docs/assets/references/capcom_z80/mame/1943.png" alt="1943- The Battle Of Midway — original arcade gameplay screenshot" width="220"></a><br><b>1943- The Battle Of Midway</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943">MAME set: 1943</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943ua"><img src="../docs/assets/references/capcom_z80/mame/1943ua.png" alt="1943- The Battle Of Midway (US) — original arcade gameplay screenshot" width="220"></a><br><b>1943- The Battle Of Midway (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943ua">MAME set: 1943ua</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943u"><img src="../docs/assets/references/capcom_z80/mame/1943u.png" alt="1943- The Battle Of Midway (US, Rev C) — original arcade gameplay screenshot" width="220"></a><br><b>1943- The Battle Of Midway (US, Rev C)</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943u">MAME set: 1943u</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1943mii"><img src="../docs/assets/references/capcom_z80/mame/1943mii.png" alt="1943- The Battle Of Midway Mark II — original arcade gameplay screenshot" width="220"></a><br><b>1943- The Battle Of Midway Mark II</b><br><a href="https://data.spludlow.co.uk/mame/machine/1943mii">MAME set: 1943mii</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lwingsja"><img src="../docs/assets/references/capcom_z80/mame/lwingsja.png" alt="Ares No Tsubasa (Japan, Rev. A) — original arcade gameplay screenshot" width="220"></a><br><b>Ares No Tsubasa (Japan, Rev. A)</b><br><a href="https://data.spludlow.co.uk/mame/machine/lwingsja">MAME set: lwingsja</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lwingsj"><img src="../docs/assets/references/capcom_z80/mame/lwingsj.png" alt="Ares No Tsubasa (Japan, Rev. B) — original arcade gameplay screenshot" width="220"></a><br><b>Ares No Tsubasa (Japan, Rev. B)</b><br><a href="https://data.spludlow.co.uk/mame/machine/lwingsj">MAME set: lwingsj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/avengers"><img src="../docs/assets/references/capcom_z80/mame/avengers.png" alt="Avengers — original arcade gameplay screenshot" width="220"></a><br><b>Avengers</b><br><a href="https://data.spludlow.co.uk/mame/machine/avengers">MAME set: avengers</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/avengersc"><img src="../docs/assets/references/capcom_z80/mame/avengersc.png" alt="Avengers (US) — original arcade gameplay screenshot" width="220"></a><br><b>Avengers (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/avengersc">MAME set: avengersc</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/avengersb"><img src="../docs/assets/references/capcom_z80/mame/avengersb.png" alt="Avengers (US, Rev. A) — original arcade gameplay screenshot" width="220"></a><br><b>Avengers (US, Rev. A)</b><br><a href="https://data.spludlow.co.uk/mame/machine/avengersb">MAME set: avengersb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/avengersa"><img src="../docs/assets/references/capcom_z80/mame/avengersa.png" alt="Avengers (US, Rev. C) — original arcade gameplay screenshot" width="220"></a><br><b>Avengers (US, Rev. C)</b><br><a href="https://data.spludlow.co.uk/mame/machine/avengersa">MAME set: avengersa</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blkdrgonb"><img src="../docs/assets/references/capcom_z80/mame/blkdrgonb.png" alt="Black Dragon (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Black Dragon (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blkdrgonb">MAME set: blkdrgonb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blkdrgon"><img src="../docs/assets/references/capcom_z80/mame/blkdrgon.png" alt="Black Dragon (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Black Dragon (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blkdrgon">MAME set: blkdrgon</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blktiger"><img src="../docs/assets/references/capcom_z80/mame/blktiger.png" alt="Black Tiger — original arcade gameplay screenshot" width="220"></a><br><b>Black Tiger</b><br><a href="https://data.spludlow.co.uk/mame/machine/blktiger">MAME set: blktiger</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blktigerb1"><img src="../docs/assets/references/capcom_z80/mame/blktigerb1.png" alt="Black Tiger (Bootleg Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Black Tiger (Bootleg Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blktigerb1">MAME set: blktigerb1</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blktigerb2"><img src="../docs/assets/references/capcom_z80/mame/blktigerb2.png" alt="Black Tiger (Bootleg Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Black Tiger (Bootleg Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blktigerb2">MAME set: blktigerb2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blktigera"><img src="../docs/assets/references/capcom_z80/mame/blktigera.png" alt="Black Tiger (US, Older) — original arcade gameplay screenshot" width="220"></a><br><b>Black Tiger (US, Older)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blktigera">MAME set: blktigera</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blktigerb3"><img src="../docs/assets/references/capcom_z80/mame/blktigerb3.png" alt="Black Tiger - Black Dragon (Mixed Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Black Tiger - Black Dragon (Mixed Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blktigerb3">MAME set: blktigerb3</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/commando"><img src="../docs/assets/references/capcom_z80/mame/commando.png" alt="Commando — original arcade gameplay screenshot" width="220"></a><br><b>Commando</b><br><a href="https://data.spludlow.co.uk/mame/machine/commando">MAME set: commando</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/commandob"><img src="../docs/assets/references/capcom_z80/mame/commandob.png" alt="Commando (Bootleg Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Commando (Bootleg Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/commandob">MAME set: commandob</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/commandob2"><img src="../docs/assets/references/capcom_z80/mame/commandob2.png" alt="Commando (Bootleg Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Commando (Bootleg Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/commandob2">MAME set: commandob2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/commandob3"><img src="../docs/assets/references/capcom_z80/mame/commandob3.png" alt="Commando (Bootleg Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Commando (Bootleg Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/commandob3">MAME set: commandob3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/commandou"><img src="../docs/assets/references/capcom_z80/mame/commandou.png" alt="Commando (US Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Commando (US Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/commandou">MAME set: commandou</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/commandou2"><img src="../docs/assets/references/capcom_z80/mame/commandou2.png" alt="Commando (US Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Commando (US Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/commandou2">MAME set: commandou2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dyger"><img src="../docs/assets/references/capcom_z80/mame/dyger.png" alt="Dyger — original arcade gameplay screenshot" width="220"></a><br><b>Dyger</b><br><a href="https://data.spludlow.co.uk/mame/machine/dyger">MAME set: dyger</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dygera"><img src="../docs/assets/references/capcom_z80/mame/dygera.png" alt="Dyger (Korea, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Dyger (Korea, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dygera">MAME set: dygera</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/exedexes"><img src="../docs/assets/references/capcom_z80/mame/exedexes.png" alt="Exed Exes — original arcade gameplay screenshot" width="220"></a><br><b>Exed Exes</b><br><a href="https://data.spludlow.co.uk/mame/machine/exedexes">MAME set: exedexes</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/fball"><img src="../docs/assets/references/capcom_z80/mame/fball.png" alt="Fire Ball — original arcade gameplay screenshot" width="220"></a><br><b>Fire Ball</b><br><a href="https://data.spludlow.co.uk/mame/machine/fball">MAME set: fball</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gunsmoke"><img src="../docs/assets/references/capcom_z80/mame/gunsmoke.png" alt="Gun.Smoke — original arcade gameplay screenshot" width="220"></a><br><b>Gun.Smoke</b><br><a href="https://data.spludlow.co.uk/mame/machine/gunsmoke">MAME set: gunsmoke</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeg"><img src="../docs/assets/references/capcom_z80/mame/gunsmokeg.png" alt="Gun.Smoke (Germany, 1985-11-15, Censored) — original arcade gameplay screenshot" width="220"></a><br><b>Gun.Smoke (Germany, 1985-11-15, Censored)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeg">MAME set: gunsmokeg</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gunsmokej"><img src="../docs/assets/references/capcom_z80/mame/gunsmokej.png" alt="Gun.Smoke (Japan, 1985-11-15) — original arcade gameplay screenshot" width="220"></a><br><b>Gun.Smoke (Japan, 1985-11-15)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gunsmokej">MAME set: gunsmokej</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeub"><img src="../docs/assets/references/capcom_z80/mame/gunsmokeub.png" alt="Gun.Smoke (USA And Canada, 1985-11-15, Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Gun.Smoke (USA And Canada, 1985-11-15, Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeub">MAME set: gunsmokeub</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeuc"><img src="../docs/assets/references/capcom_z80/mame/gunsmokeuc.png" alt="Gun.Smoke (USA And Canada, 1985-11-15, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Gun.Smoke (USA And Canada, 1985-11-15, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeuc">MAME set: gunsmokeuc</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeua"><img src="../docs/assets/references/capcom_z80/mame/gunsmokeua.png" alt="Gun.Smoke (USA And Canada, 1986-01-20) — original arcade gameplay screenshot" width="220"></a><br><b>Gun.Smoke (USA And Canada, 1986-01-20)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeua">MAME set: gunsmokeua</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeu"><img src="../docs/assets/references/capcom_z80/mame/gunsmokeu.png" alt="Gun.Smoke (USA And Canada, 1986-04-08) — original arcade gameplay screenshot" width="220"></a><br><b>Gun.Smoke (USA And Canada, 1986-04-08)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeu">MAME set: gunsmokeu</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeb"><img src="../docs/assets/references/capcom_z80/mame/gunsmokeb.png" alt="Gun.Smoke (World, 1985-11-15) (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Gun.Smoke (World, 1985-11-15) (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gunsmokeb">MAME set: gunsmokeb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/buraikenb"><img src="../docs/assets/references/capcom_z80/mame/buraikenb.png" alt="Hissatsu Buraiken (Japan, Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Hissatsu Buraiken (Japan, Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/buraikenb">MAME set: buraikenb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/buraiken"><img src="../docs/assets/references/capcom_z80/mame/buraiken.png" alt="Hissatsu Buraiken (Japan, Rev. A) — original arcade gameplay screenshot" width="220"></a><br><b>Hissatsu Buraiken (Japan, Rev. A)</b><br><a href="https://data.spludlow.co.uk/mame/machine/buraiken">MAME set: buraiken</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sidearms"><img src="../docs/assets/references/capcom_z80/mame/sidearms.png" alt="Hyper Dyne Side Arms — original arcade gameplay screenshot" width="220"></a><br><b>Hyper Dyne Side Arms</b><br><a href="https://data.spludlow.co.uk/mame/machine/sidearms">MAME set: sidearms</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sidearmsj"><img src="../docs/assets/references/capcom_z80/mame/sidearmsj.png" alt="Hyper Dyne Side Arms (Japan, 861128) — original arcade gameplay screenshot" width="220"></a><br><b>Hyper Dyne Side Arms (Japan, 861128)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sidearmsj">MAME set: sidearmsj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sidearmsur1"><img src="../docs/assets/references/capcom_z80/mame/sidearmsur1.png" alt="Hyper Dyne Side Arms (US, 861128) — original arcade gameplay screenshot" width="220"></a><br><b>Hyper Dyne Side Arms (US, 861128)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sidearmsur1">MAME set: sidearmsur1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sidearmsu"><img src="../docs/assets/references/capcom_z80/mame/sidearmsu.png" alt="Hyper Dyne Side Arms (US, 861202) — original arcade gameplay screenshot" width="220"></a><br><b>Hyper Dyne Side Arms (US, 861202)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sidearmsu">MAME set: sidearmsu</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lwings"><img src="../docs/assets/references/capcom_z80/mame/lwings.png" alt="Legendary Wings — original arcade gameplay screenshot" width="220"></a><br><b>Legendary Wings</b><br><a href="https://data.spludlow.co.uk/mame/machine/lwings">MAME set: lwings</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lwingsb"><img src="../docs/assets/references/capcom_z80/mame/lwingsb.png" alt="Legendary Wings (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Legendary Wings (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/lwingsb">MAME set: lwingsb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lwingsa"><img src="../docs/assets/references/capcom_z80/mame/lwingsa.png" alt="Legendary Wings (US) — original arcade gameplay screenshot" width="220"></a><br><b>Legendary Wings (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/lwingsa">MAME set: lwingsa</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mach9"><img src="../docs/assets/references/capcom_z80/mame/mach9.png" alt="Mach-9 (Bootleg Of Vulgus) — original arcade gameplay screenshot" width="220"></a><br><b>Mach-9 (Bootleg Of Vulgus)</b><br><a href="https://data.spludlow.co.uk/mame/machine/mach9">MAME set: mach9</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mercenario"><img src="../docs/assets/references/capcom_z80/mame/mercenario.png" alt="Mercenario (Bootleg Of Commando) — original arcade gameplay screenshot" width="220"></a><br><b>Mercenario (Bootleg Of Commando)</b><br><a href="https://data.spludlow.co.uk/mame/machine/mercenario">MAME set: mercenario</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/higemaru"><img src="../docs/assets/references/capcom_z80/mame/higemaru.png" alt="Pirate Ship Higemaru — original arcade gameplay screenshot" width="220"></a><br><b>Pirate Ship Higemaru</b><br><a href="https://data.spludlow.co.uk/mame/machine/higemaru">MAME set: higemaru</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/savgbees"><img src="../docs/assets/references/capcom_z80/mame/savgbees.png" alt="Savage Bees — original arcade gameplay screenshot" width="220"></a><br><b>Savage Bees</b><br><a href="https://data.spludlow.co.uk/mame/machine/savgbees">MAME set: savgbees</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sectionz"><img src="../docs/assets/references/capcom_z80/mame/sectionz.png" alt="Section Z — original arcade gameplay screenshot" width="220"></a><br><b>Section Z</b><br><a href="https://data.spludlow.co.uk/mame/machine/sectionz">MAME set: sectionz</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sectionza"><img src="../docs/assets/references/capcom_z80/mame/sectionza.png" alt="Section Z (Japan, Rev. A) — original arcade gameplay screenshot" width="220"></a><br><b>Section Z (Japan, Rev. A)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sectionza">MAME set: sectionza</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/commandoj"><img src="../docs/assets/references/capcom_z80/mame/commandoj.png" alt="Senjou No Ookami (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Senjou No Ookami (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/commandoj">MAME set: commandoj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sinvasnb"><img src="../docs/assets/references/capcom_z80/mame/sinvasnb.png" alt="Space Invasion (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Space Invasion (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sinvasnb">MAME set: sinvasnb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sinvasn"><img src="../docs/assets/references/capcom_z80/mame/sinvasn.png" alt="Space Invasion (Europe) — original arcade gameplay screenshot" width="220"></a><br><b>Space Invasion (Europe)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sinvasn">MAME set: sinvasn</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/1942h"><img src="../docs/assets/references/capcom_z80/mame/1942h.png" alt="Supercharger 1942 — original arcade gameplay screenshot" width="220"></a><br><b>Supercharger 1942</b><br><a href="https://data.spludlow.co.uk/mame/machine/1942h">MAME set: 1942h</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trojanj"><img src="../docs/assets/references/capcom_z80/mame/trojanj.png" alt="Tatakai No Banka (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Tatakai No Banka (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trojanj">MAME set: trojanj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trojanjo"><img src="../docs/assets/references/capcom_z80/mame/trojanjo.png" alt="Tatakai No Banka (Japan, Old Ver.) — original arcade gameplay screenshot" width="220"></a><br><b>Tatakai No Banka (Japan, Old Ver.)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trojanjo">MAME set: trojanjo</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trojan"><img src="../docs/assets/references/capcom_z80/mame/trojan.png" alt="Trojan — original arcade gameplay screenshot" width="220"></a><br><b>Trojan</b><br><a href="https://data.spludlow.co.uk/mame/machine/trojan">MAME set: trojan</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trojanb"><img src="../docs/assets/references/capcom_z80/mame/trojanb.png" alt="Trojan (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Trojan (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trojanb">MAME set: trojanb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trojanlt"><img src="../docs/assets/references/capcom_z80/mame/trojanlt.png" alt="Trojan (Location Test) — original arcade gameplay screenshot" width="220"></a><br><b>Trojan (Location Test)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trojanlt">MAME set: trojanlt</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trojanr"><img src="../docs/assets/references/capcom_z80/mame/trojanr.png" alt="Trojan (Romstar, Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Trojan (Romstar, Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trojanr">MAME set: trojanr</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trojanra"><img src="../docs/assets/references/capcom_z80/mame/trojanra.png" alt="Trojan (Romstar, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Trojan (Romstar, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trojanra">MAME set: trojanra</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trojana"><img src="../docs/assets/references/capcom_z80/mame/trojana.png" alt="Trojan (US Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Trojan (US Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trojana">MAME set: trojana</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/turtship"><img src="../docs/assets/references/capcom_z80/mame/turtship.png" alt="Turtle Ship — original arcade gameplay screenshot" width="220"></a><br><b>Turtle Ship</b><br><a href="https://data.spludlow.co.uk/mame/machine/turtship">MAME set: turtship</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/turtshipj"><img src="../docs/assets/references/capcom_z80/mame/turtshipj.png" alt="Turtle Ship (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Turtle Ship (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/turtshipj">MAME set: turtshipj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/turtshipk"><img src="../docs/assets/references/capcom_z80/mame/turtshipk.png" alt="Turtle Ship (Korea) — original arcade gameplay screenshot" width="220"></a><br><b>Turtle Ship (Korea)</b><br><a href="https://data.spludlow.co.uk/mame/machine/turtshipk">MAME set: turtshipk</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/turtshipkn"><img src="../docs/assets/references/capcom_z80/mame/turtshipkn.png" alt="Turtle Ship (Korea, 88 - 9) — original arcade gameplay screenshot" width="220"></a><br><b>Turtle Ship (Korea, 88 - 9)</b><br><a href="https://data.spludlow.co.uk/mame/machine/turtshipkn">MAME set: turtshipkn</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/turtshipko"><img src="../docs/assets/references/capcom_z80/mame/turtshipko.png" alt="Turtle Ship (Korea, Older) — original arcade gameplay screenshot" width="220"></a><br><b>Turtle Ship (Korea, Older)</b><br><a href="https://data.spludlow.co.uk/mame/machine/turtshipko">MAME set: turtshipko</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twinfalc"><img src="../docs/assets/references/capcom_z80/mame/twinfalc.png" alt="Twin Falcons — original arcade gameplay screenshot" width="220"></a><br><b>Twin Falcons</b><br><a href="https://data.spludlow.co.uk/mame/machine/twinfalc">MAME set: twinfalc</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vulgus"><img src="../docs/assets/references/capcom_z80/mame/vulgus.png" alt="Vulgus — original arcade gameplay screenshot" width="220"></a><br><b>Vulgus</b><br><a href="https://data.spludlow.co.uk/mame/machine/vulgus">MAME set: vulgus</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vulgusj"><img src="../docs/assets/references/capcom_z80/mame/vulgusj.png" alt="Vulgus (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Vulgus (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vulgusj">MAME set: vulgusj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vulgusa"><img src="../docs/assets/references/capcom_z80/mame/vulgusa.png" alt="Vulgus (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Vulgus (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vulgusa">MAME set: vulgusa</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/whizz"><img src="../docs/assets/references/capcom_z80/mame/whizz.png" alt="Whizz — original arcade gameplay screenshot" width="220"></a><br><b>Whizz</b><br><a href="https://data.spludlow.co.uk/mame/machine/whizz">MAME set: whizz</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- 1942 (1984) was the first game in Capcom's 194X series, and the first Capcom designed with Western players in mind. ([source](https://en.wikipedia.org/wiki/1942_(video_game)))
- Gun.Smoke (1985) swaps warplanes and soldiers for a Wild West bounty hunter. It was designed by Yoshiki Okamoto, who later produced Street Fighter II. ([source](https://www.hardcoregaming101.net/gun-smoke/))
- 1943: The Battle of Midway followed 1942, again with Okamoto behind it. ([source](https://en.wikipedia.org/wiki/1943:_The_Battle_of_Midway))

<a name="play-tips"></a>

## Playing tips

- In the 194X games, save your loop for the moment bullets close in.
- In Gun.Smoke, break barrels to find power-ups.
- In Commando, keep a few grenades for enemies behind cover.

## The hardware

Capcom's mid-1980s Z80 arcade boards.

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
