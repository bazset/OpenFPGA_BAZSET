<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#sega_vic_dual"><img src="../docs/assets/arcade/sega_vic_dual/marquee-color.jpg" alt="Sega VIC Dual marquee" width="800"></a>

# Sega VIC Dual

**Sega / Gremlin VIC Dual hardware - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_VIC_Dual/SegaVICDual_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_VIC_Dual/BAZSET_SegaVICDual_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Head On, Carnival, Invinco, Frogs, Depthcharge, Borderline and more of Sega and Gremlin's VIC Dual era arcade boards in one Arcade Multi core. Owner-tested on Analogue Pocket. 58 selectable sets; pick the game when the core starts. Vertical games keep their shape; Frogs, Depthcharge, Safari and a few others are horizontal.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 58 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/alphaho"><img src="../docs/assets/references/sega_vic_dual/mame/alphaho.png" alt="Alpha Fighter - Head On — original arcade gameplay screenshot" width="220"></a><br><b>Alpha Fighter - Head On</b><br><a href="https://data.spludlow.co.uk/mame/machine/alphaho">MAME set: alphaho</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/brdrline"><img src="../docs/assets/references/sega_vic_dual/mame/brdrline.png" alt="Borderline — original arcade gameplay screenshot" width="220"></a><br><b>Borderline</b><br><a href="https://data.spludlow.co.uk/mame/machine/brdrline">MAME set: brdrline</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/brdrlinb"><img src="../docs/assets/references/sega_vic_dual/mame/brdrlinb.png" alt="Borderline (Karateco Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Borderline (Karateco Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/brdrlinb">MAME set: brdrlinb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/brdrlins"><img src="../docs/assets/references/sega_vic_dual/mame/brdrlins.png" alt="Borderline (Sidam Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Borderline (Sidam Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/brdrlins">MAME set: brdrlins</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/brdrlinet"><img src="../docs/assets/references/sega_vic_dual/mame/brdrlinet.png" alt="Borderline (Tranquillizer Gun Conversion) — original arcade gameplay screenshot" width="220"></a><br><b>Borderline (Tranquillizer Gun Conversion)</b><br><a href="https://data.spludlow.co.uk/mame/machine/brdrlinet">MAME set: brdrlinet</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bumba"><img src="../docs/assets/references/sega_vic_dual/mame/bumba.png" alt="Bumba (Bootleg Of Head On) — original arcade gameplay screenshot" width="220"></a><br><b>Bumba (Bootleg Of Head On)</b><br><a href="https://data.spludlow.co.uk/mame/machine/bumba">MAME set: bumba</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/car2"><img src="../docs/assets/references/sega_vic_dual/mame/car2.png" alt="Car 2 (Bootleg Of Head On 2) — original arcade gameplay screenshot" width="220"></a><br><b>Car 2 (Bootleg Of Head On 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/car2">MAME set: car2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/carhntds"><img src="../docs/assets/references/sega_vic_dual/mame/carhntds.png" alt="Car Hunt - Deep Scan — original arcade gameplay screenshot" width="220"></a><br><b>Car Hunt - Deep Scan</b><br><a href="https://data.spludlow.co.uk/mame/machine/carhntds">MAME set: carhntds</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/carnival"><img src="../docs/assets/references/sega_vic_dual/mame/carnival.png" alt="Carnival — original arcade gameplay screenshot" width="220"></a><br><b>Carnival</b><br><a href="https://data.spludlow.co.uk/mame/machine/carnival">MAME set: carnival</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/carnivalc"><img src="../docs/assets/references/sega_vic_dual/mame/carnivalc.png" alt="Carnival (Cocktail) — original arcade gameplay screenshot" width="220"></a><br><b>Carnival (Cocktail)</b><br><a href="https://data.spludlow.co.uk/mame/machine/carnivalc">MAME set: carnivalc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/carnivalh"><img src="../docs/assets/references/sega_vic_dual/mame/carnivalh.png" alt="Carnival (Head On Hardware, Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Carnival (Head On Hardware, Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/carnivalh">MAME set: carnivalh</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/carnivalha"><img src="../docs/assets/references/sega_vic_dual/mame/carnivalha.png" alt="Carnival (Head On Hardware, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Carnival (Head On Hardware, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/carnivalha">MAME set: carnivalha</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/carnivalmm"><img src="../docs/assets/references/sega_vic_dual/mame/carnivalmm.png" alt="Carnival (ManilaMatic Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Carnival (ManilaMatic Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/carnivalmm">MAME set: carnivalmm</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/carnivalb"><img src="../docs/assets/references/sega_vic_dual/mame/carnivalb.png" alt="Carnival (Upright, PIT8253 Music) — original arcade gameplay screenshot" width="220"></a><br><b>Carnival (Upright, PIT8253 Music)</b><br><a href="https://data.spludlow.co.uk/mame/machine/carnivalb">MAME set: carnivalb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/colision"><img src="../docs/assets/references/sega_vic_dual/mame/colision.png" alt="Colision (Bootleg Of Head On) — original arcade gameplay screenshot" width="220"></a><br><b>Colision (Bootleg Of Head On)</b><br><a href="https://data.spludlow.co.uk/mame/machine/colision">MAME set: colision</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/hocrash"><img src="../docs/assets/references/sega_vic_dual/mame/hocrash.png" alt="Crash (Bootleg Of Head On) — original arcade gameplay screenshot" width="220"></a><br><b>Crash (Bootleg Of Head On)</b><br><a href="https://data.spludlow.co.uk/mame/machine/hocrash">MAME set: hocrash</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/depthch"><img src="../docs/assets/references/sega_vic_dual/mame/depthch.png" alt="Depthcharge — original arcade gameplay screenshot" width="220"></a><br><b>Depthcharge</b><br><a href="https://data.spludlow.co.uk/mame/machine/depthch">MAME set: depthch</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/depthcho"><img src="../docs/assets/references/sega_vic_dual/mame/depthcho.png" alt="Depthcharge (Older) — original arcade gameplay screenshot" width="220"></a><br><b>Depthcharge (Older)</b><br><a href="https://data.spludlow.co.uk/mame/machine/depthcho">MAME set: depthcho</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/digger"><img src="../docs/assets/references/sega_vic_dual/mame/digger.png" alt="Digger — original arcade gameplay screenshot" width="220"></a><br><b>Digger</b><br><a href="https://data.spludlow.co.uk/mame/machine/digger">MAME set: digger</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/frogs"><img src="../docs/assets/references/sega_vic_dual/mame/frogs.png" alt="Frogs — original arcade gameplay screenshot" width="220"></a><br><b>Frogs</b><br><a href="https://data.spludlow.co.uk/mame/machine/frogs">MAME set: frogs</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headon"><img src="../docs/assets/references/sega_vic_dual/mame/headon.png" alt="Head On — original arcade gameplay screenshot" width="220"></a><br><b>Head On</b><br><a href="https://data.spludlow.co.uk/mame/machine/headon">MAME set: headon</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headon1"><img src="../docs/assets/references/sega_vic_dual/mame/headon1.png" alt="Head On (1 Player) — original arcade gameplay screenshot" width="220"></a><br><b>Head On (1 Player)</b><br><a href="https://data.spludlow.co.uk/mame/machine/headon1">MAME set: headon1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headonmz"><img src="../docs/assets/references/sega_vic_dual/mame/headonmz.png" alt="Head On (Bootleg, Alt Maze) — original arcade gameplay screenshot" width="220"></a><br><b>Head On (Bootleg, Alt Maze)</b><br><a href="https://data.spludlow.co.uk/mame/machine/headonmz">MAME set: headonmz</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headons"><img src="../docs/assets/references/sega_vic_dual/mame/headons.png" alt="Head On (Sidam Bootleg, Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Head On (Sidam Bootleg, Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/headons">MAME set: headons</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headonsa"><img src="../docs/assets/references/sega_vic_dual/mame/headonsa.png" alt="Head On (Sidam Bootleg, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Head On (Sidam Bootleg, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/headonsa">MAME set: headonsa</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headon2"><img src="../docs/assets/references/sega_vic_dual/mame/headon2.png" alt="Head On 2 — original arcade gameplay screenshot" width="220"></a><br><b>Head On 2</b><br><a href="https://data.spludlow.co.uk/mame/machine/headon2">MAME set: headon2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headon2sl"><img src="../docs/assets/references/sega_vic_dual/mame/headon2sl.png" alt="Head On 2 (Sega Slimline) — original arcade gameplay screenshot" width="220"></a><br><b>Head On 2 (Sega Slimline)</b><br><a href="https://data.spludlow.co.uk/mame/machine/headon2sl">MAME set: headon2sl</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headon2s"><img src="../docs/assets/references/sega_vic_dual/mame/headon2s.png" alt="Head On 2 (Sidam Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Head On 2 (Sidam Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/headon2s">MAME set: headon2s</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/headonn"><img src="../docs/assets/references/sega_vic_dual/mame/headonn.png" alt="Head On N — original arcade gameplay screenshot" width="220"></a><br><b>Head On N</b><br><a href="https://data.spludlow.co.uk/mame/machine/headonn">MAME set: headonn</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/heiankyo"><img src="../docs/assets/references/sega_vic_dual/mame/heiankyo.png" alt="Heiankyo Alien — original arcade gameplay screenshot" width="220"></a><br><b>Heiankyo Alien</b><br><a href="https://data.spludlow.co.uk/mame/machine/heiankyo">MAME set: heiankyo</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/invinco"><img src="../docs/assets/references/sega_vic_dual/mame/invinco.png" alt="Invinco — original arcade gameplay screenshot" width="220"></a><br><b>Invinco</b><br><a href="https://data.spludlow.co.uk/mame/machine/invinco">MAME set: invinco</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/invcarht"><img src="../docs/assets/references/sega_vic_dual/mame/invcarht.png" alt="Invinco - Car Hunt — original arcade gameplay screenshot" width="220"></a><br><b>Invinco - Car Hunt</b><br><a href="https://data.spludlow.co.uk/mame/machine/invcarht">MAME set: invcarht</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/invds"><img src="../docs/assets/references/sega_vic_dual/mame/invds.png" alt="Invinco - Deep Scan — original arcade gameplay screenshot" width="220"></a><br><b>Invinco - Deep Scan</b><br><a href="https://data.spludlow.co.uk/mame/machine/invds">MAME set: invds</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/invho2"><img src="../docs/assets/references/sega_vic_dual/mame/invho2.png" alt="Invinco - Head On 2 — original arcade gameplay screenshot" width="220"></a><br><b>Invinco - Head On 2</b><br><a href="https://data.spludlow.co.uk/mame/machine/invho2">MAME set: invho2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/invho2a"><img src="../docs/assets/references/sega_vic_dual/mame/invho2a.png" alt="Invinco - Head On 2 (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Invinco - Head On 2 (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/invho2a">MAME set: invho2a</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/alphahob"><img src="../docs/assets/references/sega_vic_dual/mame/alphahob.png" alt="Missile - Circuit (Bootleg Of Alpha Fighter - Head On) — original arcade gameplay screenshot" width="220"></a><br><b>Missile - Circuit (Bootleg Of Alpha Fighter - Head On)</b><br><a href="https://data.spludlow.co.uk/mame/machine/alphahob">MAME set: alphahob</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nsub"><img src="../docs/assets/references/sega_vic_dual/mame/nsub.png" alt="N-Sub — original arcade gameplay screenshot" width="220"></a><br><b>N-Sub</b><br><a href="https://data.spludlow.co.uk/mame/machine/nsub">MAME set: nsub</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nsubc"><img src="../docs/assets/references/sega_vic_dual/mame/nsubc.png" alt="N-Sub (Cocktail) — original arcade gameplay screenshot" width="220"></a><br><b>N-Sub (Cocktail)</b><br><a href="https://data.spludlow.co.uk/mame/machine/nsubc">MAME set: nsubc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nostromo"><img src="../docs/assets/references/sega_vic_dual/mame/nostromo.png" alt="Nostromo — original arcade gameplay screenshot" width="220"></a><br><b>Nostromo</b><br><a href="https://data.spludlow.co.uk/mame/machine/nostromo">MAME set: nostromo</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pulsar"><img src="../docs/assets/references/sega_vic_dual/mame/pulsar.png" alt="Pulsar — original arcade gameplay screenshot" width="220"></a><br><b>Pulsar</b><br><a href="https://data.spludlow.co.uk/mame/machine/pulsar">MAME set: pulsar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/safari"><img src="../docs/assets/references/sega_vic_dual/mame/safari.png" alt="Safari — original arcade gameplay screenshot" width="220"></a><br><b>Safari</b><br><a href="https://data.spludlow.co.uk/mame/machine/safari">MAME set: safari</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/safaria"><img src="../docs/assets/references/sega_vic_dual/mame/safaria.png" alt="Safari (Set 2, Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Safari (Set 2, Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/safaria">MAME set: safaria</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/samurai"><img src="../docs/assets/references/sega_vic_dual/mame/samurai.png" alt="Samurai — original arcade gameplay screenshot" width="220"></a><br><b>Samurai</b><br><a href="https://data.spludlow.co.uk/mame/machine/samurai">MAME set: samurai</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/samuraij"><img src="../docs/assets/references/sega_vic_dual/mame/samuraij.png" alt="Samurai (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Samurai (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/samuraij">MAME set: samuraij</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sspaceat"><img src="../docs/assets/references/sega_vic_dual/mame/sspaceat.png" alt="Space Attack — original arcade gameplay screenshot" width="220"></a><br><b>Space Attack</b><br><a href="https://data.spludlow.co.uk/mame/machine/sspaceat">MAME set: sspaceat</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sspaceatc"><img src="../docs/assets/references/sega_vic_dual/mame/sspaceatc.png" alt="Space Attack (Cocktail) — original arcade gameplay screenshot" width="220"></a><br><b>Space Attack (Cocktail)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sspaceatc">MAME set: sspaceatc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sspaceat2"><img src="../docs/assets/references/sega_vic_dual/mame/sspaceat2.png" alt="Space Attack (Upright Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Space Attack (Upright Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sspaceat2">MAME set: sspaceat2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sspaceat3"><img src="../docs/assets/references/sega_vic_dual/mame/sspaceat3.png" alt="Space Attack (Upright Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Space Attack (Upright Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/sspaceat3">MAME set: sspaceat3</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/sspacaho"><img src="../docs/assets/references/sega_vic_dual/mame/sspacaho.png" alt="Space Attack - Head On — original arcade gameplay screenshot" width="220"></a><br><b>Space Attack - Head On</b><br><a href="https://data.spludlow.co.uk/mame/machine/sspacaho">MAME set: sspacaho</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spacetrk"><img src="../docs/assets/references/sega_vic_dual/mame/spacetrk.png" alt="Space Trek — original arcade gameplay screenshot" width="220"></a><br><b>Space Trek</b><br><a href="https://data.spludlow.co.uk/mame/machine/spacetrk">MAME set: spacetrk</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spacetrkc"><img src="../docs/assets/references/sega_vic_dual/mame/spacetrkc.png" alt="Space Trek (Cocktail) — original arcade gameplay screenshot" width="220"></a><br><b>Space Trek (Cocktail)</b><br><a href="https://data.spludlow.co.uk/mame/machine/spacetrkc">MAME set: spacetrkc</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/starrkr"><img src="../docs/assets/references/sega_vic_dual/mame/starrkr.png" alt="Star Raker — original arcade gameplay screenshot" width="220"></a><br><b>Star Raker</b><br><a href="https://data.spludlow.co.uk/mame/machine/starrkr">MAME set: starrkr</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/startrks"><img src="../docs/assets/references/sega_vic_dual/mame/startrks.png" alt="Star Trek (Head On Hardware) — original arcade gameplay screenshot" width="220"></a><br><b>Star Trek (Head On Hardware)</b><br><a href="https://data.spludlow.co.uk/mame/machine/startrks">MAME set: startrks</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/subhunt"><img src="../docs/assets/references/sega_vic_dual/mame/subhunt.png" alt="Sub Hunter (Gremlin - Taito) — original arcade gameplay screenshot" width="220"></a><br><b>Sub Hunter (Gremlin - Taito)</b><br><a href="https://data.spludlow.co.uk/mame/machine/subhunt">MAME set: subhunt</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/supcrash"><img src="../docs/assets/references/sega_vic_dual/mame/supcrash.png" alt="Super Crash (Bootleg Of Head On) — original arcade gameplay screenshot" width="220"></a><br><b>Super Crash (Bootleg Of Head On)</b><br><a href="https://data.spludlow.co.uk/mame/machine/supcrash">MAME set: supcrash</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tranqgun"><img src="../docs/assets/references/sega_vic_dual/mame/tranqgun.png" alt="Tranquillizer Gun — original arcade gameplay screenshot" width="220"></a><br><b>Tranquillizer Gun</b><br><a href="https://data.spludlow.co.uk/mame/machine/tranqgun">MAME set: tranqgun</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/verbena"><img src="../docs/assets/references/sega_vic_dual/mame/verbena.png" alt="Verbena (Bootleg Of Carnival) — original arcade gameplay screenshot" width="220"></a><br><b>Verbena (Bootleg Of Carnival)</b><br><a href="https://data.spludlow.co.uk/mame/machine/verbena">MAME set: verbena</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/wantsega"><img src="../docs/assets/references/sega_vic_dual/mame/wantsega.png" alt="Wanted — original arcade gameplay screenshot" width="220"></a><br><b>Wanted</b><br><a href="https://data.spludlow.co.uk/mame/machine/wantsega">MAME set: wantsega</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X | Buttons 1 to 3, as each game uses them |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |

