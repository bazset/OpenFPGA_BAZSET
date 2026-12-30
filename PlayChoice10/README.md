<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#playchoice10"><img src="../docs/assets/arcade/playchoice10/marquee-color.jpg" alt="PlayChoice-10 Multicore marquee" width="800"></a>

# PlayChoice-10 Multicore

**Nintendo PlayChoice-10 - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PlayChoice10/PlayChoice10_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PlayChoice10/BAZSET_PlayChoice10_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Nintendo's PlayChoice-10 arcade cabinet on Analogue Pocket: 56 game sets in one Arcade Multi core, from Super Mario Bros. to Duck Hunt and Punch-Out!!. Owner-tested. Pick a game from the core settings menu with **Arcade Game**.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 56 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_1942"><img src="../docs/assets/references/play_choice10/mame/pc_1942.png" alt="1942 — original arcade gameplay screenshot" width="220"></a><br><b>1942</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_1942">MAME set: pc_1942</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_bfght"><img src="../docs/assets/references/play_choice10/mame/pc_bfght.png" alt="Balloon Fight — original arcade gameplay screenshot" width="220"></a><br><b>Balloon Fight</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_bfght">MAME set: pc_bfght</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_bball"><img src="../docs/assets/references/play_choice10/mame/pc_bball.png" alt="Baseball — original arcade gameplay screenshot" width="220"></a><br><b>Baseball</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_bball">MAME set: pc_bball</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_bstar"><img src="../docs/assets/references/play_choice10/mame/pc_bstar.png" alt="Baseball Stars- Be A Champ! — original arcade gameplay screenshot" width="220"></a><br><b>Baseball Stars- Be A Champ!</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_bstar">MAME set: pc_bstar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_bload"><img src="../docs/assets/references/play_choice10/mame/pc_bload.png" alt="Bases Loaded — original arcade gameplay screenshot" width="220"></a><br><b>Bases Loaded</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_bload">MAME set: pc_bload</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_cshwk"><img src="../docs/assets/references/play_choice10/mame/pc_cshwk.png" alt="Captain Sky Hawk — original arcade gameplay screenshot" width="220"></a><br><b>Captain Sky Hawk</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_cshwk">MAME set: pc_cshwk</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_cvnia"><img src="../docs/assets/references/play_choice10/mame/pc_cvnia.png" alt="Castlevania — original arcade gameplay screenshot" width="220"></a><br><b>Castlevania</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_cvnia">MAME set: pc_cvnia</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_rrngr"><img src="../docs/assets/references/play_choice10/mame/pc_rrngr.png" alt="Chip&#x27;n Dale- Rescue Rangers — original arcade gameplay screenshot" width="220"></a><br><b>Chip&#x27;n Dale- Rescue Rangers</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_rrngr">MAME set: pc_rrngr</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_cntra"><img src="../docs/assets/references/play_choice10/mame/pc_cntra.png" alt="Contra — original arcade gameplay screenshot" width="220"></a><br><b>Contra</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_cntra">MAME set: pc_cntra</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_ddrgn"><img src="../docs/assets/references/play_choice10/mame/pc_ddrgn.png" alt="Double Dragon — original arcade gameplay screenshot" width="220"></a><br><b>Double Dragon</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_ddrgn">MAME set: pc_ddrgn</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_dbldr"><img src="../docs/assets/references/play_choice10/mame/pc_dbldr.png" alt="Double Dribble — original arcade gameplay screenshot" width="220"></a><br><b>Double Dribble</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_dbldr">MAME set: pc_dbldr</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_drmro"><img src="../docs/assets/references/play_choice10/mame/pc_drmro.png" alt="Dr. Mario — original arcade gameplay screenshot" width="220"></a><br><b>Dr. Mario</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_drmro">MAME set: pc_drmro</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_duckh"><img src="../docs/assets/references/play_choice10/mame/pc_duckh.png" alt="Duck Hunt — original arcade gameplay screenshot" width="220"></a><br><b>Duck Hunt</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_duckh">MAME set: pc_duckh</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_ebike"><img src="../docs/assets/references/play_choice10/mame/pc_ebike.png" alt="Excitebike — original arcade gameplay screenshot" width="220"></a><br><b>Excitebike</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_ebike">MAME set: pc_ebike</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_gntlt"><img src="../docs/assets/references/play_choice10/mame/pc_gntlt.png" alt="Gauntlet — original arcade gameplay screenshot" width="220"></a><br><b>Gauntlet</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_gntlt">MAME set: pc_gntlt</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_golf"><img src="../docs/assets/references/play_choice10/mame/pc_golf.png" alt="Golf — original arcade gameplay screenshot" width="220"></a><br><b>Golf</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_golf">MAME set: pc_golf</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_grdus"><img src="../docs/assets/references/play_choice10/mame/pc_grdus.png" alt="Gradius — original arcade gameplay screenshot" width="220"></a><br><b>Gradius</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_grdus">MAME set: pc_grdus</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_grdue"><img src="../docs/assets/references/play_choice10/mame/pc_grdue.png" alt="Gradius (PlayChoice-10, Older) — original arcade gameplay screenshot" width="220"></a><br><b>Gradius (PlayChoice-10, Older)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_grdue">MAME set: pc_grdue</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_hgaly"><img src="../docs/assets/references/play_choice10/mame/pc_hgaly.png" alt="Hogan&#x27;s Alley — original arcade gameplay screenshot" width="220"></a><br><b>Hogan&#x27;s Alley</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_hgaly">MAME set: pc_hgaly</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_kngfu"><img src="../docs/assets/references/play_choice10/mame/pc_kngfu.png" alt="Kung Fu — original arcade gameplay screenshot" width="220"></a><br><b>Kung Fu</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_kngfu">MAME set: pc_kngfu</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_mario"><img src="../docs/assets/references/play_choice10/mame/pc_mario.png" alt="Mario Bros. — original arcade gameplay screenshot" width="220"></a><br><b>Mario Bros.</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_mario">MAME set: pc_mario</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_moglf"><img src="../docs/assets/references/play_choice10/mame/pc_moglf.png" alt="Mario&#x27;s Open Golf — original arcade gameplay screenshot" width="220"></a><br><b>Mario&#x27;s Open Golf</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_moglf">MAME set: pc_moglf</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_mman3"><img src="../docs/assets/references/play_choice10/mame/pc_mman3.png" alt="Mega Man III — original arcade gameplay screenshot" width="220"></a><br><b>Mega Man III</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_mman3">MAME set: pc_mman3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_mtoid"><img src="../docs/assets/references/play_choice10/mame/pc_mtoid.png" alt="Metroid — original arcade gameplay screenshot" width="220"></a><br><b>Metroid</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_mtoid">MAME set: pc_mtoid</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_miket"><img src="../docs/assets/references/play_choice10/mame/pc_miket.png" alt="Mike Tyson&#x27;s Punch-Out!! — original arcade gameplay screenshot" width="220"></a><br><b>Mike Tyson&#x27;s Punch-Out!!</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_miket">MAME set: pc_miket</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_ngaid"><img src="../docs/assets/references/play_choice10/mame/pc_ngaid.png" alt="Ninja Gaiden — original arcade gameplay screenshot" width="220"></a><br><b>Ninja Gaiden</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_ngaid">MAME set: pc_ngaid</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_ngai2"><img src="../docs/assets/references/play_choice10/mame/pc_ngai2.png" alt="Ninja Gaiden Episode II- The Dark Sword Of Chaos — original arcade gameplay screenshot" width="220"></a><br><b>Ninja Gaiden Episode II- The Dark Sword Of Chaos</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_ngai2">MAME set: pc_ngai2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_ngai3"><img src="../docs/assets/references/play_choice10/mame/pc_ngai3.png" alt="Ninja Gaiden Episode III- The Ancient Ship Of Doom — original arcade gameplay screenshot" width="220"></a><br><b>Ninja Gaiden Episode III- The Ancient Ship Of Doom</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_ngai3">MAME set: pc_ngai3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_wcup"><img src="../docs/assets/references/play_choice10/mame/pc_wcup.png" alt="Nintendo World Cup — original arcade gameplay screenshot" width="220"></a><br><b>Nintendo World Cup</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_wcup">MAME set: pc_wcup</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_pinbt"><img src="../docs/assets/references/play_choice10/mame/pc_pinbt.png" alt="PinBot — original arcade gameplay screenshot" width="220"></a><br><b>PinBot</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_pinbt">MAME set: pc_pinbt</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_pwbld"><img src="../docs/assets/references/play_choice10/mame/pc_pwbld.png" alt="Power Blade — original arcade gameplay screenshot" width="220"></a><br><b>Power Blade</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_pwbld">MAME set: pc_pwbld</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_pwrst"><img src="../docs/assets/references/play_choice10/mame/pc_pwrst.png" alt="Pro Wrestling — original arcade gameplay screenshot" width="220"></a><br><b>Pro Wrestling</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_pwrst">MAME set: pc_pwrst</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_rcpam"><img src="../docs/assets/references/play_choice10/mame/pc_rcpam.png" alt="R.C. Pro-Am — original arcade gameplay screenshot" width="220"></a><br><b>R.C. Pro-Am</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_rcpam">MAME set: pc_rcpam</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_radrc"><img src="../docs/assets/references/play_choice10/mame/pc_radrc.png" alt="Rad Racer — original arcade gameplay screenshot" width="220"></a><br><b>Rad Racer</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_radrc">MAME set: pc_radrc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_radr2"><img src="../docs/assets/references/play_choice10/mame/pc_radr2.png" alt="Rad Racer II — original arcade gameplay screenshot" width="220"></a><br><b>Rad Racer II</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_radr2">MAME set: pc_radr2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_rkats"><img src="../docs/assets/references/play_choice10/mame/pc_rkats.png" alt="Rockin&#x27; Kats — original arcade gameplay screenshot" width="220"></a><br><b>Rockin&#x27; Kats</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_rkats">MAME set: pc_rkats</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_rnatk"><img src="../docs/assets/references/play_choice10/mame/pc_rnatk.png" alt="Rush&#x27;n Attack — original arcade gameplay screenshot" width="220"></a><br><b>Rush&#x27;n Attack</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_rnatk">MAME set: pc_rnatk</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_rygar"><img src="../docs/assets/references/play_choice10/mame/pc_rygar.png" alt="Rygar — original arcade gameplay screenshot" width="220"></a><br><b>Rygar</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_rygar">MAME set: pc_rygar</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_sjetm"><img src="../docs/assets/references/play_choice10/mame/pc_sjetm.png" alt="Solar Jetman — original arcade gameplay screenshot" width="220"></a><br><b>Solar Jetman</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_sjetm">MAME set: pc_sjetm</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_suprc"><img src="../docs/assets/references/play_choice10/mame/pc_suprc.png" alt="Super C — original arcade gameplay screenshot" width="220"></a><br><b>Super C</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_suprc">MAME set: pc_suprc</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_smb"><img src="../docs/assets/references/play_choice10/mame/pc_smb.png" alt="Super Mario Bros. — original arcade gameplay screenshot" width="220"></a><br><b>Super Mario Bros.</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_smb">MAME set: pc_smb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_smb2"><img src="../docs/assets/references/play_choice10/mame/pc_smb2.png" alt="Super Mario Bros. 2 — original arcade gameplay screenshot" width="220"></a><br><b>Super Mario Bros. 2</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_smb2">MAME set: pc_smb2</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_smb3"><img src="../docs/assets/references/play_choice10/mame/pc_smb3.png" alt="Super Mario Bros. 3 — original arcade gameplay screenshot" width="220"></a><br><b>Super Mario Bros. 3</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_smb3">MAME set: pc_smb3</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_tbowl"><img src="../docs/assets/references/play_choice10/mame/pc_tbowl.png" alt="Tecmo Bowl — original arcade gameplay screenshot" width="220"></a><br><b>Tecmo Bowl</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_tbowl">MAME set: pc_tbowl</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_tmnt"><img src="../docs/assets/references/play_choice10/mame/pc_tmnt.png" alt="Teenage Mutant Ninja Turtles — original arcade gameplay screenshot" width="220"></a><br><b>Teenage Mutant Ninja Turtles</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_tmnt">MAME set: pc_tmnt</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_tmnt2"><img src="../docs/assets/references/play_choice10/mame/pc_tmnt2.png" alt="Teenage Mutant Ninja Turtles II- The Arcade Game — original arcade gameplay screenshot" width="220"></a><br><b>Teenage Mutant Ninja Turtles II- The Arcade Game</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_tmnt2">MAME set: pc_tmnt2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_tenis"><img src="../docs/assets/references/play_choice10/mame/pc_tenis.png" alt="Tennis — original arcade gameplay screenshot" width="220"></a><br><b>Tennis</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_tenis">MAME set: pc_tenis</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_goons"><img src="../docs/assets/references/play_choice10/mame/pc_goons.png" alt="The Goonies — original arcade gameplay screenshot" width="220"></a><br><b>The Goonies</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_goons">MAME set: pc_goons</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_ttoon"><img src="../docs/assets/references/play_choice10/mame/pc_ttoon.png" alt="Tiny Toon Adventures — original arcade gameplay screenshot" width="220"></a><br><b>Tiny Toon Adventures</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_ttoon">MAME set: pc_ttoon</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_tkfld"><img src="../docs/assets/references/play_choice10/mame/pc_tkfld.png" alt="Track &amp; Field — original arcade gameplay screenshot" width="220"></a><br><b>Track &amp; Field</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_tkfld">MAME set: pc_tkfld</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_trjan"><img src="../docs/assets/references/play_choice10/mame/pc_trjan.png" alt="Trojan — original arcade gameplay screenshot" width="220"></a><br><b>Trojan</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_trjan">MAME set: pc_trjan</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_ftqst"><img src="../docs/assets/references/play_choice10/mame/pc_ftqst.png" alt="Uncle Fester&#x27;s Quest- The Addams Family — original arcade gameplay screenshot" width="220"></a><br><b>Uncle Fester&#x27;s Quest- The Addams Family</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_ftqst">MAME set: pc_ftqst</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_virus"><img src="../docs/assets/references/play_choice10/mame/pc_virus.png" alt="Virus (Dr. Mario Prototype, PlayChoice-10) — original arcade gameplay screenshot" width="220"></a><br><b>Virus (Dr. Mario Prototype, PlayChoice-10)</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_virus">MAME set: pc_virus</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_vball"><img src="../docs/assets/references/play_choice10/mame/pc_vball.png" alt="Volley Ball — original arcade gameplay screenshot" width="220"></a><br><b>Volley Ball</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_vball">MAME set: pc_vball</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_wgnmn"><img src="../docs/assets/references/play_choice10/mame/pc_wgnmn.png" alt="Wild Gunman — original arcade gameplay screenshot" width="220"></a><br><b>Wild Gunman</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_wgnmn">MAME set: pc_wgnmn</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/pc_ynoid"><img src="../docs/assets/references/play_choice10/mame/pc_ynoid.png" alt="Yo! Noid — original arcade gameplay screenshot" width="220"></a><br><b>Yo! Noid</b><br><a href="https://data.spludlow.co.uk/mame/machine/pc_ynoid">MAME set: pc_ynoid</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Nintendo launched PlayChoice-10 in 1986, putting NES games into arcade cabinets. ([source](https://en.wikipedia.org/wiki/PlayChoice-10))
- A coin bought playing time rather than lives, so you could switch games while the clock ran. ([source](https://system16.com/hardware.php?id=550))
- PlayChoice-10 was never released in Japan. ([source](https://mariowiki.com/Nintendo_PlayChoice-10))

<a name="play-tips"></a>

## Playing tips

- Read the instruction screen before you start: it lists each game's controls.
- Keep an eye on the timer; add a coin before it runs out.

## The hardware

NES-based hardware with a second screen for the menu and instructions.

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move, or aim the light gun |
| A / B | A and B buttons (A fires the light gun) |
| X | Game Select |
| Y | Channel Select |
| R | Enter |
| Select | Coin |
| Start | Start |
| L | Flip screen in the two-screen modes, pause in Auto switch |

The **Screen** menu option chooses **Auto switch**, **Two screens: game** or **Two screens: top**. The arcade cabinet had a menu screen and a game screen; the two-screen modes let you swap between them with L.

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PlayChoice10/PlayChoice10_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_PlayChoice10_ROM_Builder.exe`, choose a game and your own MAME ZIPs or folder. Every game also needs `playch10.zip`.
3. Choose the SD card root and build. Files go to `Assets/playchoice10/common/`.
4. Open openFPGA > Arcade Multi > PlayChoice-10.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.122 ns worst slack); not every set individually verified; nothing is saved (including the Punch-Out!! battery save); light gun shooting and Dock not verified. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

56 sets. Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Super Mario Bros. | pc_smb.zip, playch10.zip | pc_smb.rom |
| 1942 | pc_1942.zip, playch10.zip | pc_1942.rom |
| Balloon Fight | pc_bfght.zip, playch10.zip | pc_bfght.rom |
| Baseball | pc_bball.zip, playch10.zip | pc_bball.rom |
| Baseball Stars- Be A Champ! | pc_bstar.zip, playch10.zip | pc_bstar.rom |
| Bases Loaded | pc_bload.zip, playch10.zip | pc_bload.rom |
| Captain Sky Hawk | pc_cshwk.zip, playch10.zip | pc_cshwk.rom |
| Castlevania | pc_cvnia.zip, playch10.zip | pc_cvnia.rom |
| Chip'n Dale- Rescue Rangers | pc_rrngr.zip, playch10.zip | pc_rrngr.rom |
| Contra | pc_cntra.zip, playch10.zip | pc_cntra.rom |
| Double Dragon | pc_ddrgn.zip, playch10.zip | pc_ddrgn.rom |
| Double Dribble | pc_dbldr.zip, playch10.zip | pc_dbldr.rom |
| Dr. Mario | pc_drmro.zip, playch10.zip | pc_drmro.rom |
| Duck Hunt | pc_duckh.zip, playch10.zip | pc_duckh.rom |
| Excitebike | pc_ebike.zip, playch10.zip | pc_ebike.rom |
| Gauntlet | pc_gntlt.zip, playch10.zip | pc_gntlt.rom |
| Golf | pc_golf.zip, playch10.zip | pc_golf.rom |
| Gradius | pc_grdus.zip, playch10.zip | pc_grdus.rom |
| Gradius (PlayChoice-10, Older) | pc_grdue.zip, pc_grdus.zip, playch10.zip | pc_grdue.rom |
| Hogan's Alley | pc_hgaly.zip, playch10.zip | pc_hgaly.rom |
| Kung Fu | pc_kngfu.zip, playch10.zip | pc_kngfu.rom |
| Mario Bros. | pc_mario.zip, playch10.zip | pc_mario.rom |
| Mario's Open Golf | pc_moglf.zip, playch10.zip | pc_moglf.rom |
| Mega Man III | pc_mman3.zip, playch10.zip | pc_mman3.rom |
| Metroid | pc_mtoid.zip, playch10.zip | pc_mtoid.rom |
| Mike Tyson's Punch-Out!! | pc_miket.zip, playch10.zip | pc_miket.rom |
| Ninja Gaiden | pc_ngaid.zip, playch10.zip | pc_ngaid.rom |
| Ninja Gaiden Episode II- The Dark Sword Of Chaos | pc_ngai2.zip, playch10.zip | pc_ngai2.rom |
| Ninja Gaiden Episode III- The Ancient Ship Of Doom | pc_ngai3.zip, playch10.zip | pc_ngai3.rom |
| Nintendo World Cup | pc_wcup.zip, playch10.zip | pc_wcup.rom |
| PinBot | pc_pinbt.zip, playch10.zip | pc_pinbt.rom |
| Power Blade | pc_pwbld.zip, playch10.zip | pc_pwbld.rom |
| Pro Wrestling | pc_pwrst.zip, playch10.zip | pc_pwrst.rom |
| R.C. Pro-Am | pc_rcpam.zip, playch10.zip | pc_rcpam.rom |
| Rad Racer | pc_radrc.zip, playch10.zip | pc_radrc.rom |
| Rad Racer II | pc_radr2.zip, playch10.zip | pc_radr2.rom |
| Rockin' Kats | pc_rkats.zip, playch10.zip | pc_rkats.rom |
| Rush'n Attack | pc_rnatk.zip, playch10.zip | pc_rnatk.rom |
| Rygar | pc_rygar.zip, playch10.zip | pc_rygar.rom |
| Solar Jetman | pc_sjetm.zip, playch10.zip | pc_sjetm.rom |
| Super C | pc_suprc.zip, playch10.zip | pc_suprc.rom |
| Super Mario Bros. 2 | pc_smb2.zip, playch10.zip | pc_smb2.rom |
| Super Mario Bros. 3 | pc_smb3.zip, playch10.zip | pc_smb3.rom |
| Tecmo Bowl | pc_tbowl.zip, playch10.zip | pc_tbowl.rom |
| Teenage Mutant Ninja Turtles | pc_tmnt.zip, playch10.zip | pc_tmnt.rom |
| Teenage Mutant Ninja Turtles II- The Arcade Game | pc_tmnt2.zip, playch10.zip | pc_tmnt2.rom |
| Tennis | pc_tenis.zip, playch10.zip | pc_tenis.rom |
| The Goonies | pc_goons.zip, playch10.zip | pc_goons.rom |
| Tiny Toon Adventures | pc_ttoon.zip, playch10.zip | pc_ttoon.rom |
| Track & Field | pc_tkfld.zip, playch10.zip | pc_tkfld.rom |
| Trojan | pc_trjan.zip, playch10.zip | pc_trjan.rom |
| Uncle Fester's Quest- The Addams Family | pc_ftqst.zip, playch10.zip | pc_ftqst.rom |
| Virus (Dr. Mario Prototype, PlayChoice-10) | pc_virus.zip, pc_drmro.zip, playch10.zip | pc_virus.rom |
| Volley Ball | pc_vball.zip, playch10.zip | pc_vball.rom |
| Wild Gunman | pc_wgnmn.zip, playch10.zip | pc_wgnmn.rom |
| Yo! Noid | pc_ynoid.zip, playch10.zip | pc_ynoid.rom |

## Credits

- PlayChoice-10 arcade core and chip cores: **RodimusFVC** ([Arcade-NintendoPC_MiSTer](https://github.com/RodimusFVC/Arcade-NintendoPC_MiSTer)). Released on Pocket with permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

**Support RodimusFVC:** this core uses his work. If you enjoy it, you can [tip him on Ko-fi](https://ko-fi.com/rodimusfvc).

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
