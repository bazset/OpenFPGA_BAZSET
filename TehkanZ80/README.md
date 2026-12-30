<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#tehkanz80"><img src="../docs/assets/arcade/tehkanz80/marquee-color.jpg" alt="Tehkan Z80 Multicore marquee" width="800"></a>

# Tehkan Z80 Multicore

**Tehkan / Tecmo - 1983-1989 - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/TehkanZ80/TehkanZ80_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/TehkanZ80/BAZSET_TehkanZ80_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Bomb Jack, Star Force, Rygar, Solomon's Key, Silk Worm and more Tehkan / Tecmo Z80 arcade boards in one Arcade Multi core with 61 selectable sets. Pick a set from the list when you open the core. Vertical games keep their shape.

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 61 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/aafootb"><img src="../docs/assets/references/tehkan_z80/mame/aafootb.png" alt="All American Football (Tecmo, Japan) — original arcade gameplay screenshot" width="220"></a><br><b>All American Football (Tecmo, Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/aafootb">MAME set: aafootb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rygarj"><img src="../docs/assets/references/tehkan_z80/mame/rygarj.png" alt="Argus No Senshi (Japan Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Argus No Senshi (Japan Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rygarj">MAME set: rygarj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rygarj2"><img src="../docs/assets/references/tehkan_z80/mame/rygarj2.png" alt="Argus No Senshi (Japan Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Argus No Senshi (Japan Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rygarj2">MAME set: rygarj2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/backfirt"><img src="../docs/assets/references/tehkan_z80/mame/backfirt.png" alt="Back Fire — original arcade gameplay screenshot" width="220"></a><br><b>Back Fire</b><br><a href="https://data.spludlow.co.uk/mame/machine/backfirt">MAME set: backfirt</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/backfirtb"><img src="../docs/assets/references/tehkan_z80/mame/backfirtb.png" alt="Back Fire (Tecmo, Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Back Fire (Tecmo, Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/backfirtb">MAME set: backfirtb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/baluba"><img src="../docs/assets/references/tehkan_z80/mame/baluba.png" alt="Baluba-Louk No Densetsu — original arcade gameplay screenshot" width="220"></a><br><b>Baluba-Louk No Densetsu</b><br><a href="https://data.spludlow.co.uk/mame/machine/baluba">MAME set: baluba</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bombjack"><img src="../docs/assets/references/tehkan_z80/mame/bombjack.png" alt="Bomb Jack — original arcade gameplay screenshot" width="220"></a><br><b>Bomb Jack</b><br><a href="https://data.spludlow.co.uk/mame/machine/bombjack">MAME set: bombjack</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bombjackbl"><img src="../docs/assets/references/tehkan_z80/mame/bombjackbl.png" alt="Bomb Jack (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Bomb Jack (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/bombjackbl">MAME set: bombjackbl</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bombjack2"><img src="../docs/assets/references/tehkan_z80/mame/bombjack2.png" alt="Bomb Jack (Earlier) — original arcade gameplay screenshot" width="220"></a><br><b>Bomb Jack (Earlier)</b><br><a href="https://data.spludlow.co.uk/mame/machine/bombjack2">MAME set: bombjack2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bombjackt"><img src="../docs/assets/references/tehkan_z80/mame/bombjackt.png" alt="Bomb Jack (Tecfri, Spain) — original arcade gameplay screenshot" width="220"></a><br><b>Bomb Jack (Tecfri, Spain)</b><br><a href="https://data.spludlow.co.uk/mame/machine/bombjackt">MAME set: bombjackt</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/calorie"><img src="../docs/assets/references/tehkan_z80/mame/calorie.png" alt="Calorie Kun Vs Moguranian — original arcade gameplay screenshot" width="220"></a><br><b>Calorie Kun Vs Moguranian</b><br><a href="https://data.spludlow.co.uk/mame/machine/calorie">MAME set: calorie</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/calorieb"><img src="../docs/assets/references/tehkan_z80/mame/calorieb.png" alt="Calorie Kun Vs Moguranian (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Calorie Kun Vs Moguranian (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/calorieb">MAME set: calorieb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/eurogael"><img src="../docs/assets/references/tehkan_z80/mame/eurogael.png" alt="Euro League (Gaelco Bootleg, Modular System) — original arcade gameplay screenshot" width="220"></a><br><b>Euro League (Gaelco Bootleg, Modular System)</b><br><a href="https://data.spludlow.co.uk/mame/machine/eurogael">MAME set: eurogael</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90b1"><img src="../docs/assets/references/tehkan_z80/mame/twcup90b1.png" alt="Euro League (Italian Hack Of Tecmo World Cup &#x27;90, Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Euro League (Italian Hack Of Tecmo World Cup &#x27;90, Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90b1">MAME set: twcup90b1</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90ba"><img src="../docs/assets/references/tehkan_z80/mame/twcup90ba.png" alt="Euro League (Italian Hack Of Tecmo World Cup &#x27;90, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Euro League (Italian Hack Of Tecmo World Cup &#x27;90, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90ba">MAME set: twcup90ba</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90b3"><img src="../docs/assets/references/tehkan_z80/mame/twcup90b3.png" alt="Euro League (Italian Hack Of Tecmo World Cup &#x27;90, Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Euro League (Italian Hack Of Tecmo World Cup &#x27;90, Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90b3">MAME set: twcup90b3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gemini"><img src="../docs/assets/references/tehkan_z80/mame/gemini.png" alt="Gemini Wing — original arcade gameplay screenshot" width="220"></a><br><b>Gemini Wing</b><br><a href="https://data.spludlow.co.uk/mame/machine/gemini">MAME set: gemini</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/geminib"><img src="../docs/assets/references/tehkan_z80/mame/geminib.png" alt="Gemini Wing (Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Gemini Wing (Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/geminib">MAME set: geminib</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/geminij"><img src="../docs/assets/references/tehkan_z80/mame/geminij.png" alt="Gemini Wing (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Gemini Wing (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/geminij">MAME set: geminij</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/gridiron"><img src="../docs/assets/references/tehkan_z80/mame/gridiron.png" alt="Gridiron Fight — original arcade gameplay screenshot" width="220"></a><br><b>Gridiron Fight</b><br><a href="https://data.spludlow.co.uk/mame/machine/gridiron">MAME set: gridiron</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lvcards"><img src="../docs/assets/references/tehkan_z80/mame/lvcards.png" alt="Lovely Cards — original arcade gameplay screenshot" width="220"></a><br><b>Lovely Cards</b><br><a href="https://data.spludlow.co.uk/mame/machine/lvcards">MAME set: lvcards</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lvcardsa"><img src="../docs/assets/references/tehkan_z80/mame/lvcardsa.png" alt="Lovely Cards (Encrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Lovely Cards (Encrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/lvcardsa">MAME set: lvcardsa</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/lvpoker"><img src="../docs/assets/references/tehkan_z80/mame/lvpoker.png" alt="Lovely Poker — original arcade gameplay screenshot" width="220"></a><br><b>Lovely Poker</b><br><a href="https://data.spludlow.co.uk/mame/machine/lvpoker">MAME set: lvpoker</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/megaforcu"><img src="../docs/assets/references/tehkan_z80/mame/megaforcu.png" alt="Mega Force (US) — original arcade gameplay screenshot" width="220"></a><br><b>Mega Force (US)</b><br><a href="https://data.spludlow.co.uk/mame/machine/megaforcu">MAME set: megaforcu</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/megaforc"><img src="../docs/assets/references/tehkan_z80/mame/megaforc.png" alt="Mega Force (World) — original arcade gameplay screenshot" width="220"></a><br><b>Mega Force (World)</b><br><a href="https://data.spludlow.co.uk/mame/machine/megaforc">MAME set: megaforc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pac90"><img src="../docs/assets/references/tehkan_z80/mame/pac90.png" alt="Pac-Man (Bootleg On World Cup &#x27;90 Hardware) — original arcade gameplay screenshot" width="220"></a><br><b>Pac-Man (Bootleg On World Cup &#x27;90 Hardware)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pac90">MAME set: pac90</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pbaction"><img src="../docs/assets/references/tehkan_z80/mame/pbaction.png" alt="Pinball Action — original arcade gameplay screenshot" width="220"></a><br><b>Pinball Action</b><br><a href="https://data.spludlow.co.uk/mame/machine/pbaction">MAME set: pbaction</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pbaction2"><img src="../docs/assets/references/tehkan_z80/mame/pbaction2.png" alt="Pinball Action (Set 2, Encrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Pinball Action (Set 2, Encrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pbaction2">MAME set: pbaction2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pbaction3"><img src="../docs/assets/references/tehkan_z80/mame/pbaction3.png" alt="Pinball Action (Set 3, Encrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Pinball Action (Set 3, Encrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pbaction3">MAME set: pbaction3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pbaction4"><img src="../docs/assets/references/tehkan_z80/mame/pbaction4.png" alt="Pinball Action (Set 4, Encrypted) — original arcade gameplay screenshot" width="220"></a><br><b>Pinball Action (Set 4, Encrypted)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pbaction4">MAME set: pbaction4</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pbactiont"><img src="../docs/assets/references/tehkan_z80/mame/pbactiont.png" alt="Pinball Action (Tecfri, With External Display) — original arcade gameplay screenshot" width="220"></a><br><b>Pinball Action (Tecfri, With External Display)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pbactiont">MAME set: pbactiont</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pbactiont2"><img src="../docs/assets/references/tehkan_z80/mame/pbactiont2.png" alt="Pinball Action (Tecfri, Without External Display) — original arcade gameplay screenshot" width="220"></a><br><b>Pinball Action (Tecfri, Without External Display)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pbactiont2">MAME set: pbactiont2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ponttehk"><img src="../docs/assets/references/tehkan_z80/mame/ponttehk.png" alt="Pontoon — original arcade gameplay screenshot" width="220"></a><br><b>Pontoon</b><br><a href="https://data.spludlow.co.uk/mame/machine/ponttehk">MAME set: ponttehk</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rygar"><img src="../docs/assets/references/tehkan_z80/mame/rygar.png" alt="Rygar — original arcade gameplay screenshot" width="220"></a><br><b>Rygar</b><br><a href="https://data.spludlow.co.uk/mame/machine/rygar">MAME set: rygar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rygar2"><img src="../docs/assets/references/tehkan_z80/mame/rygar2.png" alt="Rygar (US Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Rygar (US Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rygar2">MAME set: rygar2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/rygar3"><img src="../docs/assets/references/tehkan_z80/mame/rygar3.png" alt="Rygar (US Set 3 Old Version) — original arcade gameplay screenshot" width="220"></a><br><b>Rygar (US Set 3 Old Version)</b><br><a href="https://data.spludlow.co.uk/mame/machine/rygar3">MAME set: rygar3</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/senjyo"><img src="../docs/assets/references/tehkan_z80/mame/senjyo.png" alt="Senjyo — original arcade gameplay screenshot" width="220"></a><br><b>Senjyo</b><br><a href="https://data.spludlow.co.uk/mame/machine/senjyo">MAME set: senjyo</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/silkworm"><img src="../docs/assets/references/tehkan_z80/mame/silkworm.png" alt="Silk Worm — original arcade gameplay screenshot" width="220"></a><br><b>Silk Worm</b><br><a href="https://data.spludlow.co.uk/mame/machine/silkworm">MAME set: silkworm</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/silkwormb"><img src="../docs/assets/references/tehkan_z80/mame/silkwormb.png" alt="Silk Worm (Bootleg, Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Silk Worm (Bootleg, Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/silkwormb">MAME set: silkwormb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/silkwormb2"><img src="../docs/assets/references/tehkan_z80/mame/silkwormb2.png" alt="Silk Worm (Bootleg, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Silk Worm (Bootleg, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/silkwormb2">MAME set: silkwormb2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/silkwormj"><img src="../docs/assets/references/tehkan_z80/mame/silkwormj.png" alt="Silk Worm (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Silk Worm (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/silkwormj">MAME set: silkwormj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/silkwormp"><img src="../docs/assets/references/tehkan_z80/mame/silkwormp.png" alt="Silk Worm (Prototype) — original arcade gameplay screenshot" width="220"></a><br><b>Silk Worm (Prototype)</b><br><a href="https://data.spludlow.co.uk/mame/machine/silkwormp">MAME set: silkwormp</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/solomonj"><img src="../docs/assets/references/tehkan_z80/mame/solomonj.png" alt="Solomon No Kagi (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Solomon No Kagi (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/solomonj">MAME set: solomonj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/solomon"><img src="../docs/assets/references/tehkan_z80/mame/solomon.png" alt="Solomon&#x27;s Key — original arcade gameplay screenshot" width="220"></a><br><b>Solomon&#x27;s Key</b><br><a href="https://data.spludlow.co.uk/mame/machine/solomon">MAME set: solomon</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/starforc"><img src="../docs/assets/references/tehkan_z80/mame/starforc.png" alt="Star Force — original arcade gameplay screenshot" width="220"></a><br><b>Star Force</b><br><a href="https://data.spludlow.co.uk/mame/machine/starforc">MAME set: starforc</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/starforcb"><img src="../docs/assets/references/tehkan_z80/mame/starforcb.png" alt="Star Force (Encrypted, Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Star Force (Encrypted, Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/starforcb">MAME set: starforcb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/starforce"><img src="../docs/assets/references/tehkan_z80/mame/starforce.png" alt="Star Force (Encrypted, Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Star Force (Encrypted, Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/starforce">MAME set: starforce</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/starforca"><img src="../docs/assets/references/tehkan_z80/mame/starforca.png" alt="Star Force (Encrypted, Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Star Force (Encrypted, Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/starforca">MAME set: starforca</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90"><img src="../docs/assets/references/tehkan_z80/mame/twcup90.png" alt="Tecmo World Cup &#x27;90 — original arcade gameplay screenshot" width="220"></a><br><b>Tecmo World Cup &#x27;90</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90">MAME set: twcup90</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90a"><img src="../docs/assets/references/tehkan_z80/mame/twcup90a.png" alt="Tecmo World Cup &#x27;90 (Europe Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Tecmo World Cup &#x27;90 (Europe Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90a">MAME set: twcup90a</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90b"><img src="../docs/assets/references/tehkan_z80/mame/twcup90b.png" alt="Tecmo World Cup &#x27;90 (Europe Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Tecmo World Cup &#x27;90 (Europe Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90b">MAME set: twcup90b</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90c"><img src="../docs/assets/references/tehkan_z80/mame/twcup90c.png" alt="Tecmo World Cup &#x27;90 (Europe Set 3) — original arcade gameplay screenshot" width="220"></a><br><b>Tecmo World Cup &#x27;90 (Europe Set 3)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90c">MAME set: twcup90c</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90t"><img src="../docs/assets/references/tehkan_z80/mame/twcup90t.png" alt="Tecmo World Cup &#x27;90 (Trackball Set 1) — original arcade gameplay screenshot" width="220"></a><br><b>Tecmo World Cup &#x27;90 (Trackball Set 1)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90t">MAME set: twcup90t</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/teedoff"><img src="../docs/assets/references/tehkan_z80/mame/teedoff.png" alt="Tee&#x27;d Off — original arcade gameplay screenshot" width="220"></a><br><b>Tee&#x27;d Off</b><br><a href="https://data.spludlow.co.uk/mame/machine/teedoff">MAME set: teedoff</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/teedoffj"><img src="../docs/assets/references/tehkan_z80/mame/teedoffj.png" alt="Tee&#x27;d Off (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Tee&#x27;d Off (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/teedoffj">MAME set: teedoffj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tehkanwc"><img src="../docs/assets/references/tehkan_z80/mame/tehkanwc.png" alt="Tehkan World Cup — original arcade gameplay screenshot" width="220"></a><br><b>Tehkan World Cup</b><br><a href="https://data.spludlow.co.uk/mame/machine/tehkanwc">MAME set: tehkanwc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tehkanwch"><img src="../docs/assets/references/tehkan_z80/mame/tehkanwch.png" alt="Tehkan World Cup (1986 Year Hack) — original arcade gameplay screenshot" width="220"></a><br><b>Tehkan World Cup (1986 Year Hack)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tehkanwch">MAME set: tehkanwch</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tehkanwcb"><img src="../docs/assets/references/tehkan_z80/mame/tehkanwcb.png" alt="Tehkan World Cup (Set 2, Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Tehkan World Cup (Set 2, Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tehkanwcb">MAME set: tehkanwcb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tehkanwcd"><img src="../docs/assets/references/tehkan_z80/mame/tehkanwcd.png" alt="Tehkan World Cup (Set 4, Earlier) — original arcade gameplay screenshot" width="220"></a><br><b>Tehkan World Cup (Set 4, Earlier)</b><br><a href="https://data.spludlow.co.uk/mame/machine/tehkanwcd">MAME set: tehkanwcd</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90bb"><img src="../docs/assets/references/tehkan_z80/mame/twcup90bb.png" alt="World Cup &#x27;90 (European Hack, Different Title) — original arcade gameplay screenshot" width="220"></a><br><b>World Cup &#x27;90 (European Hack, Different Title)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90bb">MAME set: twcup90bb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/twcup90b2"><img src="../docs/assets/references/tehkan_z80/mame/twcup90b2.png" alt="Worldcup &#x27;90 (Hack) — original arcade gameplay screenshot" width="220"></a><br><b>Worldcup &#x27;90 (Hack)</b><br><a href="https://data.spludlow.co.uk/mame/machine/twcup90b2">MAME set: twcup90b2</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- **Tehkan became Tecmo:** the company changed its name in January 1986 ([Wikipedia](https://en.wikipedia.org/wiki/Tecmo)).
- **One designer, two classics:** Michitaka Tsuruta created both Bomb Jack and Solomon's Key ([Game Developer](https://www.gamedeveloper.com/design/michitaka-tsuruta-a-history-of-tecmo-and-classic-platform-puzzlers)).
- **Another name:** Rygar first came out in Japan as Argus no Senshi, "Warrior of Argus" ([Wikipedia](https://en.wikipedia.org/wiki/Rygar)).

## Playing tips

- **Pontoon:** the first boot asks for a clear. Hold Select + L1 + R1.
- **Bomb Jack:** collecting the lit bombs in order is where the big bonus is.
- **Rygar:** the Diskarmor can strike above you as well as ahead.

## Inside the arcade hardware

Z80-based boards from Tehkan and Tecmo, with AY-3-8910, SN76489, YM3526, YM3812, YM2203, YM2608 and MSM5205 sound depending on the game. The core uses five bitstreams and picks the right one for each game.

<a name="play-controls"></a>

## Pocket controls

| Pocket | Arcade |
|---|---|
| D-pad | Move (trackball in Tehkan World Cup, Gridiron Fight and Tee'd Off; docked left stick also works) |
| A / B / X | Buttons 1, 2 and 3 |
| Select | Coin |
| Start | 1 player start |
| R1 | 2 player start |

**Pinball Action:** A right flipper, B left flipper, X ball start, Y shake.

**Lovely Cards / Lovely Poker:** D-pad left, up, right = Hold 2, 3, 4; down = Cancel / Take Score; A Deal / Double; B Bet; X Black; Y Red; L1 Hold 1; R1 Hold 5. Select + X + Y opens Service Mode.

**Pontoon:** A Hit, B Stand, X Bonus Game, Y Use Credit, R1 Remove Credit.

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/TehkanZ80/TehkanZ80_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_TehkanZ80_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/tehkanz80/common/`.
4. Open openFPGA > Arcade Multi > Tehkan Z80 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested on Analogue Pocket; timing passes; not every set individually verified on hardware; Silk Worm (World, Conversion) is not included; trackball games use the D-pad or a docked left stick; no save file, so high scores are not kept; no mouse, screen flip or cabinet artwork; no DIP switch menu; player 2 not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Use MAME 0.289 archives; YM2608 games also need `ym2608.zip`.

| Game | MAME archives | Pocket output |
|---|---|---|
| Back Fire | backfirt.zip | backfirt.rom |
| Baluba-Louk No Densetsu | baluba.zip | baluba.rom |
| Bomb Jack | bombjack.zip | bombjack.rom |
| Calorie Kun Vs Moguranian | calorie.zip | calorie.rom |
| Gemini Wing | gemini.zip | gemini.rom |
| Gridiron Fight | gridiron.zip | gridiron.rom |
| Lovely Cards | lvcards.zip | lvcards.rom |
| Pinball Action | pbaction.zip | pbaction.rom |
| Pontoon | ponttehk.zip | ponttehk.rom |
| Rygar | rygar.zip | rygar.rom |
| Senjyo | senjyo.zip | senjyo.rom |
| Silk Worm | silkworm.zip | silkworm.rom |
| Solomon's Key | solomon.zip | solomon.rom |
| Star Force | starforc.zip | starforc.rom |
| Tecmo World Cup '90 | twcup90.zip, ym2608.zip | twcup90.rom |
| Tee'd Off | teedoff.zip | teedoff.rom |
| Tehkan World Cup | tehkanwc.zip | tehkanwc.rom |
| Back Fire (Tecmo, Bootleg) | backfirtb.zip, backfirt.zip | backfirtb.rom |
| Bomb Jack (Bootleg) | bombjackbl.zip, bombjack.zip | bombjackbl.rom |
| Bomb Jack (Earlier) | bombjack2.zip, bombjack.zip | bombjack2.rom |
| Bomb Jack (Tecfri, Spain) | bombjackt.zip, bombjack.zip | bombjackt.rom |
| Calorie Kun Vs Moguranian (Bootleg) | calorieb.zip, calorie.zip | calorieb.rom |
| Gemini Wing (Bootleg) | geminib.zip, gemini.zip | geminib.rom |
| Gemini Wing (Japan) | geminij.zip, gemini.zip | geminij.rom |
| All American Football (Tecmo, Japan) | aafootb.zip, gridiron.zip | aafootb.rom |
| Lovely Cards (Encrypted) | lvcardsa.zip, lvcards.zip | lvcardsa.rom |
| Lovely Poker | lvpoker.zip, lvcards.zip | lvpoker.rom |
| Pinball Action (Set 2, Encrypted) | pbaction2.zip, pbaction.zip | pbaction2.rom |
| Pinball Action (Set 3, Encrypted) | pbaction3.zip, pbaction.zip | pbaction3.rom |
| Pinball Action (Set 4, Encrypted) | pbaction4.zip, pbaction.zip | pbaction4.rom |
| Pinball Action (Tecfri, With External Display) | pbactiont.zip, pbaction.zip | pbactiont.rom |
| Pinball Action (Tecfri, Without External Display) | pbactiont2.zip, pbaction.zip | pbactiont2.rom |
| Pac-Man (Bootleg On World Cup '90 Hardware) | pac90.zip, puckman.zip, ym2608.zip | pac90.rom |
| Argus No Senshi (Japan Set 1) | rygarj.zip, rygar.zip | rygarj.rom |
| Argus No Senshi (Japan Set 2) | rygarj2.zip, rygar.zip | rygarj2.rom |
| Rygar (US Set 2) | rygar2.zip, rygar.zip | rygar2.rom |
| Rygar (US Set 3 Old Version) | rygar3.zip, rygar.zip | rygar3.rom |
| Silk Worm (Bootleg, Set 1) | silkwormb.zip, silkworm.zip | silkwormb.rom |
| Silk Worm (Bootleg, Set 2) | silkwormb2.zip, silkworm.zip | silkwormb2.rom |
| Silk Worm (Japan) | silkwormj.zip, silkworm.zip | silkwormj.rom |
| Silk Worm (Prototype) | silkwormp.zip, silkworm.zip | silkwormp.rom |
| Solomon No Kagi (Japan) | solomonj.zip, solomon.zip | solomonj.rom |
| Mega Force (US) | megaforcu.zip, starforc.zip | megaforcu.rom |
| Mega Force (World) | megaforc.zip, starforc.zip | megaforc.rom |
| Star Force (Encrypted, Bootleg) | starforcb.zip, starforc.zip | starforcb.rom |
| Star Force (Encrypted, Set 1) | starforce.zip, starforc.zip | starforce.rom |
| Star Force (Encrypted, Set 2) | starforca.zip, starforc.zip | starforca.rom |
| Euro League (Gaelco Bootleg, Modular System) | eurogael.zip, twcup90.zip | eurogael.rom |
| Euro League (Italian Hack Of Tecmo World Cup '90, Set 1) | twcup90b1.zip, twcup90.zip | twcup90b1.rom |
| Euro League (Italian Hack Of Tecmo World Cup '90, Set 2) | twcup90ba.zip, twcup90.zip | twcup90ba.rom |
| Euro League (Italian Hack Of Tecmo World Cup '90, Set 3) | twcup90b3.zip, twcup90.zip | twcup90b3.rom |
| Tecmo World Cup '90 (Europe Set 1) | twcup90a.zip, twcup90.zip, ym2608.zip | twcup90a.rom |
| Tecmo World Cup '90 (Europe Set 2) | twcup90b.zip, twcup90.zip, ym2608.zip | twcup90b.rom |
| Tecmo World Cup '90 (Europe Set 3) | twcup90c.zip, twcup90.zip, ym2608.zip | twcup90c.rom |
| Tecmo World Cup '90 (Trackball Set 1) | twcup90t.zip, twcup90.zip, ym2608.zip | twcup90t.rom |
| World Cup '90 (European Hack, Different Title) | twcup90bb.zip, twcup90.zip | twcup90bb.rom |
| Worldcup '90 (Hack) | twcup90b2.zip, twcup90.zip | twcup90b2.rom |
| Tee'd Off (Japan) | teedoffj.zip, teedoff.zip | teedoffj.rom |
| Tehkan World Cup (1986 Year Hack) | tehkanwch.zip, tehkanwc.zip | tehkanwch.rom |
| Tehkan World Cup (Set 2, Bootleg) | tehkanwcb.zip, tehkanwc.zip | tehkanwcb.rom |
| Tehkan World Cup (Set 4, Earlier) | tehkanwcd.zip, tehkanwc.zip | tehkanwcd.rom |

## Credits

- Original FPGA core: **Rodimus (RodimusFVC)** ([Arcade-TehkanZ80_MiSTer](https://github.com/RodimusFVC/Arcade-TehkanZ80_MiSTer)). [Tip him on Ko-fi](https://ko-fi.com/rodimusfvc).
- Thanks to the **MAME team** for the hardware reference.
- Analogue Pocket port and Windows ROM Builder: **BAZSET**.
- Licence texts are in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
