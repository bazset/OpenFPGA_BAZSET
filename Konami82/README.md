<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#konami82"><img src="../docs/assets/arcade/konami82/marquee-color.jpg" alt="Konami 82 marquee" width="800"></a>

# Konami 82

**Early-80s Konami arcade boards - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami82/Konami82_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami82/BAZSET_Konami82_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Time Pilot, Gyruss, Track & Field, Green Beret, Yie Ar Kung-Fu, Circus Charlie and many more early-80s Konami-era boards in one Arcade Multi core. Owner-tested on Analogue Pocket. 86 selectable sets. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 84 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bikkuric"><img src="../docs/assets/references/konami82/mame/bikkuric.png" alt="Bikkuri Card — original arcade gameplay screenshot" width="220"></a><br><b>Bikkuri Card</b><br><a href="https://data.spludlow.co.uk/mame/machine/bikkuric">MAME set: bikkuric</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/chkun"><img src="../docs/assets/references/konami82/mame/chkun.png" alt="Chance Kun — original arcade gameplay screenshot" width="220"></a><br><b>Chance Kun</b><br><a href="https://data.spludlow.co.uk/mame/machine/chkun">MAME set: chkun</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/circusc"><img src="../docs/assets/references/konami82/mame/circusc.png" alt="Circus Charlie — original arcade gameplay screenshot" width="220"></a><br><b>Circus Charlie</b><br><a href="https://data.spludlow.co.uk/mame/machine/circusc">MAME set: circusc</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/circuscc"><img src="../docs/assets/references/konami82/mame/circuscc.png" alt="Circus Charlie (Centuri) — original arcade gameplay screenshot" width="220"></a><br><b>Circus Charlie (Centuri)</b><br><a href="https://data.spludlow.co.uk/mame/machine/circuscc">MAME set: circuscc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/circusce"><img src="../docs/assets/references/konami82/mame/circusce.png" alt="Circus Charlie (Centuri, Earlier) — original arcade gameplay screenshot" width="220"></a><br><b>Circus Charlie (Centuri, Earlier)</b><br><a href="https://data.spludlow.co.uk/mame/machine/circusce">MAME set: circusce</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/circusc2"><img src="../docs/assets/references/konami82/mame/circusc2.png" alt="Circus Charlie (Level Select, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Circus Charlie (Level Select, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/circusc2">MAME set: circusc2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/circusc3"><img src="../docs/assets/references/konami82/mame/circusc3.png" alt="Circus Charlie (Level Select, Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Circus Charlie (Level Select, Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/circusc3">MAME set: circusc3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/circusc4"><img src="../docs/assets/references/konami82/mame/circusc4.png" alt="Circus Charlie (No Level Select) — original arcade gameplay screenshot" width="220"></a><br><b>Circus Charlie (No Level Select)</b><br><a href="https://data.spludlow.co.uk/mame/machine/circusc4">MAME set: circusc4</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/cottong"><img src="../docs/assets/references/konami82/mame/cottong.png" alt="Cotocoto Cottong — original arcade gameplay screenshot" width="220"></a><br><b>Cotocoto Cottong</b><br><a href="https://data.spludlow.co.uk/mame/machine/cottong">MAME set: cottong</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/finalizr"><img src="../docs/assets/references/konami82/mame/finalizr.png" alt="Finalizer - Super Transformation — original arcade gameplay screenshot" width="220"></a><br><b>Finalizer - Super Transformation</b><br><a href="https://data.spludlow.co.uk/mame/machine/finalizr">MAME set: finalizr</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/finalizra"><img src="../docs/assets/references/konami82/mame/finalizra.png" alt="Finalizer - Super Transformation (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Finalizer - Super Transformation (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/finalizra">MAME set: finalizra</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gberet"><img src="../docs/assets/references/konami82/mame/gberet.png" alt="Green Beret (Konami) — original arcade gameplay screenshot" width="220"></a><br><b>Green Beret (Konami)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gberet">MAME set: gberet</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gutangtn"><img src="../docs/assets/references/konami82/mame/gutangtn.png" alt="Guttang Gottong — original arcade gameplay screenshot" width="220"></a><br><b>Guttang Gottong</b><br><a href="https://data.spludlow.co.uk/mame/machine/gutangtn">MAME set: gutangtn</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gutangtns"><img src="../docs/assets/references/konami82/mame/gutangtns.png" alt="Guttang Gottong (Sega License) — original arcade gameplay screenshot" width="220"></a><br><b>Guttang Gottong (Sega License)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gutangtns">MAME set: gutangtns</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gyruss"><img src="../docs/assets/references/konami82/mame/gyruss.png" alt="Gyruss — original arcade gameplay screenshot" width="220"></a><br><b>Gyruss</b><br><a href="https://data.spludlow.co.uk/mame/machine/gyruss">MAME set: gyruss</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gyrussb"><img src="../docs/assets/references/konami82/mame/gyrussb.png" alt="Gyruss (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Gyruss (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gyrussb">MAME set: gyrussb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gyrussce"><img src="../docs/assets/references/konami82/mame/gyrussce.png" alt="Gyruss (Centuri) — original arcade gameplay screenshot" width="220"></a><br><b>Gyruss (Centuri)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gyrussce">MAME set: gyrussce</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hyprolym"><img src="../docs/assets/references/konami82/mame/hyprolym.png" alt="Hyper Olympic — original arcade gameplay screenshot" width="220"></a><br><b>Hyper Olympic</b><br><a href="https://data.spludlow.co.uk/mame/machine/hyprolym">MAME set: hyprolym</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hpolym84"><img src="../docs/assets/references/konami82/mame/hpolym84.png" alt="Hyper Olympic &#x27;84 — original arcade gameplay screenshot" width="220"></a><br><b>Hyper Olympic &#x27;84</b><br><a href="https://data.spludlow.co.uk/mame/machine/hpolym84">MAME set: hpolym84</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hyprolyma"><img src="../docs/assets/references/konami82/mame/hyprolyma.png" alt="Hyper Olympic (Bugfixed) — original arcade gameplay screenshot" width="220"></a><br><b>Hyper Olympic (Bugfixed)</b><br><a href="https://data.spludlow.co.uk/mame/machine/hyprolyma">MAME set: hyprolyma</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hyperspt"><img src="../docs/assets/references/konami82/mame/hyperspt.png" alt="Hyper Sports — original arcade gameplay screenshot" width="220"></a><br><b>Hyper Sports</b><br><a href="https://data.spludlow.co.uk/mame/machine/hyperspt">MAME set: hyperspt</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/jackler"><img src="../docs/assets/references/konami82/mame/jackler.png" alt="Jackler (Bootleg Of Jungler) — original arcade gameplay screenshot" width="220"></a><br><b>Jackler (Bootleg Of Jungler)</b><br><a href="https://data.spludlow.co.uk/mame/machine/jackler">MAME set: jackler</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/jailbrek"><img src="../docs/assets/references/konami82/mame/jailbrek.png" alt="Jail Break — original arcade gameplay screenshot" width="220"></a><br><b>Jail Break</b><br><a href="https://data.spludlow.co.uk/mame/machine/jailbrek">MAME set: jailbrek</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/jailbrekb"><img src="../docs/assets/references/konami82/mame/jailbrekb.png" alt="Jail Break (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Jail Break (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/jailbrekb">MAME set: jailbrekb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/jungler"><img src="../docs/assets/references/konami82/mame/jungler.png" alt="Jungler — original arcade gameplay screenshot" width="220"></a><br><b>Jungler</b><br><a href="https://data.spludlow.co.uk/mame/machine/jungler">MAME set: jungler</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/junglero"><img src="../docs/assets/references/konami82/mame/junglero.png" alt="Jungler (Olympia) — original arcade gameplay screenshot" width="220"></a><br><b>Jungler (Olympia)</b><br><a href="https://data.spludlow.co.uk/mame/machine/junglero">MAME set: junglero</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/junglers"><img src="../docs/assets/references/konami82/mame/junglers.png" alt="Jungler (Stern Electronics) — original arcade gameplay screenshot" width="220"></a><br><b>Jungler (Stern Electronics)</b><br><a href="https://data.spludlow.co.uk/mame/machine/junglers">MAME set: junglers</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/junofrst"><img src="../docs/assets/references/konami82/mame/junofrst.png" alt="Juno First — original arcade gameplay screenshot" width="220"></a><br><b>Juno First</b><br><a href="https://data.spludlow.co.uk/mame/machine/junofrst">MAME set: junofrst</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/junofrstg"><img src="../docs/assets/references/konami82/mame/junofrstg.png" alt="Juno First (Gottlieb) — original arcade gameplay screenshot" width="220"></a><br><b>Juno First (Gottlieb)</b><br><a href="https://data.spludlow.co.uk/mame/machine/junofrstg">MAME set: junofrstg</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/kicker"><img src="../docs/assets/references/konami82/mame/kicker.png" alt="Kicker — original arcade gameplay screenshot" width="220"></a><br><b>Kicker</b><br><a href="https://data.spludlow.co.uk/mame/machine/kicker">MAME set: kicker</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pingpong"><img src="../docs/assets/references/konami82/mame/pingpong.png" alt="Konami&#x27;s Ping-Pong — original arcade gameplay screenshot" width="220"></a><br><b>Konami&#x27;s Ping-Pong</b><br><a href="https://data.spludlow.co.uk/mame/machine/pingpong">MAME set: pingpong</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/locomotn"><img src="../docs/assets/references/konami82/mame/locomotn.png" alt="Loco-Motion — original arcade gameplay screenshot" width="220"></a><br><b>Loco-Motion</b><br><a href="https://data.spludlow.co.uk/mame/machine/locomotn">MAME set: locomotn</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/manhatan"><img src="../docs/assets/references/konami82/mame/manhatan.png" alt="Manhattan 24 Bunsyo (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Manhattan 24 Bunsyo (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/manhatan">MAME set: manhatan</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/megazone"><img src="../docs/assets/references/konami82/mame/megazone.png" alt="Mega Zone — original arcade gameplay screenshot" width="220"></a><br><b>Mega Zone</b><br><a href="https://data.spludlow.co.uk/mame/machine/megazone">MAME set: megazone</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/megazonea"><img src="../docs/assets/references/konami82/mame/megazonea.png" alt="Mega Zone (Unknown Version 1) — original arcade gameplay screenshot" width="220"></a><br><b>Mega Zone (Unknown Version 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/megazonea">MAME set: megazonea</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/megazoneb"><img src="../docs/assets/references/konami82/mame/megazoneb.png" alt="Mega Zone (Unknown Version 2) — original arcade gameplay screenshot" width="220"></a><br><b>Mega Zone (Unknown Version 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/megazoneb">MAME set: megazoneb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/megazoneh"><img src="../docs/assets/references/konami82/mame/megazoneh.png" alt="Mega Zone (Version H) — original arcade gameplay screenshot" width="220"></a><br><b>Mega Zone (Version H)</b><br><a href="https://data.spludlow.co.uk/mame/machine/megazoneh">MAME set: megazoneh</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/megazonei"><img src="../docs/assets/references/konami82/mame/megazonei.png" alt="Mega Zone (Version I) — original arcade gameplay screenshot" width="220"></a><br><b>Mega Zone (Version I)</b><br><a href="https://data.spludlow.co.uk/mame/machine/megazonei">MAME set: megazonei</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/megazonej"><img src="../docs/assets/references/konami82/mame/megazonej.png" alt="Mega Zone (Version J) — original arcade gameplay screenshot" width="220"></a><br><b>Mega Zone (Version J)</b><br><a href="https://data.spludlow.co.uk/mame/machine/megazonej">MAME set: megazonej</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mikie"><img src="../docs/assets/references/konami82/mame/mikie.png" alt="Mikie — original arcade gameplay screenshot" width="220"></a><br><b>Mikie</b><br><a href="https://data.spludlow.co.uk/mame/machine/mikie">MAME set: mikie</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mikiehs"><img src="../docs/assets/references/konami82/mame/mikiehs.png" alt="Mikie (High School Graffiti) — original arcade gameplay screenshot" width="220"></a><br><b>Mikie (High School Graffiti)</b><br><a href="https://data.spludlow.co.uk/mame/machine/mikiehs">MAME set: mikiehs</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mrgoemon"><img src="../docs/assets/references/konami82/mame/mrgoemon.png" alt="Mr. Goemon — original arcade gameplay screenshot" width="220"></a><br><b>Mr. Goemon</b><br><a href="https://data.spludlow.co.uk/mame/machine/mrgoemon">MAME set: mrgoemon</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pandoras"><img src="../docs/assets/references/konami82/mame/pandoras.png" alt="Pandora&#x27;s Palace — original arcade gameplay screenshot" width="220"></a><br><b>Pandora&#x27;s Palace</b><br><a href="https://data.spludlow.co.uk/mame/machine/pandoras">MAME set: pandoras</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pootan"><img src="../docs/assets/references/konami82/mame/pootan.png" alt="Pootan — original arcade gameplay screenshot" width="220"></a><br><b>Pootan</b><br><a href="https://data.spludlow.co.uk/mame/machine/pootan">MAME set: pootan</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pooyan"><img src="../docs/assets/references/konami82/mame/pooyan.png" alt="Pooyan — original arcade gameplay screenshot" width="220"></a><br><b>Pooyan</b><br><a href="https://data.spludlow.co.uk/mame/machine/pooyan">MAME set: pooyan</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pooyans"><img src="../docs/assets/references/konami82/mame/pooyans.png" alt="Pooyan (Stern Electronics) — original arcade gameplay screenshot" width="220"></a><br><b>Pooyan (Stern Electronics)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pooyans">MAME set: pooyans</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/psurge"><img src="../docs/assets/references/konami82/mame/psurge.png" alt="Power Surge — original arcade gameplay screenshot" width="220"></a><br><b>Power Surge</b><br><a href="https://data.spludlow.co.uk/mame/machine/psurge">MAME set: psurge</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/reaktor"><img src="../docs/assets/references/konami82/mame/reaktor.png" alt="Reaktor — original arcade gameplay screenshot" width="220"></a><br><b>Reaktor</b><br><a href="https://data.spludlow.co.uk/mame/machine/reaktor">MAME set: reaktor</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadf"><img src="../docs/assets/references/konami82/mame/roadf.png" alt="Road Fighter — original arcade gameplay screenshot" width="220"></a><br><b>Road Fighter</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadf">MAME set: roadf</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadfh"><img src="../docs/assets/references/konami82/mame/roadfh.png" alt="Road Fighter (Bootleg GX330 Conversion) — original arcade gameplay screenshot" width="220"></a><br><b>Road Fighter (Bootleg GX330 Conversion)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadfh">MAME set: roadfh</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadf2"><img src="../docs/assets/references/konami82/mame/roadf2.png" alt="Road Fighter (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Road Fighter (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadf2">MAME set: roadf2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadfu"><img src="../docs/assets/references/konami82/mame/roadfu.png" alt="Road Fighter (Set 3, Unencrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Road Fighter (Set 3, Unencrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadfu">MAME set: roadfu</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rocnrope"><img src="../docs/assets/references/konami82/mame/rocnrope.png" alt="Roc&#x27;n Rope — original arcade gameplay screenshot" width="220"></a><br><b>Roc&#x27;n Rope</b><br><a href="https://data.spludlow.co.uk/mame/machine/rocnrope">MAME set: rocnrope</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rocnropek"><img src="../docs/assets/references/konami82/mame/rocnropek.png" alt="Roc&#x27;n Rope (Kosuka) — original arcade gameplay screenshot" width="220"></a><br><b>Roc&#x27;n Rope (Kosuka)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rocnropek">MAME set: rocnropek</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ropeman"><img src="../docs/assets/references/konami82/mame/ropeman.png" alt="Ropeman (Bootleg Of Roc&#x27;n Rope) — original arcade gameplay screenshot" width="220"></a><br><b>Ropeman (Bootleg Of Roc&#x27;n Rope)</b><br><a href="https://data.spludlow.co.uk/mame/machine/ropeman">MAME set: ropeman</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rushatck"><img src="../docs/assets/references/konami82/mame/rushatck.png" alt="Rush&#x27;n Attack (US) — original arcade gameplay screenshot" width="220"></a><br><b>Rush&#x27;n Attack (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rushatck">MAME set: rushatck</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/savanna"><img src="../docs/assets/references/konami82/mame/savanna.png" alt="Savanna (Bootleg Of Jungler) — original arcade gameplay screenshot" width="220"></a><br><b>Savanna (Bootleg Of Jungler)</b><br><a href="https://data.spludlow.co.uk/mame/machine/savanna">MAME set: savanna</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/shaolins"><img src="../docs/assets/references/konami82/mame/shaolins.png" alt="Shao-Lin&#x27;s Road (Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Shao-Lin&#x27;s Road (Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/shaolins">MAME set: shaolins</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/shaolinb"><img src="../docs/assets/references/konami82/mame/shaolinb.png" alt="Shao-Lin&#x27;s Road (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Shao-Lin&#x27;s Road (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/shaolinb">MAME set: shaolinb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mikiek"><img src="../docs/assets/references/konami82/mame/mikiek.png" alt="Shin-Ip Sawon - Seok Dol-I (Korea) — original arcade gameplay screenshot" width="220"></a><br><b>Shin-Ip Sawon - Seok Dol-I (Korea)</b><br><a href="https://data.spludlow.co.uk/mame/machine/mikiek">MAME set: mikiek</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mikiej"><img src="../docs/assets/references/konami82/mame/mikiej.png" alt="Shinnyuu Shain Tooru-Kun (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Shinnyuu Shain Tooru-Kun (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/mikiej">MAME set: mikiej</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spaceplt"><img src="../docs/assets/references/konami82/mame/spaceplt.png" alt="Space Pilot (Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Space Pilot (Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/spaceplt">MAME set: spaceplt</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spaceplta"><img src="../docs/assets/references/konami82/mame/spaceplta.png" alt="Space Pilot (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Space Pilot (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/spaceplta">MAME set: spaceplta</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sbasketb"><img src="../docs/assets/references/konami82/mame/sbasketb.png" alt="Super Basketball — original arcade gameplay screenshot" width="220"></a><br><b>Super Basketball</b><br><a href="https://data.spludlow.co.uk/mame/machine/sbasketb">MAME set: sbasketb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sbaskete"><img src="../docs/assets/references/konami82/mame/sbaskete.png" alt="Super Basketball (Version E, Encrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Super Basketball (Version E, Encrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sbaskete">MAME set: sbaskete</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sbasketg"><img src="../docs/assets/references/konami82/mame/sbasketg.png" alt="Super Basketball (Version G, Encrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Super Basketball (Version G, Encrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sbasketg">MAME set: sbasketg</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sbasketh"><img src="../docs/assets/references/konami82/mame/sbasketh.png" alt="Super Basketball (Version H, Unprotected) — original arcade gameplay screenshot" width="220"></a><br><b>Super Basketball (Version H, Unprotected)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sbasketh">MAME set: sbasketh</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tactcian"><img src="../docs/assets/references/konami82/mame/tactcian.png" alt="Tactician — original arcade gameplay screenshot" width="220"></a><br><b>Tactician</b><br><a href="https://data.spludlow.co.uk/mame/machine/tactcian">MAME set: tactcian</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tactcian2"><img src="../docs/assets/references/konami82/mame/tactcian2.png" alt="Tactician (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Tactician (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tactcian2">MAME set: tactcian2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/timeplt"><img src="../docs/assets/references/konami82/mame/timeplt.png" alt="Time Pilot — original arcade gameplay screenshot" width="220"></a><br><b>Time Pilot</b><br><a href="https://data.spludlow.co.uk/mame/machine/timeplt">MAME set: timeplt</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tp84"><img src="../docs/assets/references/konami82/mame/tp84.png" alt="Time Pilot &#x27;84 — original arcade gameplay screenshot" width="220"></a><br><b>Time Pilot &#x27;84</b><br><a href="https://data.spludlow.co.uk/mame/machine/tp84">MAME set: tp84</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tp84a"><img src="../docs/assets/references/konami82/mame/tp84a.png" alt="Time Pilot &#x27;84 (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Time Pilot &#x27;84 (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tp84a">MAME set: tp84a</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tp84b"><img src="../docs/assets/references/konami82/mame/tp84b.png" alt="Time Pilot &#x27;84 (Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Time Pilot &#x27;84 (Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tp84b">MAME set: tp84b</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/timeplta"><img src="../docs/assets/references/konami82/mame/timeplta.png" alt="Time Pilot (Atari) — original arcade gameplay screenshot" width="220"></a><br><b>Time Pilot (Atari)</b><br><a href="https://data.spludlow.co.uk/mame/machine/timeplta">MAME set: timeplta</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/timepltc"><img src="../docs/assets/references/konami82/mame/timepltc.png" alt="Time Pilot (Centuri) — original arcade gameplay screenshot" width="220"></a><br><b>Time Pilot (Centuri)</b><br><a href="https://data.spludlow.co.uk/mame/machine/timepltc">MAME set: timepltc</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trackfld"><img src="../docs/assets/references/konami82/mame/trackfld.png" alt="Track &amp; Field — original arcade gameplay screenshot" width="220"></a><br><b>Track &amp; Field</b><br><a href="https://data.spludlow.co.uk/mame/machine/trackfld">MAME set: trackfld</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trackfldc"><img src="../docs/assets/references/konami82/mame/trackfldc.png" alt="Track &amp; Field (Centuri) — original arcade gameplay screenshot" width="220"></a><br><b>Track &amp; Field (Centuri)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trackfldc">MAME set: trackfldc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trackfldu"><img src="../docs/assets/references/konami82/mame/trackfldu.png" alt="Track &amp; Field (Centuri, Unencrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Track &amp; Field (Centuri, Unencrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trackfldu">MAME set: trackfldu</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/trackfldnz"><img src="../docs/assets/references/konami82/mame/trackfldnz.png" alt="Track &amp; Field (NZ Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Track &amp; Field (NZ Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/trackfldnz">MAME set: trackfldnz</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tutankhm"><img src="../docs/assets/references/konami82/mame/tutankhm.png" alt="Tutankham — original arcade gameplay screenshot" width="220"></a><br><b>Tutankham</b><br><a href="https://data.spludlow.co.uk/mame/machine/tutankhm">MAME set: tutankhm</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tutankhmb"><img src="../docs/assets/references/konami82/mame/tutankhmb.png" alt="Tutankham (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Tutankham (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tutankhmb">MAME set: tutankhmb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tutankhms"><img src="../docs/assets/references/konami82/mame/tutankhms.png" alt="Tutankham (Stern Electronics) — original arcade gameplay screenshot" width="220"></a><br><b>Tutankham (Stern Electronics)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tutankhms">MAME set: tutankhms</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/venus"><img src="../docs/assets/references/konami82/mame/venus.png" alt="Venus (Bootleg Of Gyruss) — original arcade gameplay screenshot" width="220"></a><br><b>Venus (Bootleg Of Gyruss)</b><br><a href="https://data.spludlow.co.uk/mame/machine/venus">MAME set: venus</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/yieartf"><img src="../docs/assets/references/konami82/mame/yieartf.png" alt="Yie Ar Kung-Fu (Bootleg GX361 Conversion) — original arcade gameplay screenshot" width="220"></a><br><b>Yie Ar Kung-Fu (Bootleg GX361 Conversion)</b><br><a href="https://data.spludlow.co.uk/mame/machine/yieartf">MAME set: yieartf</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Yoshiki Okamoto designed Time Pilot and Gyruss at Konami before moving to Capcom. ([source](https://en.wikipedia.org/wiki/Gyruss))
- Gyruss plays an electronic arrangement of Bach's Toccata and Fugue in D minor. ([source](https://en.wikipedia.org/wiki/Gyruss))
- Venus, one of the sets here, is a bootleg of Gyruss. ([source](https://en.wikipedia.org/wiki/Gyruss))

<a name="play-tips"></a>

## Playing tips

- In Gyruss, keep circling; standing still gets you hit.
- In Time Pilot, fly in wide turns and collect the parachutists for points.
- In Track & Field, rhythm matters as much as speed.

## The hardware

Early-1980s Konami arcade boards built around Z80 and 6809-family processors.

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
