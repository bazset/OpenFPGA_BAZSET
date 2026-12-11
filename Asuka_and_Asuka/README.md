<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="https://images.launchbox-app.com/de7b0a91-8dc4-4eb3-be92-0457bb151836.jpg" alt="Asuka &amp; Asuka - Original arcade promotional flyer" width="390">

# Asuka & Asuka

**TAITO · 1988/1989 · ANALOGUE POCKET**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![STATUS](https://img.shields.io/badge/STATUS-RELEASED-22863a?style=for-the-badge)

[Download Asuka & Asuka 1.0.0](Asuka_Pocket.zip) | [All BAZSET Cores](../)

</div>

---

## Welcome to Asuka & Asuka!

Pilot a time-travelling fighter through historic battlefields in Taito's vertical shooter. Fight enemy aircraft and unusual bosses as you travel across different periods of Earth's history.

## Original arcade artwork & screenshots

<table>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/de7b0a91-8dc4-4eb3-be92-0457bb151836.jpg" alt="Original arcade flyer" width="320"><br><b>Original arcade flyer</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/e2ff8b09-2020-4bb4-b250-471da126ce4a.png" alt="Original arcade gameplay" width="240"><br><b>Arcade gameplay</b></td></tr>
<tr><td align="center" width="50%"><img src="https://images.launchbox-app.com/70be960f-4561-4b58-a9dd-50a1933ee906.png" alt="Original arcade title screen" width="240"><br><b>Arcade title screen</b></td><td align="center" width="50%"><img src="https://images.launchbox-app.com/7233c25e-7300-4ae8-bb0e-f13c6c336a7a.png" alt="Original arcade circuit board" width="320"><br><b>Original arcade PCB</b></td></tr>
</table>

*Original arcade references from the [LaunchBox Games Database](https://gamesdb.launchbox-app.com/games/images/11637-asuka-asuka), not BAZSET Pocket captures. Artwork belongs to its respective rights holders.*

## Did you know?

- MAME's original board record is dated 1988; Japanese trade magazine Game Machine announced a February 20, 1989 release.
- The four-round adventure includes ancient Egypt and World War II.
- The original arcade supports two simultaneous players.
- The original game uses a vertical raster display.

*Historical references: [Museum of the Game](https://www.arcade-museum.com/tech-center/machine/asuka) · [Game Machine, February 1, 1989](https://onitama.tv/gamemachine/pdf/19890201p.pdf#page=10).*

## Playing tips

Keep moving to avoid enemy fire and watch the attack patterns of each boss. Learn the timing of enemy waves before pushing further up the screen.

## Inside the arcade hardware

| Component | Original hardware |
| --- | --- |
| Main CPU | Motorola 68000 (8 MHz) |
| Sound CPU | Zilog Z80 (4 MHz) |
| Audio | Yamaha YM2151 and OKI MSM5205 |
| Display | Vertical raster |
| Controls | 8-way joystick, two action buttons per player |

## Pocket controls

| Pocket | Action |
| --- | --- |
| D-pad | Move |
| A | Fire |
| B | Bomb |
| Select | Coin |
| Start | Start |
| R | Service |

Vertical display; owner-tested on Pocket. Multiplayer and Dock have not been independently qualified.

## Release 1.0.0 (P011)

The first public release uses the exact P011 bitstream confirmed working on Analogue Pocket by BAZSET. The source snapshot and builder are included in this repository.

| | Details |
| --- | --- |
| Original manufacturer | Taito |
| Arcade era | 1988/1989 |
| Genre | Vertical scrolling shooter |
| Target platform | Analogue Pocket |
| Status | **Released** |
| Public release | [ROM-free ZIP](Asuka_Pocket.zip) |

P011 corrects SDRAM read capture timing and sprite-cache write-data capture. Earlier private black-screen builds are superseded. This release does not claim exhaustive qualification of every feature.

## Installation

1. Download [Asuka_Pocket.zip](Asuka_Pocket.zip) and extract Cores, Platforms and Assets to the root of your Pocket SD card.
2. Run `BAZSET_Asuka_ROM_Builder.exe` on Windows. Select your own MAME `asuka.zip` (World), select the SD-card root or a staging folder, and click Build.
3. The builder validates chip CRCs, output size (2,359,296 bytes) and SHA-256 before writing `Assets/asuka/common/asuka.rom`. If using a staging folder, copy that generated file to the SD card.
4. Launch openFPGA > Arcade > Asuka & Asuka and select `asuka.rom`.

No game ROMs are distributed. The builder's P009 label identifies the unchanged ROM assembly baseline used by P011. See [build instructions](BUILD.md), [release verification](RELEASE_SHA256.json), and [source notices](NOTICE.txt).

## Credits and references

Original arcade title: Taito. [Arcade hardware reference](https://www.arcade-museum.com/tech-center/machine/asuka) · [Game Machine trade coverage](https://onitama.tv/gamemachine/pdf/19890201p.pdf#page=10) · [Original arcade imagery](https://gamesdb.launchbox-app.com/games/images/11637-asuka-asuka). Upstream FPGA contributor credits and licenses are preserved in the source snapshot; see [NOTICE.txt](NOTICE.txt).

<div align="center">

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) · [X / Twitter](https://x.com/bazset_)

**Happy Gaming!**

</div>
