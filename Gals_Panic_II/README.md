<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="../docs/assets/gals-panic-ii-project.svg" alt="Gals Panic II experimental project title card" width="520">

# Gals Panic II

**KANEKO • 1993 • ANALOGUE POCKET**

![Core](https://img.shields.io/badge/CORE-P029-8b5cf6?style=for-the-badge)
![Platform](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![Release](https://img.shields.io/badge/STATUS-EXPERIMENTAL-d97706?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Experimental_Pocket_ZIP-d97706?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gals_Panic_II/GalsPanicII_Pocket.zip)
[![How to install](https://img.shields.io/badge/START_HERE-ROM_Builder_Tutorial-f5bc2b?style=for-the-badge)](../docs/ROM_BUILDER_GUIDE.md)

[FPGA source](source/) • [Build instructions](BUILD.md) • [All BAZSET cores](../)

</div>

---

## Welcome to Gals Panic II

Kaneko's territory-capture arcade puzzle game challenges players to draw lines and claim areas of the playfield while avoiding enemies. This BAZSET Pocket port is available as a public experimental preview. The original game contains adult-themed content; original game artwork and ROMs are not bundled here.

## Known issues — please read before downloading

- **Completion percentage:** The displayed percentage of completed playfield can sometimes be incorrect.
- **Backgrounds:** Some backgrounds intermittently fail to load or display correctly.
- **Timing:** P029 did not close strict all-corner FPGA timing (worst setup slack -0.764 ns). Runtime instability or crashes are possible.
- **Qualification:** The owner reports playable hardware with the above issues; the original P029 build receipt does not establish a separately recorded P029 hardware pass. Individual variants, Dock and diagnostic save export are not fully qualified.

This is an **experimental release**, not a finished, fully accurate core. Back up your SD card before testing. [Report reproducible bugs](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml).

## Arcade hardware and game information

| Item | Details |
| --- | --- |
| Developer | Kaneko |
| Year | 1993 |
| Genre | Territory-capture puzzle |
| CPU | Dual Motorola 68000 + MCU |
| Audio | Dual OKIM6295 |
| Original display | Vertical |
| Pocket port | BAZSET |
| Core | P029 (0.29.0-experimental) |
| Status | Experimental — known issues |
| Core folder | bazset.gp2test |
| Asset folder | Assets/gp2_bazset/common/ |

Source for original hardware: [MAME's Gals Panic II driver by Luca Elia](https://github.com/mamedev/mame/blob/master/src/mame/kaneko/galpani2.cpp). Original arcade details do not imply Pocket qualification. The project title graphic above is not an arcade or Pocket screenshot.

## Pocket controls

The archived P029 configuration maps these buttons (in-game semantics can vary by version):

| Pocket control | Mapping |
| --- | --- |
| D-pad | Movement |
| A | Button 1 |
| B | Button 2 |
| X | Button 3 |
| L | Pause |
| R | Service |
| Start | Start |
| Select | Coin |

## Installation and ROM Builder

1. Download the [experimental Pocket ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gals_Panic_II/GalsPanicII_Pocket.zip).
2. Extract the **Cores**, **Platforms** and **Assets** folders to the root of your Pocket SD card.
3. Run the included Windows ROM Builder with your own lawful MAME archives. Choose the regional sets you possess and a normal output folder. **Leave direct SD installation unchecked:** the automated install mode predates P029.
4. Copy the generated .rom files to Assets/gp2_bazset/common/ on the SD card.
5. Launch the Gals Panic II (Test) core and select the desired ROM file.

The builder supports Asia, English, Special Edition and Quiz output. Support in the builder does not establish each game variant has passed real-hardware validation.

**No copyrighted game ROM files are supplied.** A separate [ROM Builder ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gals_Panic_II/GalsPanicII_ROM_Builder.zip) and [builder source](tools/rom_builder/) are also available.

## Developer information

- FPGA target: Cyclone V 5CEBA4F23C8; Quartus Prime Lite 17.0.
- [P029 FPGA sources](source/) and [build steps](BUILD.md).
- [Source hashes](SOURCE_SHA256.json), [local dependency hashes](LOCAL_DEPENDENCIES_SHA256.json), [release verification](RELEASE_VERIFICATION.json).
- The Pocket bitstream is byte-identical to the original P029 experimental test. Metadata was corrected for Library packaging. Legacy initialization files from other games are intentionally excluded pending provenance review; the public tree is not a standalone reproducible rebuild.
- The MAME-derived image-index address lookup is not game background artwork. See [notices](NOTICE.txt) and [upstream MAME driver](https://github.com/mamedev/mame/blob/master/src/mame/kaneko/galpani2.cpp). Original source license headers remain in place.

---

<div align="center">

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) • [X / Twitter](https://x.com/bazset_)

**Happy Gaming!**

</div>
