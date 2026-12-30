<p align="center">
  <img src="Useful Information/Senjyo.png" width="260">
  <img src="Useful Information/StarForce.png" width="260">
  <img src="Useful Information/BombJack.png" width="260">
  <img src="Useful Information/PinballAction.png" width="260">
  <img src="Useful Information/TehkanWorldCup.png" width="260">
  <img src="Useful Information/GridironFight.png" width="260">
  <img src="Useful Information/LovelyCards.png" width="260">
  <img src="Useful Information/Pontoon.png" width="260">
  <img src="Useful Information/Baluba.png" width="260">
  <img src="Useful Information/CalorieKun.png" width="260">
  <img src="Useful Information/SolomonsKey.png" width="260">
  <img src="Useful Information/Rygar.png" width="260">
  <img src="Useful Information/GeminiWing.png" width="260">
  <img src="Useful Information/TeedOff.png" width="260">
  <img src="Useful Information/SilkWorm.png" width="260">
  <img src="Useful Information/BackFire.png" width="260">
  <img src="Useful Information/TehkanWorldCup90.png" width="260">
</p>

<h1 align="center">TehkanZ80 FPGA Core</h1>

<p align="center">
  Arcade hardware implementation for MiSTer FPGA
</p>

---

## Overview

FPGA implementation of the **Tehkan / Tecmo Z80 arcade boards (1983–1989)**: **Senjyo** and **Star Force**,
**Bomb Jack**, **Pinball Action**, **Tehkan World Cup**, **Gridiron Fight**, **Tee'd Off**, **Lovely Cards** and **Pontoon**,
**Calorie Kun vs Moguranian**, **Solomon's Key**, the Tecmo board behind **Rygar**, **Gemini Wing**, **Silk Worm** and
**Back Fire**, and **Tecmo World Cup '90** with its bootlegs. One core runs them all; the .mra you launch selects the game and its board.

This core targets MiSTer FPGA and aims for accurate gameplay behavior, video timing, and sound reproduction.

---

## Core Information

| Field        | Value |
|--------------|--------|
| Core Name    | TehkanZ80 |
| Developer    | Tehkan / Tecmo |
| Players      | 1–2 |

## Games

17 games, plus 45 other versions in `_alternatives`:

| Game | Year | Genre | MAME set | Other versions (`_alternatives`) |
|------|------|-------|----------|----------------------------------|
| Senjyo | 1983 | Shooter | `senjyo` | – |
| Star Force | 1984 | Shooter | `starforc` | Star Force (Encrypted, Set 1), Star Force (Encrypted, Set 2), Star Force (Encrypted, Bootleg), Mega Force (World), Mega Force (US) |
| Bomb Jack | 1984 | Platform | `bombjack` | Bomb Jack (Earlier), Bomb Jack (Tecfri, Spain), Bomb Jack (Bootleg) |
| Pinball Action | 1985 | Pinball | `pbaction` | Pinball Action (Set 2, Encrypted), Pinball Action (Set 3, Encrypted), Pinball Action (Set 4, Encrypted), Pinball Action (Tecfri, With External Display), Pinball Action (Tecfri, Without External Display) |
| Tehkan World Cup | 1985 | Sports | `tehkanwc` | Tehkan World Cup (1986 Year Hack), Tehkan World Cup (Set 2, Bootleg), Tehkan World Cup (Set 4, Earlier) |
| Gridiron Fight | 1985 | Sports | `gridiron` | All American Football (Tecmo, Japan) |
| Lovely Cards | 1985 | Casino | `lvcards` | Lovely Cards (Encrypted), Lovely Poker |
| Pontoon | 1985 | Casino | `ponttehk` | – |
| Baluba-Louk No Densetsu | 1986 | Platform | `baluba` | – |
| Calorie Kun Vs Moguranian | 1986 | Platform | `calorie` | Calorie Kun Vs Moguranian (Bootleg) |
| Solomon's Key | 1986 | Puzzle | `solomon` | Solomon No Kagi (Japan) |
| Rygar | 1986 | Platform | `rygar` | Rygar (US Set 2), Rygar (US Set 3 Old Version), Argus No Senshi (Japan Set 1), Argus No Senshi (Japan Set 2) |
| Gemini Wing | 1987 | Shooter | `gemini` | Gemini Wing (Japan), Gemini Wing (Bootleg) |
| Tee'd Off | 1987 | Sports | `teedoff` | Tee'd Off (Japan) |
| Silk Worm | 1988 | Shooter | `silkworm` | Silk Worm (Japan), Silk Worm (World, Conversion), Silk Worm (Prototype), Silk Worm (Bootleg, Set 1), Silk Worm (Bootleg, Set 2) |
| Back Fire | 1988 | Shooter | `backfirt` | Back Fire (Tecmo, Bootleg) |
| Tecmo World Cup '90 | 1989 | Sports | `twcup90` | Tecmo World Cup '90 (Europe Set 1), Tecmo World Cup '90 (Europe Set 2), Tecmo World Cup '90 (Europe Set 3), Tecmo World Cup '90 (Trackball Set 1), World Cup '90 (European Hack, Different Title), Worldcup '90 (Hack), Euro League (Italian Hack Of Tecmo World Cup '90, Set 1), Euro League (Italian Hack Of Tecmo World Cup '90, Set 2), Euro League (Italian Hack Of Tecmo World Cup '90, Set 3), Euro League (Gaelco Bootleg, Modular System) |

