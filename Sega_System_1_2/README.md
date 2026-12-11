<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<a href="https://gamesdb.launchbox-app.com/games/images/8425-wonder-boy-monster-land"><img src="../docs/assets/sega-system12/wbml-flyer.jpg" alt="Wonder Boy in Monster Land original North American arcade promotional flyer" width="420"></a>

# Sega System 1 / System 2

**SEGA · 1983–1987 ARCADE ERA · ANALOGUE POCKET**

![CORE](https://img.shields.io/badge/CORE-P001%20development-8b5cf6?style=for-the-badge)
![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![STATUS](https://img.shields.io/badge/STATUS-IN%20DEVELOPMENT-d97706?style=for-the-badge)

[MiSTer source and history](https://github.com/bazset/BAZSET_CORES/tree/main/Sega_System_1_2) · [Full ROM catalogue](#planned-game-and-mame-rom-catalogue) · [All BAZSET Cores](../)

</div>

---

## 🕹️ Welcome to Sega System 1 / System 2!

I spent a long time developing and refining my Sega System 1/2 core for MiSTer FPGA, building on the excellent original work by MiSTer-X and Blackwine. From Wonder Boy to Monster Land, I have worked on sound, sprite behaviour, scrolling, game-specific compatibility and lots of fun optional extras. Now it's time to bring that work to the Analogue Pocket!

The plan is one **Arcade Multi** core, covering a whole family of Sega arcade classics rather than separate downloads for every game. Rescue hostages in Choplifter, gather little birds in Flicky, race against the clock in Wonder Boy and equip your hero for the next boss in Monster Land.

**This Pocket port is in early development.** The P001 engineering snapshot has no playable Pocket bitstream or public installation package.

## 📸 Screenshots & arcade artwork

<table>
<tr>
<td align="center" width="50%"><a href="https://gamesdb.launchbox-app.com/games/images/8425-wonder-boy-monster-land"><img src="../docs/assets/sega-system12/wbml-gameplay.png" alt="Wonder Boy in Monster Land original arcade gameplay" width="320"></a><br><b>Wonder Boy in Monster Land</b><br>Buy equipment, discover doors and battle monsters.</td>
<td align="center" width="50%"><a href="https://gamesdb.launchbox-app.com/games/images/8423-wonder-boy"><img src="../docs/assets/sega-system12/wboy-gameplay.png" alt="Wonder Boy original arcade gameplay" width="320"></a><br><b>Wonder Boy</b><br>Jump, throw axes and grab fruit before your vitality runs out.</td>
</tr>
<tr>
<td align="center" width="50%"><a href="https://gamesdb.launchbox-app.com/games/images/29046-flicky"><img src="../docs/assets/sega-system12/flicky-gameplay.png" alt="Flicky original arcade gameplay" width="320"></a><br><b>Flicky</b><br>Gather chicks and carry them to safety.</td>
<td align="center" width="50%"><a href="https://gamesdb.launchbox-app.com/games/images/8481-choplifter"><img src="../docs/assets/sega-system12/choplift-gameplay.png" alt="Choplifter original arcade gameplay" width="320"></a><br><b>Choplifter</b><br>Rescue hostages and return them to base.</td>
</tr>
</table>

*Original arcade references, not captures of this Pocket port. The artwork and screenshots link to their respective LaunchBox arcade entries. Original artwork belongs to Sega and the respective rights holders.*

## 💡 Did you know?

- **A whole arcade family:** Sega introduced System 1 in 1983, followed by System 2 in 1985. The boards hosted many genres, from shooters to platform games.
- **From platformer to adventure:** The 1987 Monster Land sequel added gold, shops, equipment and a journey through twelve rounds, ending with the MEKA Dragon.
- **Two sound chips:** The original hardware uses two SN76496-family PSGs at different clock rates, giving its music and effects their distinctive character.
- **Shared hardware:** The same family powered Flicky, Choplifter, Sega Ninja and Wonder Boy.

*History sources: [System 16](https://www.system16.com/hardware.php?id=693) · [Monster Land arcade history](https://arcades.world/games/sega/wonder-boy-monster-land) · [MAME System 1/2 driver](https://github.com/mamedev/mame/blob/master/src/mame/sega/system1.cpp).*

## 🎯 Playing tips

- **Wonder Boy in Monster Land:** Look for doors, collect gold, and buy useful equipment as you go. Don't let the hourglass run down.
- **Wonder Boy:** Pick up fruit to replenish vitality and keep moving. Learn the jumps before trying speedier routes.
- **Flicky:** Build up a train of chicks, then bring them to the exit. Avoid enemies until the group is safe.
- **Choplifter:** Land near hostages, let them board, and return to base. Avoid unnecessary fire around the people you're rescuing.

[Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

## 🛠️ Inside the arcade hardware

<a href="https://gamesdb.launchbox-app.com/games/images/8425-wonder-boy-monster-land"><img src="../docs/assets/sega-system12/wbml-pcb.png" alt="Original Wonder Boy in Monster Land arcade PCB" width="380"></a>

*Original arcade circuitry reference: [LaunchBox Games Database](https://gamesdb.launchbox-app.com/games/images/8425-wonder-boy-monster-land).*

- **Processors:** Zilog Z80 main and sound CPUs.
- **Audio:** Two SN76496-family PSGs, clocked at different rates.
- **Video:** Tile layers, sprites and hardware collision detection. Native image dimensions and orientation differ by game; System 2 incorporates additional scrolling capabilities.
- **Protected versions:** Certain boards rely on encrypted CPUs or protection hardware. A game profile does not establish that every protected variant works on the Pocket.

## 📋 Game information

| | Details |
| --- | --- |
| Original arcade hardware | Sega System 1 / System 2 |
| Arcade era | 1983–1987 |
| Genres | Platformer, puzzle, shooter, action and more |
| Target platform | Analogue Pocket / openFPGA |
| Core format | Arcade Multi (planned) |
| MiSTer baseline | BAZSET B24 (October 2026 source preview) |
| Pocket development snapshot | P001 |
| Current ROM catalogue | 30 game/version profiles |
| Status | **In development — no public installable package** |

## Planned game and MAME ROM catalogue

This is the full set of 30 profiles in the current Pocket ROM Builder staging catalogue. Multiple versions of the same game are deliberately listed separately. The previous MiSTer beta included 65 configurations, including alternative versions, bootlegs and experimental protected sets; that larger historical set is **not** yet the Pocket support list.

The archive column records the exact recognized filenames from each staged profile, including parent archives and split-set names where they differ. A filename alone does not guarantee the contents match: the builder checks required ROM data. All entries are development targets, not verified playable Pocket games.

| Game / version | MAME short name | Recognized MAME ZIP filenames |
| --- | --- | --- |
| 4-D Warriors (315-5162) | `4dwarrio` | `4dwarrio.zip` |
| Block Gal (MC-8123B, 317-0029) | `blockgal` | `blockgal.zip` |
| Brain | `brain` | `brain.zip` |
| Bullfight (315-5065) | `bullfgt` | `bullfgt.zip` |
| Choplifter (unprotected) | `chopliftu` | `choplift.zip`, `chopliftu.zip` |
| Dakkochan House | `dakkochn` | `dakkochn.zip` |
| Flicky (128k Version, 315-5051) | `flicky` | `flicky.zip` |
| Gardia (317-0006) | `gardia` | `gardia.zip` |
| Heavy Metal (315-5135) | `hvymetal` | `hvymetal.zip` |
| I'm Sorry | `imsorry` | `imsorry.zip` |
| Mister Viking (315-5041) | `mrviking` | `mrviking.zip` |
| My Hero | `myhero` | `myhero.zip` |
| Noboranka (bootleg) | `nobb` | `nob.zip`, `nobb.zip` |
| Pitfall II (315-5093) | `pitfall2` | `pitfall2.zip` |
| Rafflesia (315-5162) | `raflesia` | `raflesia.zip` |
| Regulus (315-5033, Rev A.) | `regulus` | `regulus.zip` |
| Sega Ninja (315-5102) | `seganinj` | `seganinj.zip` |
| Spatter (315-5xxx) | `spatter` | `spatter.zip` |
| Star Jacker | `starjacks` | `starjack.zip`, `starjacks.zip` |
| Star Jacker (Sega) | `starjack` | `starjack.zip` |
| SWAT (315-5048) | `swat` | `swat.zip` |
| TeddyBoy Blues (315-5115, New Ver.) | `teddybb` | `teddybb.zip` |
| Toki no Senshi - Chrono Soldier (MC-8123, 317-0040) - BAZSET b21 beta | `tokisens` | `tokisens.zip` |
| UFO Senshi Yohko Chan (MC-8123, 317-0064) - BAZSET b21 beta | `ufosensi` | `ufosensi.zip` |
| Up'n Down (315-5030) | `upndown` | `upndown.zip` |
| Water Match (315-5064) | `wmatch` | `wmatch.zip` |
| Wonder Boy (set 1, 315-5177) | `wboy` | `wboy.zip` |
| Wonder Boy (World / English, 315-5177) | `wboy` | `wboy.zip` |
| Wonder Boy in Monster Land (English - Virtual Console Decrypted) | `wbmlvcd` | `wbml.zip`, `wbmlvcd.zip` |
| Wonder Boy in Monster Land (Japan New Ver., MC-8123) | `wbml` | `wbml.zip` |

**Special cases:** Block Gal, protected Choplifter, protected Noboranka, Shooting Master and other protection-heavy variants have outstanding work in the older MiSTer development history. Shooting Master is not in the current Pocket profile catalogue. Dakkochan House's unusual Mahjong controls require dedicated qualification. Support for additional variants will be documented as they are integrated and tested.

## 🎮 Pocket controls

Each game will have a game-specific control profile and the proper screen orientation. The Pocket mapping and external controller behaviour are not yet hardware-qualified.

| Original arcade example | Controls |
| --- | --- |
| Wonder Boy | Left/right movement, jump and attack |
| Wonder Boy in Monster Land | Move, jump and attack |
| Flicky | Move and jump |
| Choplifter | Directional movement and action controls |
| Dakkochan House | Special Mahjong control matrix; mapping pending |

No final Pocket button assignments, high-score persistence, multiplayer or optional cheats are promised at this stage.

## 📦 Batch ROM Builder & installation

Because this core has so many games, I don't want anyone to have to process the ROMs one at a time.

The planned Windows BAZSET ROM Builder will be able to:

1. Point it at a folder containing your own legally obtained MAME ZIPs (including subfolders).
2. Select an output folder or the Pocket SD card.
3. Click **BUILD ALL GAMES** once.
4. Match recognized archives, check required chip CRCs, assemble the appropriate game data and skip missing or incompatible profiles without stopping the entire batch.
5. Review the result log. The provisional output path is `Assets/segasys12/common/`, with .rom files containing game-specific metadata.

The development builder already has a staged profile catalogue. Final packaging, game compatibility, Pocket ROM loading and asset placement still need hardware qualification. There is **no public core ZIP or ROM Builder download yet**. See the [BAZSET ROM Builder tutorial](../docs/ROM_BUILDER_GUIDE.md) for the usual workflow used by released cores.

No commercial game ROMs are included or distributed.

## 🔧 Developer information

### From MiSTer to the Pocket

My earlier MiSTer work included the following enhancements and investigations:

- System 2 sound-command handshake and addressing, original mono balance and optional enhanced stereo.
- Native picture-width corrections, flipped scrolling and cocktail-mode sprite orientation work.
- Wonder Boy and Monster Land game-specific optional cheats and high-score handling.
- ROM configuration and decryption verification for Chrono Soldier and UFO Senshi Yohko Chan, and investigations into Choplifter and protected titles.
- Raster and memory efficiency improvements.

These are historical MiSTer development features, **not a promise that they are already available on the Pocket**. The goal is to preserve the original arcade behaviour first, then qualify useful optional features.

### Current Pocket development

| Milestone | Progress |
| --- | --- |
| P001 baseline | Based on BAZSET B24; existing board logic retained |
| Simulation | Static reference audit and partial elaboration passed; synthetic slot-router tests passed |
| ROM Builder | Staged batch conversion catalogue; hardware qualification pending |
| Integration | APF transport, memory service, reset, clocks, audio, video and game-specific control mapping still in progress |
| Hardware build | No Pocket RBF produced at the P001 checkpoint |
| Release | No public installable package |

The next priorities are memory-efficient ROM storage, complete mixed-language simulation and Pocket transport verification, then FPGA fitting and real-device testing.

### Source and credits

- [BAZSET Sega System 1/2 MiSTer source](https://github.com/bazset/BAZSET_CORES/tree/main/Sega_System_1_2)
- Original FPGA core: [MiSTer-X / Blackwine Arcade-SEGASYS1_MiSTer](https://github.com/blackwine/Arcade-SEGASYS1_MiSTer).
- BAZSET MiSTer modifications and Analogue Pocket adaptation.
- Upstream GPLv3 and individual component notices will be retained with the published Pocket source. The Pocket source and build instructions will be made available when ready.

---

<div align="center">

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) for Quips, previews and development updates · [Slop Goblins Discord](https://discord.gg/epjZXhukK) · [X / Twitter](https://x.com/bazset_)

**Happy Gaming!**

</div>
