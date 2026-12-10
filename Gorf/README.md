<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

# Gorf

**DAVE NUTTING ASSOCIATES / MIDWAY • 1981 • ANALOGUE POCKET**

![CORE](https://img.shields.io/badge/CORE-P002%20Development-8b5cf6?style=for-the-badge)
![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![STATUS](https://img.shields.io/badge/STATUS-IN%20DEVELOPMENT-d97706?style=for-the-badge)

[![Source](https://img.shields.io/badge/VIEW-Development_Source-8b5cf6?style=for-the-badge&logo=github)](verification/)

[Patreon](https://www.patreon.com/c/bazset) • [X / Twitter](https://x.com/bazset_) • [All BAZSET Cores](../)

</div>

---

## 🕹️ Welcome to Gorf!

Midway's 1981 space shooter is remembered for its varied missions, distinctive pistol-grip controller and synthesized voice. BAZSET is investigating hardware platform compatibility on Analogue Pocket.

> **In development.** This is an early, ROM-free platform verification snapshot, not a playable core. No RBF, installable ZIP or release date is available yet.

### Arcade history

- The original arcade features five different missions.
- Its unusual pistol-grip joystick incorporated a fire trigger.
- The Votrax SC-01 provided synthesized speech.
- The arcade hardware belongs to the Bally Midway Astrocade family.

Historical arcade references and cabinet imagery: [Museum of the Game](https://www.arcade-museum.com/Videogame/gorf) · [Arcade History](https://www.arcade-history.com/?id=991&n=gorf-model-873&page=detail) · [ArcadeRTFM](https://arcadertfm.com/m/gorf). These are references, not Pocket captures.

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
| Development snapshot | P002 |
| Status | Platform verification / in development |

## ⚙️ Progress and source

- [Verification source and testbenches](verification/) — generic external-data loading, host command interface, video/audio/input and package validation.
- [Development qualification record](DEVELOPMENT.md).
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
