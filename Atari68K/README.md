<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#atari68k"><img src="../docs/assets/arcade/atari68k/marquee-color.jpg" alt="Atari 68K Multicore marquee" width="800"></a>

# Atari 68K Multicore

**Atari Games · 1982-1990 · ANALOGUE POCKET · Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.1-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Atari68K/Atari68K_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Atari68K/BAZSET_Atari68K_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) · [MRA recipes](mra/README.md) · [Source](source/) · [All BAZSET cores](../)

[Controls](#play-controls) · [Setup](#pocket-setup) · [Playing tips](#play-tips) · [Hardware](#arcade-board) · [Games](#games)

</div>

---

## Welcome

Seventeen Atari 68000 arcade games, 93 selectable versions, one core: Food Fight, Marble Madness, Peter Pack Rat, Gauntlet, Indiana Jones and the Temple of Doom, Road Runner, Gauntlet II, Blasteroids, Road Blasters, Xybots, Vindicators, Vindicators Part II, Bad Lands, Escape from the Planet of the Robot Monsters, Guts n' Glory (prototype), Skull & Crossbones and Klax. Pick another from the core menu with **Arcade Game**.

Many of the cores in this collection build on the work of **RodimusFVC**, this one included. You can [tip him on Ko-fi](https://ko-fi.com/rodimusfvc).

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 93 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/badlands"><img src="../docs/assets/references/atari68_k/mame/badlands.png" alt="Bad Lands — original arcade gameplay screenshot" width="220"></a><br><b>Bad Lands</b><br><a href="https://data.spludlow.co.uk/mame/machine/badlands">MAME set: badlands</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blstroid"><img src="../docs/assets/references/atari68_k/mame/blstroid.png" alt="Blasteroids — original arcade gameplay screenshot" width="220"></a><br><b>Blasteroids</b><br><a href="https://data.spludlow.co.uk/mame/machine/blstroid">MAME set: blstroid</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blstroidg"><img src="../docs/assets/references/atari68_k/mame/blstroidg.png" alt="Blasteroids (German, Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Blasteroids (German, Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blstroidg">MAME set: blstroidg</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blstroid2"><img src="../docs/assets/references/atari68_k/mame/blstroid2.png" alt="Blasteroids (Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Blasteroids (Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blstroid2">MAME set: blstroid2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blstroid3"><img src="../docs/assets/references/atari68_k/mame/blstroid3.png" alt="Blasteroids (Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Blasteroids (Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blstroid3">MAME set: blstroid3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/blstroidh"><img src="../docs/assets/references/atari68_k/mame/blstroidh.png" alt="Blasteroids (With Heads) — original arcade gameplay screenshot" width="220"></a><br><b>Blasteroids (With Heads)</b><br><a href="https://data.spludlow.co.uk/mame/machine/blstroidh">MAME set: blstroidh</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/eprom"><img src="../docs/assets/references/atari68_k/mame/eprom.png" alt="Escape From The Planet Of The Robot Monsters — original arcade gameplay screenshot" width="220"></a><br><b>Escape From The Planet Of The Robot Monsters</b><br><a href="https://data.spludlow.co.uk/mame/machine/eprom">MAME set: eprom</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/eprom2"><img src="../docs/assets/references/atari68_k/mame/eprom2.png" alt="Escape From The Planet Of The Robot Monsters (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Escape From The Planet Of The Robot Monsters (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/eprom2">MAME set: eprom2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/foodf"><img src="../docs/assets/references/atari68_k/mame/foodf.png" alt="Food Fight — original arcade gameplay screenshot" width="220"></a><br><b>Food Fight</b><br><a href="https://data.spludlow.co.uk/mame/machine/foodf">MAME set: foodf</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/foodfc"><img src="../docs/assets/references/atari68_k/mame/foodfc.png" alt="Food Fight (Cocktail) — original arcade gameplay screenshot" width="220"></a><br><b>Food Fight (Cocktail)</b><br><a href="https://data.spludlow.co.uk/mame/machine/foodfc">MAME set: foodfc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/foodf1"><img src="../docs/assets/references/atari68_k/mame/foodf1.png" alt="Food Fight (Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Food Fight (Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/foodf1">MAME set: foodf1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/foodf2"><img src="../docs/assets/references/atari68_k/mame/foodf2.png" alt="Food Fight (Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Food Fight (Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/foodf2">MAME set: foodf2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntlet"><img src="../docs/assets/references/atari68_k/mame/gauntlet.png" alt="Gauntlet — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntlet">MAME set: gauntlet</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pg1"><img src="../docs/assets/references/atari68_k/mame/gauntlet2pg1.png" alt="Gauntlet (2 Players, German, Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (2 Players, German, Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pg1">MAME set: gauntlet2pg1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pg"><img src="../docs/assets/references/atari68_k/mame/gauntlet2pg.png" alt="Gauntlet (2 Players, German, Rev 4) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (2 Players, German, Rev 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pg">MAME set: gauntlet2pg</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pj2"><img src="../docs/assets/references/atari68_k/mame/gauntlet2pj2.png" alt="Gauntlet (2 Players, Japanese, Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (2 Players, Japanese, Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pj2">MAME set: gauntlet2pj2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pj"><img src="../docs/assets/references/atari68_k/mame/gauntlet2pj.png" alt="Gauntlet (2 Players, Japanese, Rev 5) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (2 Players, Japanese, Rev 5)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pj">MAME set: gauntlet2pj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pr3"><img src="../docs/assets/references/atari68_k/mame/gauntlet2pr3.png" alt="Gauntlet (2 Players, Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (2 Players, Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2pr3">MAME set: gauntlet2pr3</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2p"><img src="../docs/assets/references/atari68_k/mame/gauntlet2p.png" alt="Gauntlet (2 Players, Rev 6) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (2 Players, Rev 6)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntlet2p">MAME set: gauntlet2p</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletg"><img src="../docs/assets/references/atari68_k/mame/gauntletg.png" alt="Gauntlet (German, Rev 10) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (German, Rev 10)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletg">MAME set: gauntletg</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletgr3"><img src="../docs/assets/references/atari68_k/mame/gauntletgr3.png" alt="Gauntlet (German, Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (German, Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletgr3">MAME set: gauntletgr3</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletgr6"><img src="../docs/assets/references/atari68_k/mame/gauntletgr6.png" alt="Gauntlet (German, Rev 6) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (German, Rev 6)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletgr6">MAME set: gauntletgr6</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletgr8"><img src="../docs/assets/references/atari68_k/mame/gauntletgr8.png" alt="Gauntlet (German, Rev 8) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (German, Rev 8)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletgr8">MAME set: gauntletgr8</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletj12"><img src="../docs/assets/references/atari68_k/mame/gauntletj12.png" alt="Gauntlet (Japanese, Rev 12) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Japanese, Rev 12)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletj12">MAME set: gauntletj12</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletj"><img src="../docs/assets/references/atari68_k/mame/gauntletj.png" alt="Gauntlet (Japanese, Rev 13) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Japanese, Rev 13)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletj">MAME set: gauntletj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletr1"><img src="../docs/assets/references/atari68_k/mame/gauntletr1.png" alt="Gauntlet (Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletr1">MAME set: gauntletr1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletr2"><img src="../docs/assets/references/atari68_k/mame/gauntletr2.png" alt="Gauntlet (Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletr2">MAME set: gauntletr2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletr4"><img src="../docs/assets/references/atari68_k/mame/gauntletr4.png" alt="Gauntlet (Rev 4) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Rev 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletr4">MAME set: gauntletr4</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletr5"><img src="../docs/assets/references/atari68_k/mame/gauntletr5.png" alt="Gauntlet (Rev 5) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Rev 5)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletr5">MAME set: gauntletr5</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletr7"><img src="../docs/assets/references/atari68_k/mame/gauntletr7.png" alt="Gauntlet (Rev 7) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Rev 7)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletr7">MAME set: gauntletr7</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntletr9"><img src="../docs/assets/references/atari68_k/mame/gauntletr9.png" alt="Gauntlet (Rev 9) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Rev 9)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntletr9">MAME set: gauntletr9</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gauntlets"><img src="../docs/assets/references/atari68_k/mame/gauntlets.png" alt="Gauntlet (Spanish, Rev 15) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet (Spanish, Rev 15)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gauntlets">MAME set: gauntlets</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gaunt2"><img src="../docs/assets/references/atari68_k/mame/gaunt2.png" alt="Gauntlet II — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet II</b><br><a href="https://data.spludlow.co.uk/mame/machine/gaunt2">MAME set: gaunt2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gaunt22pg"><img src="../docs/assets/references/atari68_k/mame/gaunt22pg.png" alt="Gauntlet II (2 Players, German) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet II (2 Players, German)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gaunt22pg">MAME set: gaunt22pg</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gaunt22p1"><img src="../docs/assets/references/atari68_k/mame/gaunt22p1.png" alt="Gauntlet II (2 Players, Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet II (2 Players, Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gaunt22p1">MAME set: gaunt22p1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gaunt22p"><img src="../docs/assets/references/atari68_k/mame/gaunt22p.png" alt="Gauntlet II (2 Players, Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet II (2 Players, Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gaunt22p">MAME set: gaunt22p</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gaunt2g"><img src="../docs/assets/references/atari68_k/mame/gaunt2g.png" alt="Gauntlet II (German) — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet II (German)</b><br><a href="https://data.spludlow.co.uk/mame/machine/gaunt2g">MAME set: gaunt2g</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/guts"><img src="../docs/assets/references/atari68_k/mame/guts.png" alt="Guts N&#x27; Glory — original arcade gameplay screenshot" width="220"></a><br><b>Guts N&#x27; Glory</b><br><a href="https://data.spludlow.co.uk/mame/machine/guts">MAME set: guts</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/indytemp"><img src="../docs/assets/references/atari68_k/mame/indytemp.png" alt="Indiana Jones And The Temple Of Doom — original arcade gameplay screenshot" width="220"></a><br><b>Indiana Jones And The Temple Of Doom</b><br><a href="https://data.spludlow.co.uk/mame/machine/indytemp">MAME set: indytemp</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/indytempc"><img src="../docs/assets/references/atari68_k/mame/indytempc.png" alt="Indiana Jones And The Temple Of Doom (Cocktail) — original arcade gameplay screenshot" width="220"></a><br><b>Indiana Jones And The Temple Of Doom (Cocktail)</b><br><a href="https://data.spludlow.co.uk/mame/machine/indytempc">MAME set: indytempc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/indytempd"><img src="../docs/assets/references/atari68_k/mame/indytempd.png" alt="Indiana Jones And The Temple Of Doom (German) — original arcade gameplay screenshot" width="220"></a><br><b>Indiana Jones And The Temple Of Doom (German)</b><br><a href="https://data.spludlow.co.uk/mame/machine/indytempd">MAME set: indytempd</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/indytemp2"><img src="../docs/assets/references/atari68_k/mame/indytemp2.png" alt="Indiana Jones And The Temple Of Doom (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Indiana Jones And The Temple Of Doom (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/indytemp2">MAME set: indytemp2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/indytemp3"><img src="../docs/assets/references/atari68_k/mame/indytemp3.png" alt="Indiana Jones And The Temple Of Doom (Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Indiana Jones And The Temple Of Doom (Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/indytemp3">MAME set: indytemp3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/indytemp4"><img src="../docs/assets/references/atari68_k/mame/indytemp4.png" alt="Indiana Jones And The Temple Of Doom (Set 4) — original arcade gameplay screenshot" width="220"></a><br><b>Indiana Jones And The Temple Of Doom (Set 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/indytemp4">MAME set: indytemp4</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/klax"><img src="../docs/assets/references/atari68_k/mame/klax.png" alt="Klax — original arcade gameplay screenshot" width="220"></a><br><b>Klax</b><br><a href="https://data.spludlow.co.uk/mame/machine/klax">MAME set: klax</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/klaxd2"><img src="../docs/assets/references/atari68_k/mame/klaxd2.png" alt="Klax (Germany, Version 2) — original arcade gameplay screenshot" width="220"></a><br><b>Klax (Germany, Version 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/klaxd2">MAME set: klaxd2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/klaxj3"><img src="../docs/assets/references/atari68_k/mame/klaxj3.png" alt="Klax (Japan, Version 3) — original arcade gameplay screenshot" width="220"></a><br><b>Klax (Japan, Version 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/klaxj3">MAME set: klaxj3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/klaxj4"><img src="../docs/assets/references/atari68_k/mame/klaxj4.png" alt="Klax (Japan, Version 4) — original arcade gameplay screenshot" width="220"></a><br><b>Klax (Japan, Version 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/klaxj4">MAME set: klaxj4</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/klaxp1"><img src="../docs/assets/references/atari68_k/mame/klaxp1.png" alt="Klax (Prototype Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Klax (Prototype Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/klaxp1">MAME set: klaxp1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/klaxp2"><img src="../docs/assets/references/atari68_k/mame/klaxp2.png" alt="Klax (Prototype Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Klax (Prototype Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/klaxp2">MAME set: klaxp2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/klax4"><img src="../docs/assets/references/atari68_k/mame/klax4.png" alt="Klax (Version 4) — original arcade gameplay screenshot" width="220"></a><br><b>Klax (Version 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/klax4">MAME set: klax4</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/klax5"><img src="../docs/assets/references/atari68_k/mame/klax5.png" alt="Klax (Version 5) — original arcade gameplay screenshot" width="220"></a><br><b>Klax (Version 5)</b><br><a href="https://data.spludlow.co.uk/mame/machine/klax5">MAME set: klax5</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/marble"><img src="../docs/assets/references/atari68_k/mame/marble.png" alt="Marble Madness — original arcade gameplay screenshot" width="220"></a><br><b>Marble Madness</b><br><a href="https://data.spludlow.co.uk/mame/machine/marble">MAME set: marble</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/marble2"><img src="../docs/assets/references/atari68_k/mame/marble2.png" alt="Marble Madness (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Marble Madness (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/marble2">MAME set: marble2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/marble3"><img src="../docs/assets/references/atari68_k/mame/marble3.png" alt="Marble Madness (Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Marble Madness (Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/marble3">MAME set: marble3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/marble4"><img src="../docs/assets/references/atari68_k/mame/marble4.png" alt="Marble Madness (Set 4) — original arcade gameplay screenshot" width="220"></a><br><b>Marble Madness (Set 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/marble4">MAME set: marble4</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/marble5"><img src="../docs/assets/references/atari68_k/mame/marble5.png" alt="Marble Madness (Set 5 - LSI Cartridge) — original arcade gameplay screenshot" width="220"></a><br><b>Marble Madness (Set 5 - LSI Cartridge)</b><br><a href="https://data.spludlow.co.uk/mame/machine/marble5">MAME set: marble5</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/peterpak"><img src="../docs/assets/references/atari68_k/mame/peterpak.png" alt="Peter Pack Rat — original arcade gameplay screenshot" width="220"></a><br><b>Peter Pack Rat</b><br><a href="https://data.spludlow.co.uk/mame/machine/peterpak">MAME set: peterpak</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblst"><img src="../docs/assets/references/atari68_k/mame/roadblst.png" alt="Road Blasters — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblst">MAME set: roadblst</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblstcg"><img src="../docs/assets/references/atari68_k/mame/roadblstcg.png" alt="Road Blasters (Cockpit, German, Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Cockpit, German, Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblstcg">MAME set: roadblstcg</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblstc1"><img src="../docs/assets/references/atari68_k/mame/roadblstc1.png" alt="Road Blasters (Cockpit, Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Cockpit, Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblstc1">MAME set: roadblstc1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblstc"><img src="../docs/assets/references/atari68_k/mame/roadblstc.png" alt="Road Blasters (Cockpit, Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Cockpit, Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblstc">MAME set: roadblstc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblstgu"><img src="../docs/assets/references/atari68_k/mame/roadblstgu.png" alt="Road Blasters (Upright, German, Rev ) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Upright, German, Rev )</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblstgu">MAME set: roadblstgu</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblstg1"><img src="../docs/assets/references/atari68_k/mame/roadblstg1.png" alt="Road Blasters (Upright, German, Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Upright, German, Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblstg1">MAME set: roadblstg1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblstg2"><img src="../docs/assets/references/atari68_k/mame/roadblstg2.png" alt="Road Blasters (Upright, German, Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Upright, German, Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblstg2">MAME set: roadblstg2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblstg"><img src="../docs/assets/references/atari68_k/mame/roadblstg.png" alt="Road Blasters (Upright, German, Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Upright, German, Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblstg">MAME set: roadblstg</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblst1"><img src="../docs/assets/references/atari68_k/mame/roadblst1.png" alt="Road Blasters (Upright, Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Upright, Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblst1">MAME set: roadblst1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblst2"><img src="../docs/assets/references/atari68_k/mame/roadblst2.png" alt="Road Blasters (Upright, Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Upright, Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblst2">MAME set: roadblst2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadblst3"><img src="../docs/assets/references/atari68_k/mame/roadblst3.png" alt="Road Blasters (Upright, Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Road Blasters (Upright, Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadblst3">MAME set: roadblst3</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadrunn"><img src="../docs/assets/references/atari68_k/mame/roadrunn.png" alt="Road Runner — original arcade gameplay screenshot" width="220"></a><br><b>Road Runner</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadrunn">MAME set: roadrunn</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadrunn1"><img src="../docs/assets/references/atari68_k/mame/roadrunn1.png" alt="Road Runner (Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Road Runner (Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadrunn1">MAME set: roadrunn1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/roadrunn2"><img src="../docs/assets/references/atari68_k/mame/roadrunn2.png" alt="Road Runner (Rev 1+) — original arcade gameplay screenshot" width="220"></a><br><b>Road Runner (Rev 1+)</b><br><a href="https://data.spludlow.co.uk/mame/machine/roadrunn2">MAME set: roadrunn2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/skullxbo"><img src="../docs/assets/references/atari68_k/mame/skullxbo.png" alt="Skull &amp; Crossbones — original arcade gameplay screenshot" width="220"></a><br><b>Skull &amp; Crossbones</b><br><a href="https://data.spludlow.co.uk/mame/machine/skullxbo">MAME set: skullxbo</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/skullxbo1"><img src="../docs/assets/references/atari68_k/mame/skullxbo1.png" alt="Skull &amp; Crossbones (Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Skull &amp; Crossbones (Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/skullxbo1">MAME set: skullxbo1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/skullxbo2"><img src="../docs/assets/references/atari68_k/mame/skullxbo2.png" alt="Skull &amp; Crossbones (Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Skull &amp; Crossbones (Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/skullxbo2">MAME set: skullxbo2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/skullxbo3"><img src="../docs/assets/references/atari68_k/mame/skullxbo3.png" alt="Skull &amp; Crossbones (Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Skull &amp; Crossbones (Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/skullxbo3">MAME set: skullxbo3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/skullxbo4"><img src="../docs/assets/references/atari68_k/mame/skullxbo4.png" alt="Skull &amp; Crossbones (Rev 4) — original arcade gameplay screenshot" width="220"></a><br><b>Skull &amp; Crossbones (Rev 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/skullxbo4">MAME set: skullxbo4</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindictr"><img src="../docs/assets/references/atari68_k/mame/vindictr.png" alt="Vindicators — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindictr">MAME set: vindictr</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindictre3"><img src="../docs/assets/references/atari68_k/mame/vindictre3.png" alt="Vindicators (Europe, Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators (Europe, Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindictre3">MAME set: vindictre3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindictre4"><img src="../docs/assets/references/atari68_k/mame/vindictre4.png" alt="Vindicators (Europe, Rev 4) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators (Europe, Rev 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindictre4">MAME set: vindictre4</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindictre"><img src="../docs/assets/references/atari68_k/mame/vindictre.png" alt="Vindicators (Europe, Rev 5) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators (Europe, Rev 5)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindictre">MAME set: vindictre</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindictrg"><img src="../docs/assets/references/atari68_k/mame/vindictrg.png" alt="Vindicators (German, Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators (German, Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindictrg">MAME set: vindictrg</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindictr1"><img src="../docs/assets/references/atari68_k/mame/vindictr1.png" alt="Vindicators (Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators (Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindictr1">MAME set: vindictr1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindictr2"><img src="../docs/assets/references/atari68_k/mame/vindictr2.png" alt="Vindicators (Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators (Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindictr2">MAME set: vindictr2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindictr4"><img src="../docs/assets/references/atari68_k/mame/vindictr4.png" alt="Vindicators (Rev 4) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators (Rev 4)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindictr4">MAME set: vindictr4</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindctr2"><img src="../docs/assets/references/atari68_k/mame/vindctr2.png" alt="Vindicators Part II — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators Part II</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindctr2">MAME set: vindctr2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindctr2r1"><img src="../docs/assets/references/atari68_k/mame/vindctr2r1.png" alt="Vindicators Part II (Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators Part II (Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindctr2r1">MAME set: vindctr2r1</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vindctr2r2"><img src="../docs/assets/references/atari68_k/mame/vindctr2r2.png" alt="Vindicators Part II (Rev 2) — original arcade gameplay screenshot" width="220"></a><br><b>Vindicators Part II (Rev 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vindctr2r2">MAME set: vindctr2r2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/xybots"><img src="../docs/assets/references/atari68_k/mame/xybots.png" alt="Xybots — original arcade gameplay screenshot" width="220"></a><br><b>Xybots</b><br><a href="https://data.spludlow.co.uk/mame/machine/xybots">MAME set: xybots</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/xybotsf"><img src="../docs/assets/references/atari68_k/mame/xybotsf.png" alt="Xybots (French, Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Xybots (French, Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/xybotsf">MAME set: xybotsf</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/xybotsg"><img src="../docs/assets/references/atari68_k/mame/xybotsg.png" alt="Xybots (German, Rev 3) — original arcade gameplay screenshot" width="220"></a><br><b>Xybots (German, Rev 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/xybotsg">MAME set: xybotsg</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/xybots0"><img src="../docs/assets/references/atari68_k/mame/xybots0.png" alt="Xybots (Rev 0) — original arcade gameplay screenshot" width="220"></a><br><b>Xybots (Rev 0)</b><br><a href="https://data.spludlow.co.uk/mame/machine/xybots0">MAME set: xybots0</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/xybots1"><img src="../docs/assets/references/atari68_k/mame/xybots1.png" alt="Xybots (Rev 1) — original arcade gameplay screenshot" width="220"></a><br><b>Xybots (Rev 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/xybots1">MAME set: xybots1</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Screenshots

<p align="center"><img src="../docs/assets/arcade/atari68k/marquee-color.jpg" alt="Atari 68K Multicore artwork" width="520"></p>

## Did you know?

- Food Fight came from General Computer Corporation, which had made an unauthorised Missile Command add-on and then agreed to build games for Atari.
- Food Fight's hero, Charley Chuck, was modelled on the game's lead programmer, Jonathan Hurd.
- The food fight scene in *Animal House* inspired the game.
- Atari's coin-op side carried on as Atari Games after the home business was sold in 1984; Gauntlet, Road Runner and Road Blasters followed.

*Sources: [Arcade History](https://www.arcade-history.com/game/867/), [Google Arts and Culture](https://artsandculture.google.com/asset/arcade-game-food-fight/hwF8_By42UnbPA?hl=en), [System 16](https://www.system16.com/hardware.php?id=761), [Atari Coin-Op records finding aid](https://www.museumofplay.org/app/uploads/2023/04/Finding-Aid-to-the-Atari-Coin-Op-Division-corporate-records_042723.pdf).*

<a name="play-tips"></a>

## Playing tips

- **Food Fight:** reach the ice cream before it melts, and keep moving around the holes.
- **Gauntlet:** destroy the monster generators first, and watch your health.
- **Klax:** plan your stacks early and leave yourself somewhere to drop a spare tile.

<a name="arcade-board"></a>

## Inside the arcade hardware

- **Main processor:** Motorola 68000 / 68010 (by board)
- **Sound:** by board, including 6502-driven POKEY, YM2151, TMS5220 speech and OKI samples
- **Display:** 256x224 to 672x240, shown at 4:3

## Game information

| | Details |
|---|---|
| Publisher | Atari Games and others |
| Years | 1982-1990 |
| Games | 17 (93 versions) |
| Core version | 1.0.1 |
| Core release date | December 30, 2026 |

<a name="play-controls"></a>

## Pocket controls

<img src="../docs/assets/controls-atari68k.svg" alt="Atari 68K Multicore control guide" width="850">

| Pocket | Game action |
|---|---|
| D-pad | Move / steer / aim |
| A | Button 1 (fire, throw, gas) |
| B | Button 2 |
| X | Button 3 |
| Y | Button 4 |
| SELECT | Coin |
| START | Start |
| R | Player 2 start |
| L | Pause |

Xybots layout: A fire, L twist left, R twist right, Y player 2 start.

Vindicators layout: D-pad up/down left tread, X/B right tread up/down, buttons on A, Y, R and L.

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Atari68K/Atari68K_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_Atari68K_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/atari68k/common/`.
4. Open openFPGA > Arcade Multi > Atari 68K Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested on Analogue Pocket as an all-games pack. Not every version was individually verified. Timing passes (+0.889 ns worst setup slack). Dock and multiplayer are not verified.

- Vindicators and Vindicators Part II: right tread is X up and B down; their buttons are A, Y, R and L.
- In Vindicators and Xybots, L is a game button: pause with the Pocket menu.
- Marble Madness, Road Runner, Road Blasters, Blasteroids and Bad Lands had analog controls; on Pocket they use the D-pad.
- If a game does not load after you played a different one, power the Pocket off and on.
- High scores and settings are not saved.
- DIP switches are fixed at the arcade defaults.

[Verification notes](verification/README.md) · [Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

<a name="games"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Food Fight | foodf.zip | foodf.rom |
| Bad Lands | badlands.zip | badlands.rom |
| Blasteroids | blstroid.zip | blstroid.rom |
| Blasteroids (German, Rev 2) | blstroidg.zip, blstroid.zip | blstroidg.rom |
| Blasteroids (Rev 2) | blstroid2.zip, blstroid.zip | blstroid2.rom |
| Blasteroids (Rev 3) | blstroid3.zip, blstroid.zip | blstroid3.rom |
| Blasteroids (With Heads) | blstroidh.zip, blstroid.zip | blstroidh.rom |
| Escape From The Planet Of The Robot Monsters | eprom.zip | eprom.rom |
| Escape From The Planet Of The Robot Monsters (Set 2) | eprom2.zip, eprom.zip | eprom2.rom |
| Food Fight (Cocktail) | foodfc.zip, foodf.zip | foodfc.rom |
| Food Fight (Rev 1) | foodf1.zip, foodf.zip | foodf1.rom |
| Food Fight (Rev 2) | foodf2.zip, foodf.zip | foodf2.rom |
| Gauntlet | gauntlet.zip | gauntlet.rom |
| Gauntlet (2 Players, German, Rev 1) | gauntlet2pg1.zip, gauntlet.zip | gauntlet2pg1.rom |
| Gauntlet (2 Players, German, Rev 4) | gauntlet2pg.zip, gauntlet.zip | gauntlet2pg.rom |
| Gauntlet (2 Players, Japanese, Rev 2) | gauntlet2pj2.zip, gauntlet.zip | gauntlet2pj2.rom |
| Gauntlet (2 Players, Japanese, Rev 5) | gauntlet2pj.zip, gauntlet.zip | gauntlet2pj.rom |
| Gauntlet (2 Players, Rev 3) | gauntlet2pr3.zip, gauntlet.zip | gauntlet2pr3.rom |
| Gauntlet (2 Players, Rev 6) | gauntlet2p.zip, gauntlet.zip | gauntlet2p.rom |
| Gauntlet (German, Rev 10) | gauntletg.zip, gauntlet.zip | gauntletg.rom |
| Gauntlet (German, Rev 3) | gauntletgr3.zip, gauntlet.zip | gauntletgr3.rom |
| Gauntlet (German, Rev 6) | gauntletgr6.zip, gauntlet.zip | gauntletgr6.rom |
| Gauntlet (German, Rev 8) | gauntletgr8.zip, gauntlet.zip | gauntletgr8.rom |
| Gauntlet (Japanese, Rev 12) | gauntletj12.zip, gauntlet.zip | gauntletj12.rom |
| Gauntlet (Japanese, Rev 13) | gauntletj.zip, gauntlet.zip | gauntletj.rom |
| Gauntlet (Rev 1) | gauntletr1.zip, gauntlet.zip | gauntletr1.rom |
| Gauntlet (Rev 2) | gauntletr2.zip, gauntlet.zip | gauntletr2.rom |
| Gauntlet (Rev 4) | gauntletr4.zip, gauntlet.zip | gauntletr4.rom |
| Gauntlet (Rev 5) | gauntletr5.zip, gauntlet.zip | gauntletr5.rom |
| Gauntlet (Rev 7) | gauntletr7.zip, gauntlet.zip | gauntletr7.rom |
| Gauntlet (Rev 9) | gauntletr9.zip, gauntlet.zip | gauntletr9.rom |
| Gauntlet (Spanish, Rev 15) | gauntlets.zip, gauntlet.zip | gauntlets.rom |
| Gauntlet II | gaunt2.zip | gaunt2.rom |
| Gauntlet II (2 Players, German) | gaunt22pg.zip, gaunt2.zip | gaunt22pg.rom |
| Gauntlet II (2 Players, Rev 1) | gaunt22p1.zip, gaunt2.zip | gaunt22p1.rom |
| Gauntlet II (2 Players, Rev 2) | gaunt22p.zip, gaunt2.zip | gaunt22p.rom |
| Gauntlet II (German) | gaunt2g.zip, gaunt2.zip | gaunt2g.rom |
| Guts N' Glory | guts.zip | guts.rom |
| Indiana Jones And The Temple Of Doom | indytemp.zip, atarisy1.zip | indytemp.rom |
| Indiana Jones And The Temple Of Doom (Cocktail) | indytempc.zip, indytemp.zip, atarisy1.zip | indytempc.rom |
| Indiana Jones And The Temple Of Doom (German) | indytempd.zip, indytemp.zip, atarisy1.zip | indytempd.rom |
| Indiana Jones And The Temple Of Doom (Set 2) | indytemp2.zip, indytemp.zip, atarisy1.zip | indytemp2.rom |
| Indiana Jones And The Temple Of Doom (Set 3) | indytemp3.zip, indytemp.zip, atarisy1.zip | indytemp3.rom |
| Indiana Jones And The Temple Of Doom (Set 4) | indytemp4.zip, indytemp.zip, atarisy1.zip | indytemp4.rom |
| Klax | klax.zip | klax.rom |
| Klax (Germany, Version 2) | klaxd2.zip, klax.zip | klaxd2.rom |
| Klax (Japan, Version 3) | klaxj3.zip, klax.zip | klaxj3.rom |
| Klax (Japan, Version 4) | klaxj4.zip, klax.zip | klaxj4.rom |
| Klax (Prototype Set 1) | klaxp1.zip, klax.zip | klaxp1.rom |
| Klax (Prototype Set 2) | klaxp2.zip, klax.zip | klaxp2.rom |
| Klax (Version 4) | klax4.zip, klax.zip | klax4.rom |
| Klax (Version 5) | klax5.zip, klax.zip | klax5.rom |
| Marble Madness | marble.zip, atarisy1.zip | marble.rom |
| Marble Madness (Set 2) | marble2.zip, marble.zip, atarisy1.zip | marble2.rom |
| Marble Madness (Set 3) | marble3.zip, marble.zip, atarisy1.zip | marble3.rom |
| Marble Madness (Set 4) | marble4.zip, marble.zip, atarisy1.zip | marble4.rom |
| Marble Madness (Set 5 - LSI Cartridge) | marble5.zip, marble.zip, atarisy1.zip | marble5.rom |
| Peter Pack Rat | peterpak.zip, atarisy1.zip | peterpak.rom |
| Road Blasters | roadblst.zip, atarisy1.zip | roadblst.rom |
| Road Blasters (Cockpit, German, Rev 1) | roadblstcg.zip, roadblst.zip, atarisy1.zip | roadblstcg.rom |
| Road Blasters (Cockpit, Rev 1) | roadblstc1.zip, roadblst.zip, atarisy1.zip | roadblstc1.rom |
| Road Blasters (Cockpit, Rev 2) | roadblstc.zip, roadblst.zip, atarisy1.zip | roadblstc.rom |
| Road Blasters (Upright, German, Rev ) | roadblstgu.zip, roadblst.zip, atarisy1.zip | roadblstgu.rom |
| Road Blasters (Upright, German, Rev 1) | roadblstg1.zip, roadblst.zip, atarisy1.zip | roadblstg1.rom |
| Road Blasters (Upright, German, Rev 2) | roadblstg2.zip, roadblst.zip, atarisy1.zip | roadblstg2.rom |
| Road Blasters (Upright, German, Rev 3) | roadblstg.zip, roadblst.zip, atarisy1.zip | roadblstg.rom |
| Road Blasters (Upright, Rev 1) | roadblst1.zip, roadblst.zip, atarisy1.zip | roadblst1.rom |
| Road Blasters (Upright, Rev 2) | roadblst2.zip, roadblst.zip, atarisy1.zip | roadblst2.rom |
| Road Blasters (Upright, Rev 3) | roadblst3.zip, roadblst.zip, atarisy1.zip | roadblst3.rom |
| Road Runner | roadrunn.zip, atarisy1.zip | roadrunn.rom |
| Road Runner (Rev 1) | roadrunn1.zip, roadrunn.zip, atarisy1.zip | roadrunn1.rom |
| Road Runner (Rev 1+) | roadrunn2.zip, roadrunn.zip, atarisy1.zip | roadrunn2.rom |
| Skull & Crossbones | skullxbo.zip | skullxbo.rom |
| Skull & Crossbones (Rev 1) | skullxbo1.zip, skullxbo.zip | skullxbo1.rom |
| Skull & Crossbones (Rev 2) | skullxbo2.zip, skullxbo.zip | skullxbo2.rom |
| Skull & Crossbones (Rev 3) | skullxbo3.zip, skullxbo.zip | skullxbo3.rom |
| Skull & Crossbones (Rev 4) | skullxbo4.zip, skullxbo.zip | skullxbo4.rom |
| Vindicators | vindictr.zip | vindictr.rom |
| Vindicators (Europe, Rev 3) | vindictre3.zip, vindictr.zip | vindictre3.rom |
| Vindicators (Europe, Rev 4) | vindictre4.zip, vindictr.zip | vindictre4.rom |
| Vindicators (Europe, Rev 5) | vindictre.zip, vindictr.zip | vindictre.rom |
| Vindicators (German, Rev 1) | vindictrg.zip, vindictr.zip | vindictrg.rom |
| Vindicators (Rev 1) | vindictr1.zip, vindictr.zip | vindictr1.rom |
| Vindicators (Rev 2) | vindictr2.zip, vindictr.zip | vindictr2.rom |
| Vindicators (Rev 4) | vindictr4.zip, vindictr.zip | vindictr4.rom |
| Vindicators Part II | vindctr2.zip | vindctr2.rom |
| Vindicators Part II (Rev 1) | vindctr2r1.zip, vindctr2.zip | vindctr2r1.rom |
| Vindicators Part II (Rev 2) | vindctr2r2.zip, vindctr2.zip | vindctr2r2.rom |
| Xybots | xybots.zip | xybots.rom |
| Xybots (French, Rev 3) | xybotsf.zip, xybots.zip | xybotsf.rom |
| Xybots (German, Rev 3) | xybotsg.zip, xybots.zip | xybotsg.rom |
| Xybots (Rev 0) | xybots0.zip, xybots.zip | xybots0.rom |
| Xybots (Rev 1) | xybots1.zip, xybots.zip | xybots1.rom |

## Developer information and credits

- Atari68K arcade core: **RodimusFVC** ([Arcade-Atari68K_MiSTer](https://github.com/RodimusFVC/Arcade-Atari68K_MiSTer)). Released on Pocket with his permission. [Tip him on Ko-fi](https://ko-fi.com/rodimusfvc).
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Chip cores and their upstream authors: see [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) · [Release receipt](RELEASE_RECEIPT.json) · [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

<a href="https://discord.gg/epjZXhukK"><img src="../docs/assets/slop-goblin.svg" alt="Join Slop Goblins on Discord" width="54"></a>

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
