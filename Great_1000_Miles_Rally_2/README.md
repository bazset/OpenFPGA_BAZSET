<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/0678875f-f426-42c9-9754-8fcc462f8d82.jpg" alt="Great 1000 Miles Rally 2 original arcade flyer" width="420">

# Great 1000 Miles Rally 2

**KANEKO / 1995 / ANALOGUE POCKET**

![Core](https://img.shields.io/badge/CORE-B01%20(1.0.0)-8b5cf6?style=for-the-badge)
![Platform](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![Release](https://img.shields.io/badge/STATUS-Hardware%20tested-2ea44f?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Pocket_Core_B01-238636?style=for-the-badge&logo=github)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Great_1000_Miles_Rally_2/Great1000MilesRally2_Pocket.zip)
[![ROM Builder](https://img.shields.io/badge/ROM_BUILDER-Windows_EXE-f5bc2b?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Great_1000_Miles_Rally_2/BAZSET_Rally2_ROM_Builder.exe)
[![How to install](https://img.shields.io/badge/START_HERE-ROM_Builder_Tutorial-f5bc2b?style=for-the-badge)](../docs/ROM_BUILDER_GUIDE.md)

[Follow BAZSET](https://www.patreon.com/c/bazset) / [X / Twitter](https://x.com/bazset_) / [FPGA Source](source/) / [All BAZSET Cores](../)

</div>

---

## Welcome to Great 1000 Miles Rally 2!

Race classic sports cars along winding, timed courses in Kaneko's 1995 overhead arcade racer. Also known as Mille Miglia 2, the sequel challenges players to complete each stage against the clock.

## Screenshots & arcade artwork

<table>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/ee2112c7-0fa9-4a18-97a7-ad01b9043c3c.jpg" alt="Original arcade title screen" width="320"><br><b>Original arcade title screen</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/a96a4a3c-8fe8-42bd-a1ae-5cb5028333bf.png" alt="Original arcade gameplay" width="320"><br><b>Original arcade gameplay</b></td></tr>
</table>

*Historical reference images, not captures of the Pocket core. Flyer, screenshots and title artwork: [LaunchBox Games Database](https://gamesdb.launchbox-app.com/games/images/31640-mille-miglia-2-great-1000-miles-rally). Game imagery belongs to its respective rights holders.*

## Did you know?

- Kaneko released the game in 1995 as a sequel to its original Great 1000 Miles Rally.
- The arcade game lets players choose from ten cars.
- Original cabinets supported joystick/buttons or steering wheel/pedal configurations.

[Arcade history](https://gamesdb.launchbox-app.com/games/details/31640-mille-miglia-2-great-1000-miles-rally)

## Playing tips

Watch the corner indicators, brake early for tight bends, and accelerate on the exits to make the timer.

## Inside the arcade hardware

- Motorola 68000 main CPU; dual OKI MSM6295 sample playback; Kaneko Toybox interface.
- Original display: 320 x 240 horizontal (4:3).
- [MAME Kaneko driver](https://github.com/mamedev/mame/blob/mame0289/src/mame/kaneko/kaneko16.cpp)

## Game information

| Item | Details |
|---|---|
| Developer / publisher | Kaneko |
| Year | 1995 |
| Genre | Racing |
| Pocket core | B01 / 1.0.0 (P001) |
| Status | Released / owner hardware-tested |
| Supported set | Mille Miglia 2 (gtmr2a) |
| Dock / multiplayer | Not independently verified |

## Pocket controls

| Pocket control | Arcade action |
|---|---|
| D-pad | Steer |
| B | Accelerate |
| Y | Brake |
| Start | Start |
| Select | Coin |
| L | Pause |

<img src="../docs/assets/controls-great_1000_miles_rally_2.svg" alt="Pocket Rally 2 control guide" width="600">

## ROM Builder & installation

[Download the ROM-free Pocket ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Great_1000_Miles_Rally_2/Great1000MilesRally2_Pocket.zip). The native standalone Windows GUI EXE is included. [Download standalone ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Great_1000_Miles_Rally_2/BAZSET_Rally2_ROM_Builder.exe). Extract the SD folders, run the builder with your own MAME 0.289 merged gtmr2.zip, then select the SD root. It verifies the input and creates Assets/gtmr2/common/gtmr2a.rom (43,122,688 bytes). No game ROMs are supplied.

See [START_HERE](START_HERE.txt) and the [ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md).

## Developer information, build & credits

Owner confirmed P001 worked perfectly on Pocket. B01 keeps the exact FPGA image and updates only public packaging. Fitter: 12,056 ALMs / 252 M10Ks; minimum reported timing slack +0.087 ns, 132 analyzed rows, zero physical memory audit failures. See [build instructions](BUILD.md), [source hashes](SOURCE_SHA256.json), [timing receipt](TIMING_QUALIFICATION.json) and [validation](RELEASE_VALIDATION.json). [Notices](NOTICE.txt), [license](LICENSE), [MAME BSD notice](MAME-BSD-3-Clause.txt). Thanks to the original Kaneko core contributors, FX68K, JT6295, MAME and Analogue.

[Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

[Patreon](https://www.patreon.com/bazset) / [X](https://x.com/bazset_)

**Happy Gaming!**
