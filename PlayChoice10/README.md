<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#playchoice10"><img src="../docs/assets/arcade/playchoice10/marquee-color.jpg" alt="PlayChoice-10 Multicore marquee" width="800"></a>

# PlayChoice-10 Multicore

**Nintendo PlayChoice-10 - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PlayChoice10/PlayChoice10_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PlayChoice10/BAZSET_PlayChoice10_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Nintendo's PlayChoice-10 arcade cabinet on Analogue Pocket: 56 game sets in one Arcade Multi core, from Super Mario Bros. to Duck Hunt and Punch-Out!!. Owner-tested. Pick a game from the core settings menu with **Arcade Game**.

<a name="play-controls"></a>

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
