# Solomon's Key (Tecmo, 1986) - Analogue Pocket

[![Download core](https://img.shields.io/badge/DOWNLOAD-1.0.0-395f9f?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Solomons_Key/SolomonsKey_Pocket.zip)

**Working on Pocket - owner-tested P002, 1.0.0.** Formal timing closure is outstanding; the owner reported the exact bitstream worked perfectly. No game ROMs included.

[Beginner ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) | [Report a bug](https://github.com/bazset/OpenFPGA_BAZSET/issues)

Use Dana's magic to manipulate blocks, find the key and reach the exit in a puzzle-platforming race against the clock.

## Original arcade references

<table><tr><td><img src="https://images.launchbox-app.com/b077492e-6f15-49bc-aea1-dfd18ef50840.jpg" alt="Original Japanese arcade flyer" width="280"></td><td><img src="https://images.launchbox-app.com/f66cf5ee-6e2a-4b46-856e-b9838a6e6330.png" alt="Original arcade gameplay" width="280"></td></tr></table>

[Original US marquee](https://images.launchbox-app.com/ab71d28a-66c7-43f4-a757-52c3fc4349d9.jpg) | [More historical artwork](https://gamesdb.launchbox-app.com/games/images/38967-solomons-key). Original arcade reference images, not Pocket captures; artwork belongs to its rights holders.

## Did you know?

- Tecmo released the original arcade game in 1986.
- The arcade and home versions were developed at the same time, unusual for the era.
- Dana's block-making magic is used to solve rooms under time pressure.

[Arcade Archives history](https://www.arcadearchives.com/en/title/aca-009/) | [Arcade reference gallery](https://gamesdb.launchbox-app.com/games/images/38967-solomons-key)

## Game information

| | Details |
|---|---|
| Developer / publisher | Tecmo |
| Year | 1986 |
| Genre | Action puzzle platformer |
| Hardware | Z80 main and sound CPUs; YM2149 PSGs |
| Pocket display | Horizontal 256 x 224 |
| Version | 1.0.0 (P002), Dec 12, 2026 |
| Status | Owner-confirmed working; formal timing closure outstanding |

## Pocket controls

D-pad: move; A: Block; B: Magic; Select: Coin; Start: Start 1P; X: Start 2P. Multiplayer, Dock, pause and score saving are not independently qualified.

## Installation

1. [Download Solomon's Key](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Solomons_Key/SolomonsKey_Pocket.zip) and extract.
2. Copy Cores, Platforms and Assets to the root of the Pocket SD card.
3. Open the included BAZSET_SolomonsKey_ROM_Builder.exe (Windows). Select your own solomon.zip and choose the SD root.
4. The builder validates the archive and places solomon.rom in Assets/solomon/common/ (266,240 bytes).
5. Launch Solomon's Key from Arcade.

The GUI builder was verified with the owner's local archive and standalone GUI startup. No game ROMs are provided.

## Source and credits

[Source](source/apf_p002/) | [Build documentation](BUILD.md) | [Qualification](DEVELOPMENT.md) | [Checksums](RELEASE_SHA256.json).

Original arcade game by Tecmo. Existing GPL arcade hardware implementation from [MiSTer-devel/Arcade-SolomonsKey_MiSTer](https://github.com/MiSTer-devel/Arcade-SolomonsKey_MiSTer), commit a566454bf557b9587ec34a3c79f72f08a2b746ff, and its original source-header contributors. Pocket framework adaptation, verification and branding by BAZSET; [notices](NOTICE.txt) and [GPL license](COPYING). No game ROMs or private footage are distributed.

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) | [Slop Goblins Discord](https://discord.gg/epjZXhukK) | [X](https://x.com/bazset_)

**Happy Gaming!**
