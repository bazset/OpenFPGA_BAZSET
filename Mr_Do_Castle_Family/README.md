<div align="center">

<img src="../docs/assets/bazset-logo-transparent.png" alt="BAZSET" width="220">

<h3>OpenFPGA COLLECTION</h3>

<img src="artwork/docastlefamily.png" alt="Universal arcade hardware marquee" width="521">

# Universal Do! Castle Family

**UNIVERSAL · 1983–1987 · ANALOGUE POCKET**

![Core](https://img.shields.io/badge/CORE-1.0.0-8b5cf6?style=for-the-badge)
![Platform](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge)
![Status](https://img.shields.io/badge/STATUS-Hardware_tested-2ea44f?style=for-the-badge)

[Download Pocket core](DoCastleFamily_Pocket.zip) · [Windows ROM Builder](BAZSET_DoCastle_Family_ROM_Builder.exe) · [Installation tutorial](../docs/ROM_BUILDER_GUIDE.md)

[Follow BAZSET](https://www.patreon.com/c/bazset) · [X / Twitter](https://x.com/bazset_) · [FPGA Source](source/) · [All BAZSET Cores](../)

</div>

---

## Welcome to Universal Do! Castle Family

Nine arcade games in one shared Arcade Multi core. Choose a game from the library or switch via Core Settings > Arcade Game without manually leaving the core. A clean FPGA reload is expected.

The exact B01/P005 bitstream was owner-tested and reported working. All 76 internal timing checks passed; external APF I/O timing remains unspecified.

## Arcade artwork and reference

<img src="artwork/docastlefamily.png" alt="Grayscale Universal hardware marquee" width="521">

[Original Universal 1983 arcade flyer](https://flyers.arcade-museum.com/videogames/show/1510) — the source of the included monochrome marquee. Historical artwork, not a Pocket gameplay capture.

### Did you know?

- Mr. Do’s Castle and Mr. Do! vs. Unicorns share the 1983 hardware family.
- The nine supported games span 1983–1987, including two soccer variants with dual-stick controls.
- The three portrait titles and six landscape titles use the same FPGA image, with the display mode selected per title.

### Playing tips

In Castle and Unicorns, use the hammer action to navigate the arcade’s challenges. Try the different styles in the collection, and use Pause to take a break.

### Arcade hardware and game information

This port preserves the original Universal board RTL including its T80-compatible Z80 processors, JT89 sound and JT5205 ADPCM support. Native active raster is 240 × 192; per-title rotation is applied by Pocket.

### Games supported

| Game | MAME archive | Orientation |
| --- | --- | --- |
| American Soccer | asoccer.zip | Landscape |
| Do! Run Run | dorunrun.zip | Landscape |
| Indoor Soccer | idsoccer.zip | Landscape |
| Jumping Jack | jjack.zip | Portrait |
| Kick Rider | kickridr.zip | Landscape |
| Mr. Do! vs. Unicorns | douni.zip | Portrait |
| Mr. Do's Castle | docastle.zip | Portrait |
| Mr. Do's Wild Ride | dowild.zip | Landscape |
| Super Pierrot | spiero.zip | Landscape |

### Controls

<img src="../docs/assets/controls-mr_do_castle_family.svg" alt="Default Pocket control guide" width="850">

- D-pad: movement; A/B/X/Y: game-specific actions (named per game).
- Start: start; Select: insert coin; R: toggle pause (remappable).
- Indoor/American Soccer: D-pad left stick, A/B/X/Y right stick.

### Install

Extract the ZIP to the SD root, including Presets. Run the supplied standalone branded Windows ROM Builder using your own MAME 0.288 ZIPs and select the SD root. No game ROMs are supplied. Choose Arcade Multi > Universal Do! Castle Hardware.

### Credits

Original Universal arcade hardware; board FPGA implementation by [Meathax](https://github.com/meathax/meatsauce), pinned commit 00383ea96e0ba72af8039b32b895a952eec2d832. Analogue Pocket integration by BAZSET. JT89/JT5205 and T80 notices retained. Artwork: [Universal 1983 archival flyer](https://flyers.arcade-museum.com/videogames/show/1510), International Arcade Museum TAFA.

BAZSET confirmed upstream redistribution permission. Further gameplay/Dock coverage not claimed.

## Follow BAZSET

[Patreon](https://www.patreon.com/c/bazset) · [Slop Goblins Discord](https://discord.gg/epjZXhukK) · [X](https://x.com/bazset_) · [Report a core bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

**Happy Gaming!**