`_alternatives/_Puck Man` also holds Pac-Man (Bootleg On World Cup '90 Hardware), which runs on the World Cup '90 board.

---

## Controls

Default MiSTer gamepad mapping:

| Games | D-Pad / Joystick | A | B | X | Y | Select | Start | Right Shoulder | Left Shoulder |
|-------|------------------|---|---|---|---|--------|-------|----------------|---------------|
| Senjyo, Star Force, Bomb Jack, Baluba-Louk No Densetsu | Move (8-way) | Fire | – | – | – | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| Calorie Kun Vs Moguranian | Move (4-way) | Fire | Button 2 | – | – | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| Solomon's Key, Rygar, Gemini Wing, Back Fire | Move (8-way) | Fire | Button 2 | – | – | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| Silk Worm | Move (8-way) | Fire | Button 2 | Button 3 | – | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| Tehkan World Cup, Gridiron Fight, Tee'd Off | Trackball (left stick, D-pad, mouse or SNAC trackball) | Button | – | – | – | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| Pinball Action | – | Right Flipper | Left Flipper | Ball Start | Shake | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| Tecmo World Cup '90 | Move (8-way) | Fire | Button 2 | – | – | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| Lovely Cards, Lovely Poker | Left / Up / Right = Hold 2 / 3 / 4, Down = Cancel / Take Score | Deal / Double | Bet | Black | Red | Insert Coin | Deal | Hold 5 | Hold 1 |
| Pontoon | – | Hit | Stand | Bonus Game | Use Credit | Insert Coin | Hit | Remove Credit | Pause |

Operator switches (Service Mode / Analyzer, Service, Reset All / Memory Reset, Clear Stats, Call Attendant, Hopper
Reset, Lovely Poker's Remove Credit) are listed as unmapped buttons: map them in the core's OSD to use them. The
keyboard service key still works.
Pontoon on first boot asks for "clear sw or all reset sw": map Clear Stats or Reset All and press it.

---

## Features

- Arcade-accurate CPU timing, with the board clocks taken from the schematics where available (Bomb Jack: 12.096 MHz)
- High score saving support
- Trackball games: left stick / D-pad per player, USB mouse and SNAC trackball for player 1, 16-step Trackball Speed
- Flip Screen option: the whole picture turned 180° in the core (HDMI and analog)
- Encrypted sets supported (Sega 315-5015 / 315-5018 / 315-5128 / 317-0004 decryption)
- MiSTer-compatible .mra provided
- Verified ROM definitions with checksums

---

## ROM Requirements

ROM files are **not included**.

To use this arcade core, you must provide legally obtained ROM files.

To simplify setup:

- `.mra` files are provided in the **Releases** section.
- The `.mra` specifies all required ROM files along with checksums.
- The ROM `.zip` filename corresponds to the naming convention used by the MAME project.

For setup instructions and environment configuration, refer to:

MiSTer Arcade ROM guide:  
https://github.com/MiSTer-devel/Main_MiSTer/wiki/Arcade-Roms

---

## Installation

1. Copy the core `.rbf` file to your MiSTer `/_Arcade/cores` folder.
2. Copy the `.mra` files to your MiSTer `/_Arcade` folder, including the `_alternatives` folder (other versions of
   the games).
3. Place the appropriate ROM `.zip` files in your `/games/mame` directory.
4. Launch the core from the MiSTer Arcade menu.

---

## Legal Notice

This project contains **no copyrighted game data**.

Users are responsible for obtaining and using ROM files in accordance with applicable laws.

Do not request ROM files in issues or discussions.

---

## Credits

FPGA core development: RodimusFVC  
Original arcade games © Tehkan / Tecmo; Calorie Kun vs Moguranian © Sega; Baluba-Louk No Densetsu © Able Corp.
