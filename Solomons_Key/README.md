<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/b077492e-6f15-49bc-aea1-dfd18ef50840.jpg" alt="Solomon's Key original arcade flyer" width="520">

# Solomon's Key

**TECMO &middot; 1986 &middot; ANALOGUE POCKET**

![Core](https://img.shields.io/badge/CORE-1.0.0-8b5cf6?style=for-the-badge)
![Platform](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![Release](https://img.shields.io/badge/POCKET-Download_available-2ea44f?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Pocket_Core_1.0.0-238636?style=for-the-badge&logo=github)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Solomons_Key/SolomonsKey_Pocket.zip)

[![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder_EXE-238636?style=for-the-badge&logo=windows)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Solomons_Key/BAZSET_SolomonsKey_ROM_Builder.exe)

[![How to install](https://img.shields.io/badge/START_HERE-ROM_Builder_Tutorial-f5bc2b?style=for-the-badge)](../docs/ROM_BUILDER_GUIDE.md)

[Follow BAZSET](https://www.patreon.com/c/bazset) &middot; [X / Twitter](https://x.com/bazset_) &middot; [FPGA Source](source/) &middot; [All BAZSET Cores](../)

</div>

---

## Welcome to Solomon's Key!

Guide Dana through puzzle-packed rooms, create and break blocks, dodge enemies and reach the exit with the key before time runs out.

**Now available for Analogue Pocket.** BAZSET's exact P002 bitstream was owner-tested and reported working perfectly. Formal timing closure remains outstanding; no unverified features are claimed.

## Screenshots

<table>
<tr>
<td align="center" width="50%"><img src="https://images.launchbox-app.com/f66cf5ee-6e2a-4b46-856e-b9838a6e6330.png" alt="Original arcade gameplay" width="320"><br><b>Original arcade gameplay</b></td>
<td align="center" width="50%"><img src="https://images.launchbox-app.com/f062195d-4f4b-4397-9e30-440414605694.png" alt="Another original arcade room" width="320"><br><b>Another arcade room</b></td>
</tr>
<tr>
<td align="center" width="50%"><img src="https://images.launchbox-app.com/60b7f49e-4c22-4297-95de-e5a2dece5ae1.png" alt="Original title screen" width="320"><br><b>Original title screen</b></td>
<td align="center" width="50%"><img src="../docs/assets/marquees/solomon.png" alt="Pocket grayscale title logo" width="320"><br><b>Pocket marquee</b></td>
</tr>
</table>

*Historical arcade reference artwork from the [LaunchBox gallery](https://gamesdb.launchbox-app.com/games/images/38967-solomons-key), not Pocket captures. Artwork belongs to its respective rights holders.*

## Did you know?

- **Tecmo arcade classic:** released in 1986.
- **Two versions:** the arcade and home versions were developed at the same time, unusual for the era.
- **Puzzle magic:** Dana can manipulate blocks to reach items, keys and exits under time pressure.

*History: [Arcade Archives](https://www.arcadearchives.com/en/title/aca-009/).*

## Playing tips

Plan the route to the key and exit before committing to a jump. Use blocks to create safe paths and avoid enemy hazards.

[Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

## Inside the arcade hardware

- **Main and sound processors:** Zilog Z80
- **Sound:** YM2149 PSGs
- **Original display:** horizontal; Pocket active display 256 x 224

## Game information

| | Details |
| --- | --- |
| Developer | Tecmo |
| Original release year | 1986 |
| Genre | Action / Puzzle / Platformer |
| Main processor | Zilog Z80 |
| Sound hardware | YM2149 PSGs |
| Core platform | Analogue Pocket |
| Pocket port | BAZSET |
| Core version | 1.0.0 (P002) |
| Release date | December 12, 2026 |
| Status | Owner-tested working; formal timing closure outstanding |

## Pocket controls

<img src="../docs/assets/controls-solomons_key.svg" alt="Illustrated Solomon's Key controller guide" width="850">

| Button | Action |
| --- | --- |
| D-pad | Movement |
| A | Block |
| B | Magic |
| SELECT | Insert coin |
| START | Start 1P |
| X | Start 2P |

Multiplayer, Dock, pause and score saving are not independently qualified.

## Installation

1. [Download the Pocket core ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Solomons_Key/SolomonsKey_Pocket.zip) and extract to your PC.
2. Copy the Cores, Platforms and Assets folders to the Pocket SD root.
3. Double-click **BAZSET_SolomonsKey_ROM_Builder.exe**, supplied in the ZIP, or [download the standalone Windows EXE](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Solomons_Key/BAZSET_SolomonsKey_ROM_Builder.exe). No Python installation is required.
4. Select your own lawful solomon.zip, choose the Pocket SD root, and build.
5. Confirm the builder creates Assets/solomon/common/solomon.rom (266,240 bytes), then launch from Arcade.

The standalone WinForms builder uses the same BAZSET template as Chack'n Pop, verified with a local MAME archive and GUI startup. No original ROMs are included.

[Beginner ROM Builder tutorial](../docs/ROM_BUILDER_GUIDE.md)

---

## Source and credits

[Source](source/apf_p002/) | [Build documentation](BUILD.md) | [Qualification](DEVELOPMENT.md) | [Checksums](RELEASE_SHA256.json).

Original arcade game by Tecmo. Existing GPL arcade hardware implementation from [MiSTer-devel/Arcade-SolomonsKey_MiSTer](https://github.com/MiSTer-devel/Arcade-SolomonsKey_MiSTer), commit a566454bf557b9587ec34a3c79f72f08a2b746ff, and its original source-header contributors. Pocket framework adaptation, verification and branding by BAZSET; [notices](NOTICE.txt) and [GPL license](COPYING). No game ROMs or private footage are distributed.

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) | [Slop Goblins Discord](https://discord.gg/epjZXhukK) | [X](https://x.com/bazset_)

**Happy Gaming!**
