<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/ac0bda4e-a4d2-45f3-a67f-2df63cc1e806.jpg" alt="Gorf — Original North American promotional flyer" width="390">

# Gorf

**DAVE NUTTING ASSOCIATES / MIDWAY • 1981 • ANALOGUE POCKET**

![CORE](https://img.shields.io/badge/CORE-P009%20Development-8b5cf6?style=for-the-badge)
![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![STATUS](https://img.shields.io/badge/STATUS-IN%20DEVELOPMENT-d97706?style=for-the-badge)

[![Source](https://img.shields.io/badge/VIEW-Development_Source-8b5cf6?style=for-the-badge&logo=github)](verification/)

[Patreon](https://www.patreon.com/c/bazset) • [X / Twitter](https://x.com/bazset_) • [All BAZSET Cores](../)

</div>

---

## 🕹️ Welcome to Gorf!

Five distinct space battles, a taunting synthesised voice and a distinctive arcade control make Gorf one of Midway's memorable early multi-stage shooters.

BAZSET is investigating hardware platform compatibility on Analogue Pocket.

> **Development resumed at P009.** The main arcade author [confirmed his listed modules are GPL-licensed](https://github.com/MiSTer-devel/Arcade-Astrocade_MiSTer/issues/32#issuecomment-7602860837) except for an unidentified RAM implementation. BAZSET has replaced that RAM with original RTL and passed synthetic tests of the real Z80, RAM access, pattern processor, raster activity and 16 KiB program-store integration.
>
> The separate [Votrax speech wrapper and coefficient clarification (#4)](https://github.com/shufps/votrax-sc01a-vhdl/issues/4) remains pending. This is source-only development, not gameplay verification; there is no playable RBF, installable ZIP or release date. See the [P009 development record](P009_ARCADE_LOGIC_RESUMED.md).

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

Original arcade: joystick and trigger. Pocket mapping and speech compatibility remain under qualification.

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
| Development snapshot | P009 (private source integration; P008 public verification source) |
| Status | P009 arcade logic resumed; speech and Pocket qualification pending |

## ⚙️ Progress and source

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

The intended first compiled RBF is a release candidate only after integrated simulation, fitting/timing closure, hardware checks and release validation. Controls, ROM Builder manifest and exact asset locations remain unverified. No game-specific ROM data is distributed.

## 📥 Installation

There is no installable package for this project yet. For released BAZSET cores, see the [general ROM Builder tutorial](../docs/ROM_BUILDER_GUIDE.md).

---

## Credits and upstream references

- **Original arcade:** Jamie Fenton and Dave Nutting Associates; Midway Manufacturing.
- **MiSTer arcade hardware reference:** [Arcade-Astrocade_MiSTer](https://github.com/MiSTer-devel/Arcade-Astrocade_MiSTer), Mike Coates, based on the work of MikeJ and fellow contributors. Reggs contributed speech support. Additional CPU and hardware contributors are credited in the upstream source headers.
- **Votrax SC-01 hardware reference:** [shufps / votrax-sc01a-vhdl](https://github.com/shufps/votrax-sc01a-vhdl), with MAME's Olivier Galibert and contributors.
- **Hardware documentation:** [MAME](https://github.com/mamedev/mame) and [MAME's asset policy](https://docs.mamedev.org/whatis.html).
- **Platform framework reference:** [Analogue openFPGA developer documentation](https://www.analogue.co/developer/docs/openfpga/overview).
- **Platform adaptation, original verification fixtures and branding:** BAZSET.

Upstream licences and notices apply to their respective source files. No upstream arcade RTL, donor framework files, original game ROMs, speech-ROM data or other game assets are included in this development snapshot. The references above do not grant rights to redistribute ROM data. Game names and historical references belong to their respective rights holders.

<div align="center">

## Follow BAZSET

Keep up with new arcade FPGA projects and development news.

[![Patreon](https://img.shields.io/badge/FOLLOW-Patreon-181818?style=for-the-badge&logo=patreon&logoColor=white)](https://www.patreon.com/c/bazset)
[![X](https://img.shields.io/badge/FOLLOW-%40bazset__-181818?style=for-the-badge&logo=x&logoColor=white)](https://x.com/bazset_)

**Happy Gaming!**

</div>
