<a name="cabinet"></a>

<div align="center">

<a href="https://bazset.github.io/OpenFPGA_BAZSET/"><img src="../docs/assets/bazset-logo-transparent.png" width="68" alt="BAZSET" align="middle"></a> &nbsp; <strong><a href="https://bazset.github.io/OpenFPGA_BAZSET/">OpenFPGA COLLECTION</a></strong>

<a href="https://bazset.github.io/OpenFPGA_BAZSET/#technos6502"><img src="../docs/assets/arcade/technos6502/marquee-color.jpg" alt="Technos 6502 marquee" width="800"></a>

# Technos 6502

**Technos Japan 6502 boards - ANALOGUE POCKET - Arcade Multi**

![PLATFORM](https://img.shields.io/badge/PLATFORM-openFPGA-555?style=for-the-badge) ![STATUS](https://img.shields.io/badge/STATUS-RELEASED-16a34a?style=for-the-badge) ![CORE](https://img.shields.io/badge/CORE-1.0.0-555?style=for-the-badge)

[![Download core](https://img.shields.io/badge/DOWNLOAD-CORE_ZIP-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6502/Technos6502_Pocket.zip) [![ROM Builder EXE](https://img.shields.io/badge/DOWNLOAD-Windows_ROM_Builder-238636?style=for-the-badge)](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6502/BAZSET_Technos6502_ROM_Builder.exe)

[ROM Builder guide](../docs/ROM_BUILDER_GUIDE.md) - [MRA recipes](mra/README.md) - [Source](source/) - [All BAZSET cores](../)

[Controls](#play-controls) - [Playing tips](#play-tips) - [Setup](#pocket-setup) - [Games](#arcade-board)

</div>

---

## Welcome

Renegade, Super Dodge Ball, U.S. Championship V'Ball, Mat Mania and more of the Technos Japan 6502 boards in one Arcade Multi core. Owner-tested on Analogue Pocket. 26 selectable sets. Pick another game from the core settings menu with **Arcade Game**. Vertical games keep their shape.

<a name="play-controls"></a>

<!-- BAZSET_MAME_SCREENSHOTS_START -->
## Game-by-game arcade screenshots

<details><summary>View all 26 game/set screenshots</summary>

One original-arcade screenshot for **each checked-in MRA set** in this core. Regional, revision and bootleg MRA variants remain separate. Additional custom-builder entries have one representative screenshot for the game. These are historical MAME images, **not BAZSET Pocket captures**. Each image links to the matching MAME machine record.

<table>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dogfgt"><img src="../docs/assets/references/technos6502/mame/dogfgt.png" alt="Acrobatic Dog-Fight — original arcade gameplay screenshot" width="220"></a><br><b>Acrobatic Dog-Fight</b><br><a href="https://data.spludlow.co.uk/mame/machine/dogfgt">MAME set: dogfgt</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dogfgtu"><img src="../docs/assets/references/technos6502/mame/dogfgtu.png" alt="Acrobatic Dog-Fight (USA) — original arcade gameplay screenshot" width="220"></a><br><b>Acrobatic Dog-Fight (USA)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dogfgtu">MAME set: dogfgtu</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bogeyman"><img src="../docs/assets/references/technos6502/mame/bogeyman.png" alt="Bogey Manor — original arcade gameplay screenshot" width="220"></a><br><b>Bogey Manor</b><br><a href="https://data.spludlow.co.uk/mame/machine/bogeyman">MAME set: bogeyman</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/dogfgtj"><img src="../docs/assets/references/technos6502/mame/dogfgtj.png" alt="But-Ten Ohara&#x27;s Suit-Cha Luck-A Dog-Fight (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>But-Ten Ohara&#x27;s Suit-Cha Luck-A Dog-Fight (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/dogfgtj">MAME set: dogfgtj</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/excthour"><img src="../docs/assets/references/technos6502/mame/excthour.png" alt="Exciting Hour — original arcade gameplay screenshot" width="220"></a><br><b>Exciting Hour</b><br><a href="https://data.spludlow.co.uk/mame/machine/excthour">MAME set: excthour</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/maniach"><img src="../docs/assets/references/technos6502/mame/maniach.png" alt="Mania Challenge — original arcade gameplay screenshot" width="220"></a><br><b>Mania Challenge</b><br><a href="https://data.spludlow.co.uk/mame/machine/maniach">MAME set: maniach</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/maniach2"><img src="../docs/assets/references/technos6502/mame/maniach2.png" alt="Mania Challenge (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>Mania Challenge (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/maniach2">MAME set: maniach2</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/matmania"><img src="../docs/assets/references/technos6502/mame/matmania.png" alt="Mat Mania — original arcade gameplay screenshot" width="220"></a><br><b>Mat Mania</b><br><a href="https://data.spludlow.co.uk/mame/machine/matmania">MAME set: matmania</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/mystston"><img src="../docs/assets/references/technos6502/mame/mystston.png" alt="Mysterious Stones- Dr. John&#x27;s Adventure — original arcade gameplay screenshot" width="220"></a><br><b>Mysterious Stones- Dr. John&#x27;s Adventure</b><br><a href="https://data.spludlow.co.uk/mame/machine/mystston">MAME set: mystston</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/myststono"><img src="../docs/assets/references/technos6502/mame/myststono.png" alt="Mysterious Stones- Dr. Kick In Adventure — original arcade gameplay screenshot" width="220"></a><br><b>Mysterious Stones- Dr. Kick In Adventure</b><br><a href="https://data.spludlow.co.uk/mame/machine/myststono">MAME set: myststono</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/myststonoi"><img src="../docs/assets/references/technos6502/mame/myststonoi.png" alt="Mysterious Stones- Dr. Kick In Adventure (Itisa PCB) — original arcade gameplay screenshot" width="220"></a><br><b>Mysterious Stones- Dr. Kick In Adventure (Itisa PCB)</b><br><a href="https://data.spludlow.co.uk/mame/machine/myststonoi">MAME set: myststonoi</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/kuniokunb"><img src="../docs/assets/references/technos6502/mame/kuniokunb.png" alt="Nekketsu Kouha Kunio-Kun (Japan Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Nekketsu Kouha Kunio-Kun (Japan Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/kuniokunb">MAME set: kuniokunb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/kuniokun"><img src="../docs/assets/references/technos6502/mame/kuniokun.png" alt="Nekketsu Kouha Kunio-Kun (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Nekketsu Kouha Kunio-Kun (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/kuniokun">MAME set: kuniokun</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nkdodge"><img src="../docs/assets/references/technos6502/mame/nkdodge.png" alt="Nekketsu Koukou Dodgeball Bu (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>Nekketsu Koukou Dodgeball Bu (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/nkdodge">MAME set: nkdodge</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/nkdodgeb"><img src="../docs/assets/references/technos6502/mame/nkdodgeb.png" alt="Nekketsu Koukou Dodgeball Bu (Japan, Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Nekketsu Koukou Dodgeball Bu (Japan, Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/nkdodgeb">MAME set: nkdodgeb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/renegade"><img src="../docs/assets/references/technos6502/mame/renegade.png" alt="Renegade — original arcade gameplay screenshot" width="220"></a><br><b>Renegade</b><br><a href="https://data.spludlow.co.uk/mame/machine/renegade">MAME set: renegade</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/renegadeb"><img src="../docs/assets/references/technos6502/mame/renegadeb.png" alt="Renegade (US Bootleg) — original arcade gameplay screenshot" width="220"></a><br><b>Renegade (US Bootleg)</b><br><a href="https://data.spludlow.co.uk/mame/machine/renegadeb">MAME set: renegadeb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/spdodgeb"><img src="../docs/assets/references/technos6502/mame/spdodgeb.png" alt="Super Dodge Ball — original arcade gameplay screenshot" width="220"></a><br><b>Super Dodge Ball</b><br><a href="https://data.spludlow.co.uk/mame/machine/spdodgeb">MAME set: spdodgeb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/ssozumo"><img src="../docs/assets/references/technos6502/mame/ssozumo.png" alt="Syusse Oozumou — original arcade gameplay screenshot" width="220"></a><br><b>Syusse Oozumou</b><br><a href="https://data.spludlow.co.uk/mame/machine/ssozumo">MAME set: ssozumo</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/tagteam"><img src="../docs/assets/references/technos6502/mame/tagteam.png" alt="Tag Team Wrestling — original arcade gameplay screenshot" width="220"></a><br><b>Tag Team Wrestling</b><br><a href="https://data.spludlow.co.uk/mame/machine/tagteam">MAME set: tagteam</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bigprowr"><img src="../docs/assets/references/technos6502/mame/bigprowr.png" alt="The Big Pro Wrestling! — original arcade gameplay screenshot" width="220"></a><br><b>The Big Pro Wrestling!</b><br><a href="https://data.spludlow.co.uk/mame/machine/bigprowr">MAME set: bigprowr</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/bigprowra"><img src="../docs/assets/references/technos6502/mame/bigprowra.png" alt="The Big Pro Wrestling! (Set 2) — original arcade gameplay screenshot" width="220"></a><br><b>The Big Pro Wrestling! (Set 2)</b><br><a href="https://data.spludlow.co.uk/mame/machine/bigprowra">MAME set: bigprowra</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vball"><img src="../docs/assets/references/technos6502/mame/vball.png" alt="U.S. Championship V&#x27;ball — original arcade gameplay screenshot" width="220"></a><br><b>U.S. Championship V&#x27;ball</b><br><a href="https://data.spludlow.co.uk/mame/machine/vball">MAME set: vball</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vball2pjb"><img src="../docs/assets/references/technos6502/mame/vball2pjb.png" alt="U.S. Championship V&#x27;ball (Bootleg Of Japan Set) — original arcade gameplay screenshot" width="220"></a><br><b>U.S. Championship V&#x27;ball (Bootleg Of Japan Set)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vball2pjb">MAME set: vball2pjb</a></td></tr>
<tr><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vballb"><img src="../docs/assets/references/technos6502/mame/vballb.png" alt="U.S. Championship V&#x27;ball (Bootleg Of US Set) — original arcade gameplay screenshot" width="220"></a><br><b>U.S. Championship V&#x27;ball (Bootleg Of US Set)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vballb">MAME set: vballb</a></td><td align="center" width="33%"><a href="https://data.spludlow.co.uk/mame/machine/vball2pj"><img src="../docs/assets/references/technos6502/mame/vball2pj.png" alt="U.S. Championship V&#x27;ball (Japan) — original arcade gameplay screenshot" width="220"></a><br><b>U.S. Championship V&#x27;ball (Japan)</b><br><a href="https://data.spludlow.co.uk/mame/machine/vball2pj">MAME set: vball2pj</a></td></tr>
</table>

</details>

*Screenshot source: [Spludlow Data Web — MAME machine database](https://data.spludlow.co.uk/). Image attribution and exact set-name mapping are recorded in [SCREENSHOT_SOURCE_AUDIT.tsv](../docs/SCREENSHOT_SOURCE_AUDIT.tsv).*

<!-- BAZSET_MAME_SCREENSHOTS_END -->

## Did you know?

- Renegade is the Western version of Nekketsu Kōha Kunio-kun, with its graphics redrawn for the new setting. ([source](https://www.exotica.org.uk/wiki/Lost_In_Translation/Renegade))
- Super Dodge Ball (1987) stars the same Kunio series in Japan. ([source](https://en.wikipedia.org/wiki/Technos_Japan))
- Mat Mania, a 1985 Technos wrestling game, is known in Japan as Exciting Hour. ([source](https://en.wikipedia.org/wiki/Technos_Japan))

<a name="play-tips"></a>

## Playing tips

- In Renegade, do not let enemies surround you; attack behind as well as in front.
- In Super Dodge Ball, practise catching before throwing big shots.
- In the wrestling games, wear your opponent down before going for the pin.

## The hardware

Technos Japan's mid-1980s arcade boards built around 6502-family processors.

## Pocket controls

| Pocket | Game action |
|---|---|
| D-pad | Move |
| A / B / X / Y | Buttons 1 to 4, as each game uses them |
| Select | Coin |
| Start | Player 1 start |
| R | Player 2 start |

<a name="pocket-setup"></a>

## Installation

1. Download the [ROM-free ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6502/Technos6502_Pocket.zip) and extract it to the root of your Pocket SD card.
2. Run `BAZSET_Technos6502_ROM_Builder.exe`, choose a game version and your own MAME ZIP or folder.
3. Choose the SD card root and build. Files go to `Assets/technos6502/common/`.
4. Open openFPGA > Arcade Multi > Technos 6502 Multicore.

No game ROMs are included.

## Testing and known limits

Owner-tested; timing passes (+0.118 ns worst slack); not every set individually verified; high scores are not saved; no DIP switch menu; Dock and players 2 to 4 not verified. V'Ball starts with its factory setting of 4 players. See the [verification notes](verification/README.md).

<a name="arcade-board"></a>

## Supported games and ROMs

Split sets also need their parent archive.

| Game | MAME archives | Pocket output |
|---|---|---|
| Renegade | renegade.zip | renegade.rom |
| Acrobatic Dog-Fight | dogfgt.zip | dogfgt.rom |
| Acrobatic Dog-Fight (USA) | dogfgtu.zip, dogfgt.zip | dogfgtu.rom |
| Bogey Manor | bogeyman.zip | bogeyman.rom |
| But-Ten Ohara's Suit-Cha Luck-A Dog-Fight (Japan) | dogfgtj.zip, dogfgt.zip | dogfgtj.rom |
| Exciting Hour | excthour.zip, matmania.zip | excthour.rom |
| Mania Challenge | maniach.zip | maniach.rom |
| Mania Challenge (Set 2) | maniach2.zip, maniach.zip | maniach2.rom |
| Mat Mania | matmania.zip | matmania.rom |
| Mysterious Stones- Dr. John's Adventure | mystston.zip | mystston.rom |
| Mysterious Stones- Dr. Kick In Adventure | myststono.zip, mystston.zip | myststono.rom |
| Mysterious Stones- Dr. Kick In Adventure (Itisa PCB) | myststonoi.zip, mystston.zip | myststonoi.rom |
| Nekketsu Kouha Kunio-Kun (Japan Bootleg) | kuniokunb.zip, renegade.zip | kuniokunb.rom |
| Nekketsu Kouha Kunio-Kun (Japan) | kuniokun.zip, renegade.zip | kuniokun.rom |
| Nekketsu Koukou Dodgeball Bu (Japan) | nkdodge.zip, spdodgeb.zip | nkdodge.rom |
| Nekketsu Koukou Dodgeball Bu (Japan, Bootleg) | nkdodgeb.zip, spdodgeb.zip | nkdodgeb.rom |
| Renegade (US Bootleg) | renegadeb.zip, renegade.zip | renegadeb.rom |
| Super Dodge Ball | spdodgeb.zip | spdodgeb.rom |
| Syusse Oozumou | ssozumo.zip | ssozumo.rom |
| Tag Team Wrestling | tagteam.zip, bigprowr.zip | tagteam.rom |
| The Big Pro Wrestling! | bigprowr.zip | bigprowr.rom |
| The Big Pro Wrestling! (Set 2) | bigprowra.zip, bigprowr.zip | bigprowra.rom |
| U.S. Championship V'ball | vball.zip | vball.rom |
| U.S. Championship V'ball (Bootleg Of Japan Set) | vball2pjb.zip, vball.zip | vball2pjb.rom |
| U.S. Championship V'ball (Bootleg Of US Set) | vballb.zip, vball.zip | vballb.rom |
| U.S. Championship V'ball (Japan) | vball2pj.zip, vball.zip | vball2pj.rom |

## Credits

- Technos 6502 arcade core and chip cores: **RodimusFVC** ([Arcade-Technos6502_MiSTer](https://github.com/RodimusFVC/Arcade-Technos6502_MiSTer)). Released on Pocket with permission.
- Analogue Pocket port and Windows ROM Builder: BAZSET.
- Upstream component authors are listed in [NOTICE](NOTICE.txt).

The games and their artwork belong to their respective owners. This project is not affiliated with or endorsed by them.

[Build instructions](BUILD.md) - [Release receipt](RELEASE_RECEIPT.json) - [Compatibility](../docs/COMPATIBILITY.md)

**Support RodimusFVC:** this core uses his work. If you enjoy it, you can [tip him on Ko-fi](https://ko-fi.com/rodimusfvc).

<div align="center">

## Follow BAZSET

Follow my arcade builds on [Patreon](https://www.patreon.com/c/bazset), catch new releases on [X](https://x.com/bazset_), or join me in [Slop Goblins](https://discord.gg/epjZXhukK).

**Happy Gaming!**

</div>
