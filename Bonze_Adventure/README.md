<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/ca3c316f-0e13-4df5-aecb-e4bcf017e406.jpg" alt="Bonze Adventure — Original Japanese promotional flyer" width="390">

# Bonze Adventure

**Taito • 1988 • ANALOGUE POCKET**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![STATUS](https://img.shields.io/badge/STATUS-RELEASED-238636?style=for-the-badge)

![CORE](https://img.shields.io/badge/CORE-1.0.0%20(P011)-8b5cf6?style=for-the-badge)

[![Download](https://img.shields.io/badge/DOWNLOAD-Pocket_Core-238636?style=for-the-badge&logo=github)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Bonze_Adventure/BonzeAdventure_Pocket.zip)

[ROM Builder tutorial](../docs/ROM_BUILDER_GUIDE.md) | [FPGA Source](source/) | [All BAZSET Cores](../)

</div>

---

## 🕹️ Welcome to Bonze Adventure!

Guide a Buddhist monk through a supernatural landscape of ghosts, snakes and strange creatures in Taito’s atmospheric 1988 action platformer.

## 📸 Original arcade artwork & screenshots

<table>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/ca3c316f-0e13-4df5-aecb-e4bcf017e406.jpg" alt="Original Japanese promotional flyer" width="320"><br><b>Original Japanese promotional flyer</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/d60984cf-02c6-434d-aa59-a003f95a26ea.png" alt="Japanese arcade gameplay" width="320"><br><b>Japanese arcade gameplay</b></td></tr>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/f5daa3f3-2bcb-487b-bf6c-b0e72c9696e7.png" alt="Japanese title screen" width="320"><br><b>Japanese title screen</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/d9cdddc6-c5ce-45bc-888d-0671d4c575bc.png" alt="Original arcade circuit board" width="320"><br><b>Original arcade circuit board</b></td></tr>
</table>

*Images are original arcade references from the [LaunchBox Games Database](https://gamesdb.launchbox-app.com/games/images/11688-bonze-adventure), not BAZSET Pocket captures. Game imagery belongs to its respective rights holders.*

[Explore more arcade imagery](https://gamesdb.launchbox-app.com/games/images/11688-bonze-adventure) · [Additional arcade reference](https://www.arcade-history.com/game/314/bonze-adventure)

## 💡 Did you know?

- The Japanese arcade title is Jigoku Meguri, roughly meaning a tour of hell.
- The monk's weapon is inspired by Buddhist prayer beads.
- The coloured projectiles can become larger as power-ups are collected.
- The arcade release dates to June 1988, according to Arcade History.

*Historical references: [Arcade history](https://www.arcade-history.com/game/1221/jigoku-meguri) · [Additional reference](https://www.arcade-history.com/game/314/bonze-adventure).*

## 🏆 Playing tips

Collect projectile upgrades and learn the timing of jumps across dangerous platforms.

## 🛠️ Inside the arcade hardware

Motorola 68000, Zilog Z80 and Yamaha YM2610 audio.

## Game information

| | Details |
|---|---|
| Publisher | Taito |
| Year | 1988 |
| Genre | Action platformer |
| Display | Horizontal |
| Pocket release | 1.0.0 (P011), owner-tested |

## Pocket controls

| Pocket control | Action |
|---|---|
| D-pad | Move |
| A | Fire |
| B | Jump |
| Select | Coin |
| Start | Start |
| R | Service |

![Bonze Adventure controller guide](../docs/assets/controls-bonze_adventure.svg)

## ROM Builder and installation

**Both ZIPs are required.** Use your own compatible MAME ROM files; the package contains no game ROMs.

| Browse field | Required archive | Verification |
|---|---|---|
| Main game ROM | `bonzeadv.zip` | World set, including `cchip_b41-05.43` (8,192 bytes, CRC32 `75c52553`) |
| C-chip BIOS ROM | `cchip.zip` | `cchip_upd78c11.bin` (4,096 bytes, CRC32 `43021521`) |

1. [Download the Pocket ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Bonze_Adventure/BonzeAdventure_Pocket.zip).
2. Extract and copy the Cores, Platforms and Assets folders to your Pocket SD root.
3. Run `BAZSET_BonzeAdventure_ROM_Builder.exe` on Windows. Browse separately for both archives.
4. Select your SD root and click **VERIFY & BUILD ROM**. The output is `Assets/bonzeadv/common/bonzeadv.rom`.
5. Launch Bonze Adventure from openFPGA Arcade.

[Illustrated ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) | [Report a core bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

## Developer information

P011 hardware-tested bitstream is unchanged; only public metadata and the ROM Builder were updated. Fitter: 11,520 / 18,480 ALMs, 211 / 308 RAM blocks. All constrained timing corners passed; external I/O timing remains incompletely constrained. Dock and multiplayer have not been independently qualified.

[Build instructions](BUILD.md) | [Exact P011 source](source/) | [ROM Builder source](tools/rom_builder/) | [Licenses and notices](NOTICE.txt) | [Artifact hashes](RELEASE_SHA256.json)

## Credits and references

Original arcade title: Taito. [Museum of the Game — Bonze Adventure](https://www.arcade-museum.com/Videogame/bonze-adventure) provides historical reference information. FPGA port by BAZSET. C-chip RTL by Raki; fx68k, jt2610 and jt51 upstream notices are included. Analogue Pocket Framework copyright Analogue Enterprises Limited; see the original source headers and license terms. Game names and historical references belong to their respective rights holders.

<div align="center">

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) • [X / Twitter](https://x.com/bazset_)

**Happy Gaming!**

</div>