In Head On, press A (the accelerator) to start after inserting a coin.

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_VIC_Dual/SegaVICDual_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_SegaVICDual_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/vicdual/common/`.
4. Open openFPGA > Arcade Multi > Sega VIC Dual Multicore.

No game ROMs are included.

## Did you know?

- Head On is credited as the first maze game built around running over dots. It was designed by Lane Hauck. ([source](https://en.wikipedia.org/wiki/Head_On_(video_game)))
- The Head On hardware was cloned for Denki Onkyo's Heiankyo Alien, which Gremlin later reworked as Digger. ([source](https://segaretro.org/Head-On))
- Carnival was one of the first video games with a bonus round. ([source](https://en.wikipedia.org/wiki/Carnival_(video_game)))

## Playing tips

- Head On: keep an eye on the other car and change lanes at the gaps.
- Carnival: watch your bullet count and clear the ducks before they reach you.
- Frogs: line up the jump before the insect arrives.

## Hardware notes

Z80 main CPU and 256 x 224 video, with a separate sound board for many games ([System 16](https://system16.com/hardware.php?id=685)).

## Testing and known limits

Owner-tested; timing passes (+0.110 ns worst slack); not every set individually verified on hardware; high scores are not saved; no DIP switch menu; Dock and player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Alpha Fighter - Head On | alphaho.zip | alphaho.rom |
| Borderline | brdrline.zip | brdrline.rom |
| Car Hunt - Deep Scan | carhntds.zip | carhntds.rom |
| Carnival | carnival.zip | carnival.rom |
| Depthcharge | depthch.zip | depthch.rom |
| Digger | digger.zip | digger.rom |
| Frogs | frogs.zip | frogs.rom |
| Head On | headon.zip | headon.rom |
| Head On 2 | headon2.zip | headon2.rom |
| Heiankyo Alien | heiankyo.zip | heiankyo.rom |
| Invinco | invinco.zip | invinco.rom |
| Invinco - Car Hunt | invcarht.zip | invcarht.rom |
| Invinco - Deep Scan | invds.zip | invds.rom |
| Invinco - Head On 2 | invho2.zip | invho2.rom |
| N-Sub | nsub.zip, s97269pb.zip | nsub.rom |
| Nostromo | nostromo.zip | nostromo.rom |
| Pulsar | pulsar.zip | pulsar.rom |
| Safari | safari.zip | safari.rom |
| Samurai | samurai.zip | samurai.rom |
| Space Attack | sspaceat.zip | sspaceat.rom |
| Space Attack - Head On | sspacaho.zip | sspacaho.rom |
| Space Trek | spacetrk.zip | spacetrk.rom |
| Tranquillizer Gun | tranqgun.zip | tranqgun.rom |
| Wanted | wantsega.zip | wantsega.rom |
| Borderline (Karateco Bootleg) | brdrlinb.zip, brdrline.zip | brdrlinb.rom |
| Borderline (Sidam Bootleg) | brdrlins.zip, brdrline.zip | brdrlins.rom |
| Borderline (Tranquillizer Gun Conversion) | brdrlinet.zip, brdrline.zip | brdrlinet.rom |
| Bumba (Bootleg Of Head On) | bumba.zip, headon.zip | bumba.rom |
| Car 2 (Bootleg Of Head On 2) | car2.zip, headon2.zip | car2.rom |
| Carnival (Cocktail) | carnivalc.zip, carnival.zip | carnivalc.rom |
| Carnival (Head On Hardware, Set 1) | carnivalh.zip, carnival.zip | carnivalh.rom |
| Carnival (Head On Hardware, Set 2) | carnivalha.zip, carnival.zip | carnivalha.rom |
| Carnival (ManilaMatic Bootleg) | carnivalmm.zip, carnival.zip | carnivalmm.rom |
| Carnival (Upright, PIT8253 Music) | carnivalb.zip, carnival.zip | carnivalb.rom |
| Colision (Bootleg Of Head On) | colision.zip, headon.zip | colision.rom |
| Crash (Bootleg Of Head On) | hocrash.zip, headon.zip | hocrash.rom |
| Depthcharge (Older) | depthcho.zip, depthch.zip | depthcho.rom |
| Head On (1 Player) | headon1.zip, headon.zip | headon1.rom |
| Head On (Bootleg, Alt Maze) | headonmz.zip, headon.zip | headonmz.rom |
| Head On (Sidam Bootleg, Set 1) | headons.zip, headon.zip | headons.rom |
| Head On (Sidam Bootleg, Set 2) | headonsa.zip, headon.zip | headonsa.rom |
| Head On 2 (Sega Slimline) | headon2sl.zip, headon2.zip | headon2sl.rom |
| Head On 2 (Sidam Bootleg) | headon2s.zip, headon2.zip | headon2s.rom |
| Head On N | headonn.zip, headon.zip | headonn.rom |
| Invinco - Head On 2 (Set 2) | invho2a.zip, invho2.zip | invho2a.rom |
| Missile - Circuit (Bootleg Of Alpha Fighter - Head On) | alphahob.zip, alphaho.zip | alphahob.rom |
| N-Sub (Cocktail) | nsubc.zip, nsub.zip, s97269pb.zip | nsubc.rom |
| Safari (Set 2, Bootleg) | safaria.zip, safari.zip | safaria.rom |
| Samurai (Japan) | samuraij.zip, samurai.zip | samuraij.rom |
| Space Attack (Cocktail) | sspaceatc.zip, sspaceat.zip | sspaceatc.rom |
| Space Attack (Upright Set 2) | sspaceat2.zip, sspaceat.zip | sspaceat2.rom |
| Space Attack (Upright Set 3) | sspaceat3.zip, sspaceat.zip | sspaceat3.rom |
| Space Trek (Cocktail) | spacetrkc.zip, spacetrk.zip | spacetrkc.rom |
| Star Raker | starrkr.zip, brdrline.zip | starrkr.rom |
| Star Trek (Head On Hardware) | startrks.zip, nostromo.zip | startrks.rom |
| Sub Hunter (Gremlin - Taito) | subhunt.zip, depthch.zip | subhunt.rom |
| Super Crash (Bootleg Of Head On) | supcrash.zip, headon.zip | supcrash.rom |
| Verbena (Bootleg Of Carnival) | verbena.zip, carnival.zip | verbena.rom |

## Credits

- Sega VIC Dual arcade core and chip cores: **RodimusFVC** ([Arcade-SegaVICDual_MiSTer](https://github.com/RodimusFVC/Arcade-SegaVICDual_MiSTer)). Released on Pocket with permission.
- JT49 sound chip: Jose Tejada (GPL v3).
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream notices are in [NOTICE](NOTICE.txt); the licence is [GPL v3](COPYING-GPL-3.0.txt).

**Support RodimusFVC:** this core uses his work. If you enjoy it, you can [tip him on Ko-fi](https://ko-fi.com/rodimusfvc).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
