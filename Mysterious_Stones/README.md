<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET"></a> **[OpenFPGA COLLECTION](https://bazset.github.io/OpenFPGA_BAZSET/)**

<img src="../docs/assets/readme/mystston.jpg" width="800" alt="Mysterious Stones original arcade marquee">

# Mysterious Stones

**TECHNOS JAPAN · 1984 · ANALOGUE POCKET**

![Core](https://img.shields.io/badge/CORE-1.0.0-8b5cf6?style=for-the-badge) ![Status](https://img.shields.io/badge/STATUS-Hardware_tested-2ea44f?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Pocket-238636?style=for-the-badge&logo=github)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mysterious_Stones/MysteriousStones_Pocket.zip)

[Download Pocket core](MysteriousStones_Pocket.zip) · [Windows ROM Builder](BAZSET_MysteriousStones_ROM_Builder.exe) · [Installation tutorial](../docs/ROM_BUILDER_GUIDE.md)

[Controls](#play-controls) · [Setup](#pocket-setup) · [FPGA source](source/) · [All cores](../)

</div>

## Welcome to Mysterious Stones

Explore ancient temples, fight enemies and uncover mysterious artifacts in Technos Japan's 1984 arcade adventure. The exact P001 FPGA image was successfully tested by Barry on Pocket.

## Arcade artwork and reference

<img src="artwork/mystston.png" width="521" alt="Grayscale arcade marquee">

[Original marquee archive](https://gamesdb.launchbox-app.com/games/images/37789-mysterious-stones-dr-johns-adventure).

<img src="artwork/sim_40.png" width="240" alt="P001 simulator title screen"> <img src="artwork/sim_95.png" width="240" alt="P001 simulator travel screen">

These are actual RTL simulation captures, not photographs of Pocket hardware.

### Did you know?

- Three original ROM revisions share one FPGA image.
- The original board uses a 6502-family CPU and two AY-family sound generators.
- Native video is 256 × 240 at about 57.44 Hz, displayed vertically.

### Playing tips

Use the pistol and kick to clear enemies and work through temple rooms.

## Original arcade hardware

| Feature | Detail |
| --- | --- |
| Developer | Technos Japan |
| Year | 1984 |
| Display | Portrait (270°); original refresh |
| CPU | 6502-family, 1.5 MHz |
| ROM sets | mystston, myststono, myststonoi |

<a name="play-controls"></a>

## Pocket controls

<img src="../docs/assets/controls-mysterious_stones.svg" width="850" alt="Pocket control guide">

| Control | Action |
| --- | --- |
| D-pad | Move |
| A | Fire pistol |
| B | Kick |
| Start | Start |
| Select | Coin |
| R | Pause / resume |

<a name="pocket-setup"></a>

## ROM Builder and installation

Extract the ZIP to the root of your SD card. On Windows run the included [BAZSET ROM Builder](BAZSET_MysteriousStones_ROM_Builder.exe), select your legally obtained MAME ZIP and SD root. It validates the original chips and writes Assets/mystston/common/*.rom. Select the desired revision from the Pocket arcade menu. No ROMs included. See [the beginner guide](../docs/ROM_BUILDER_GUIDE.md).

## Developer information

Port of [Meathax's MiSTer source](https://github.com/meathax/meatsauce) with his permission; original credits and licenses retained in [NOTICE](NOTICE.txt), [LICENSES](LICENSES/) and [source provenance](PROVENANCE_P001.json). [Build steps](BUILD.md). P001: 2,116 ALMs, 211 RAM blocks, minimum internal slack +0.136 ns. External APF I/O timing is not fully constrained. Individual revisions, Dock, high-score persistence and complete PCB parity are not independently confirmed; runtime DIP UI and high-score persistence are not implemented.

[Compatibility](../docs/COMPATIBILITY.md) · [What's new](../docs/WHATS_NEW.md) · [Report a core issue](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) · [Slop Goblins Discord](https://discord.gg/epjZXhukK) · [X](https://x.com/bazset_)

**Happy Gaming!**
