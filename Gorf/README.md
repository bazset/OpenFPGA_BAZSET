<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/ac0bda4e-a4d2-45f3-a67f-2df63cc1e806.jpg" alt="Gorf — Original North American promotional flyer" width="390">

# Gorf

**DAVE NUTTING ASSOCIATES / MIDWAY • 1981 • ANALOGUE POCKET**

![CORE](https://img.shields.io/badge/CORE-1.0.0-16a34a?style=for-the-badge)
![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Gorf_Pocket.zip-395f9f?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gorf/Gorf_Pocket.zip)

[ROM Builder tutorial](../docs/ROM_BUILDER_GUIDE.md) | [Build from source](BUILD.md)

[Patreon](https://www.patreon.com/c/bazset) • [X / Twitter](https://x.com/bazset_) • [All BAZSET Cores](../)

</div>

---

## 🕹️ Welcome to Gorf!

Five distinct space battles, a taunting synthesised voice and a distinctive arcade control make Gorf one of Midway's memorable early multi-stage shooters.

BAZSET Gorf 1.0.0 is now released for Analogue Pocket, based on the owner-tested P014a build.

> **Voice/speech is disabled in this release.** The separate Votrax SC-01 speech implementation is not included while upstream permission is pending. [Follow the original approval request here](https://github.com/shufps/votrax-sc01a-vhdl/issues/4). The arcade logic author separately confirmed GPL permission in [Astrocade issue #32](https://github.com/MiSTer-devel/Arcade-Astrocade_MiSTer/issues/32).

### Arcade history

- The original arcade features five different missions.
- Its unusual pistol-grip joystick incorporated a fire trigger.
- The Votrax SC-01 provided synthesized speech.
- The arcade hardware belongs to the Bally Midway Astrocade family.

Historical arcade references and cabinet imagery: [Museum of the Game](https://www.arcade-museum.com/Videogame/gorf) · [Arcade History](https://www.arcade-history.com/?id=991&n=gorf-model-873&page=detail) · [ArcadeRTFM](https://arcadertfm.com/m/gorf). These are references, not Pocket captures.

## 📸 Original arcade artwork & screenshots

<table>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/ac0bda4e-a4d2-45f3-a67f-2df63cc1e806.jpg" alt="Original North American promotional flyer" width="320"><br><b>Original North American promotional flyer</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/e2ea092f-e5cb-450c-9b82-f72c38d10809.png" alt="Original arcade gameplay, mission sequence" width="320"><br><b>Original arcade gameplay, mission sequence</b></td></tr>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/5f67cc52-edcf-4cac-9b9f-20e9f53c5398.png" alt="Another arcade mission" width="320"><br><b>Another arcade mission</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/ce770a98-266d-4ba1-a50c-90c8bbdaa14e.png" alt="Original arcade circuit board" width="320"><br><b>Original arcade circuit board</b></td></tr>
</table>

*Images are original arcade references from the [LaunchBox Games Database](https://gamesdb.launchbox-app.com/games/images/29811-gorf), not BAZSET Pocket captures. Game imagery belongs to its respective rights holders.*

[Explore more arcade imagery](https://gamesdb.launchbox-app.com/games/images/29811-gorf) · [Additional arcade reference](https://www.worldradiohistory.com/Archive-All-Music/Cash-Box/80s/1981/CB-1981-04-18.pdf#page=57)

## 💡 Did you know?

- The original cabinet challenges players across five missions.
- The Votrax SC-01 speech chip gives the opponent its distinctive voice.
- The original controller is a pistol-grip joystick with a firing trigger.
- It belongs to Midway’s Astrocade hardware family.

*Historical references: [Arcade history](https://www.arcade-museum.com/Videogame/gorf) · [Additional reference](https://www.worldradiohistory.com/Archive-All-Music/Cash-Box/80s/1981/CB-1981-04-18.pdf#page=57).*

## 🏆 Playing tips

Treat each mission as a different challenge; learn the attack patterns before going for a long scoring run.

## 🛠️ Inside the arcade hardware

Zilog Z80; Astrocade sound with Votrax SC-01; vertical display.

## 🎮 Pocket controls

Original arcade: joystick and trigger. Pocket controls: D-pad moves, A or B fires, Select inserts a coin, Start starts the game. External controller and multiplayer behavior have not been independently verified.

## 📋 Game information

| | Details |
| --- | --- |
| Original developer / publisher | Dave Nutting Associates / Midway |
| Original arcade era | 1981 |
| Genre | Space shooter |
| Original hardware | Bally Midway Astrocade family |
| CPU | Zilog Z80 |
| Sound | Astrocade custom sound and Votrax SC-01 |
| Original display | Vertical |
| Platform target | Analogue Pocket |
| Release | 1.0.0 (P014a), December 11, 2026 |
| Status | Released; owner-confirmed on Pocket; [speech permission pending](https://github.com/shufps/votrax-sc01a-vhdl/issues/4) |

## ⚙️ Progress and source

- [Corresponding FPGA source](source/P014_IRQ_AND_CDC/) and [build instructions](BUILD.md).
- [Verification source and testbenches](verification/) — generic external-data loading, host command interface, video/audio/input and package validation.
- [Development qualification record](DEVELOPMENT.md).
- [P004 asset-builder prototype and source review](P004_QUALIFICATION.md).
- [P005 upstream provenance and remaining permissions](P005_PROVENANCE.md).
- [P006 synthetic platform robustness verification](P006_QUALIFICATION.md).
- [P007 minimum configuration and generic memory qualification](P007_MINIMUM_CONFIGURATION.md).
- [P008 actual host-command stress qualification](P008_HOST_COMMAND_STRESS.md).
- [Essential hardware provenance and historical pause checkpoint](P008_ESSENTIAL_PROVENANCE_FOLLOWUP.md).
- [P009 arcade logic integration resumed](P009_ARCADE_LOGIC_RESUMED.md).
- [BAZSET branding staging](branding_preview_NOT_INSTALLABLE/) — not an SD installation package.

The public release retains the exact FPGA bitstream confirmed on Pocket. See [release checksums](RELEASE_SHA256.json) and [build instructions](BUILD.md). No game ROM or Votrax implementation is distributed.

## 📥 Installation

1. [Download Gorf_Pocket.zip](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gorf/Gorf_Pocket.zip) and extract it.
2. Copy Cores and Platforms to your Pocket SD root.
3. Open the included Python 3/Tkinter ROM Builder (ROM Builder/gorf_rom_builder.py), browse for your own World **gorf.zip** containing gorf-a.bin through gorf-h.bin (each 4 KiB), and build gorf.rom.
4. Save the result at Assets/gorf/common/gorf.rom on your SD card (create the folders if necessary).
5. Launch Gorf in openFPGA.

The builder checks the individual CRCs and combined program hash. No game ROM or speech ROM is included. CLI: python "ROM Builder/gorf_rom_builder.py" gorf.zip gorf.rom.

[Beginner ROM Builder tutorial](../docs/ROM_BUILDER_GUIDE.md) | [Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues)

---

## Credits and upstream references

- **Original arcade:** Jamie Fenton and Dave Nutting Associates; Midway Manufacturing.
- **MiSTer arcade hardware reference:** [Arcade-Astrocade_MiSTer](https://github.com/MiSTer-devel/Arcade-Astrocade_MiSTer), Mike Coates, based on the work of MikeJ and fellow contributors. Reggs contributed speech support. Additional CPU and hardware contributors are credited in the upstream source headers.
- **Votrax SC-01 hardware reference:** [shufps / votrax-sc01a-vhdl](https://github.com/shufps/votrax-sc01a-vhdl), with MAME's Olivier Galibert and contributors.
- **Hardware documentation:** [MAME](https://github.com/mamedev/mame) and [MAME's asset policy](https://docs.mamedev.org/whatis.html).
- **Platform framework reference:** [Analogue openFPGA developer documentation](https://www.analogue.co/developer/docs/openfpga/overview).
- **Platform adaptation, original verification fixtures and branding:** BAZSET.

Upstream licences and notices apply to their respective source files. The corresponding arcade RTL, CPU and Pocket framework source are included with original headers; [notices](NOTICE.txt) and [GPL license text](COPYING) accompany the release. No original game ROMs, speech RTL or phoneme data are included. The references above do not grant rights to redistribute ROM data. Game names and historical references belong to their respective rights holders.

<div align="center">

## Follow BAZSET

Keep up with new arcade FPGA projects and development news.

[![Patreon](https://img.shields.io/badge/FOLLOW-Patreon-181818?style=for-the-badge&logo=patreon&logoColor=white)](https://www.patreon.com/c/bazset)
[![X](https://img.shields.io/badge/FOLLOW-%40bazset__-181818?style=for-the-badge&logo=x&logoColor=white)](https://x.com/bazset_)

**Happy Gaming!**

</div>
