<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/3b92350c-4298-4b34-a122-b253d26e4983.jpg" alt="Mug Smashers — Original arcade marquee" width="520">

# Mug Smashers

**Electronic Devices • 1990 • ANALOGUE POCKET**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![STATUS](https://img.shields.io/badge/STATUS-RELEASED-238636?style=for-the-badge)

[![DOWNLOAD](https://img.shields.io/badge/DOWNLOAD-Pocket%20ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mug_Smashers/MugSmashers_Pocket.zip)
![VERSION](https://img.shields.io/badge/CORE-1.0.0%20(P012)-238636?style=for-the-badge)

[ROM Builder tutorial](../docs/ROM_BUILDER_GUIDE.md) | [All BAZSET Cores](../)

</div>

---

## 🕹️ Welcome to Mug Smashers!

A bold, colourful early-1990s street brawler from Italy. Take on gangs of enemies, grab weapons and battle through the streets in classic side-scrolling arcade style.

## 📸 Original arcade artwork & screenshots

<table>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/3b92350c-4298-4b34-a122-b253d26e4983.jpg" alt="Original arcade marquee" width="320"><br><b>Original arcade marquee</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/ef854ba8-30de-4330-b1d5-1b4ce29be4b1.png" alt="Original arcade title screen" width="320"><br><b>Original arcade title screen</b></td></tr>
</table>

*Images are original arcade references from the [LaunchBox Games Database](https://gamesdb.launchbox-app.com/games/details/37755), not BAZSET Pocket captures. Game imagery belongs to its respective rights holders.*

[Explore more arcade imagery](https://gamesdb.launchbox-app.com/games/details/37755) · [Additional arcade reference](https://www.mobygames.com/game/77261/mug-smashers/screenshots/arcade/830689/)

## 💡 Did you know?

- Arcade History credits Electronic Devices in Milan and the English studio 3-D Games.
- The original cabinet accommodates two players.
- The original hardware pairs a Motorola 68000 with a Z80 audio processor.
- Pickup weapons include blades and tools, adding variety to the brawling.

*Historical references: [Arcade history](https://www.arcade-history.com/game/1701/mug-smashers) · [Additional reference](https://www.mobygames.com/game/77261/mug-smashers/screenshots/arcade/830689/).*

## 🏆 Playing tips

Watch for dropped weapons and use movement to keep enemies from surrounding you.

## 🛠️ Inside the arcade hardware

Motorola 68000; Zilog Z80; Yamaha YM2151 and OKI6295.

## 🎮 Pocket controls

Original arcade: eight-way joystick, three buttons. Pocket mapping:

| Pocket input | Action |
| --- | --- |
| D-pad | Move |
| B | Punch |
| A | Jump |
| X | Kick |
| Start | Start |
| Select | Coin |

![Mug Smashers illustrated controls](../docs/assets/controls-mug_smashers.svg)

## Release 1.0.0 (P012)

The original P011 framework readiness repair was retained. P012 corrects the OKI sound effect level by +12.04 dB relative to the previous mixer, preserves FM music gain, and saturates mixed audio instead of wrapping. The owner tested P012 on original Pocket hardware and reported the result was perfect. All 144 reported timing checks were nonnegative (minimum +0.107 ns). The public archive uses the exact hardware-tested bitstream, with Library-compatible metadata. Dock, multiplayer and original PCB analog audio parity have not been independently qualified.

| | Details |
| --- | --- |
| Original publisher | Electronic Devices |
| Original arcade era | 1990 |
| Genre | Scrolling beat-em-up |
| Target platform | Analogue Pocket |
| Display | Horizontal |
| Status | Released, owner hardware tested |
| FPGA revision | P012 |

## ROM Builder and installation

1. Download and extract the Pocket ZIP directly to the root of the SD card.
2. Run BAZSET_MugSmashers_Pocket_ROM_Builder.exe on Windows.
3. Select your own compatible mugsmash.zip and the SD card root.
4. The builder checks the input chip CRCs and final SHA-256, creating Assets/mugsmash/common/mugsmash.rom (6,062,080 bytes).
5. Launch Mug Smashers from openFPGA.

No original game ROMs are included. [Illustrated guide](../docs/ROM_BUILDER_GUIDE.md) | [ROM Builder source](tools/rom_builder/) | [Beginner instructions](START_HERE.txt).

## Developer information

[Build instructions](BUILD.md) | [Exact corresponding FPGA sources](source/) | [Source hashes](P012_SOURCE_SHA256.json) | [Release verification](RELEASE_VERIFICATION.json) | [License and notices](NOTICE.txt).

The source hierarchy is self-contained for Quartus Prime 17.0.2 Lite with Cyclone V support; it requires no game ROM to compile. The original framework headers and upstream licenses are retained.

## Credits and references

Original arcade title: Electronic Devices. [Museum of the Game — Mug Smashers](https://www.arcade-museum.com/Videogame/mug-smashers) provides historical reference information. FPGA implementation by BAZSET, with FX68K, JT51/JT6295, TV80 and Analogue Pocket Framework contributions; see the included upstream licenses and notices. Game names and historical references belong to their respective rights holders.

<div align="center">

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) • [Slop Goblins Discord](https://discord.gg/epjZXhukK) | [X / Twitter](https://x.com/bazset_)

**Happy Gaming!**

</div>
