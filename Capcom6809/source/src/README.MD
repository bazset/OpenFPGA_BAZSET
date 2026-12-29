<p align="center">
  <img src="Useful Information/GhostsNGoblins.png" width="260">
  <img src="Useful Information/DiamondRun.png" width="260">
  <img src="Useful Information/TheSpeedRumbler.png" width="260">
  <img src="Useful Information/SonSon.png" width="260">
</p>

<h1 align="center">Capcom6809 FPGA Core</h1>

<p align="center">
  Arcade hardware implementation for MiSTer FPGA
</p>

---

## Overview

FPGA implementation of **Ghosts'n Goblins (1985)** and the other Capcom 6809 games of 1984-1989, on three arcade
boards: Ghosts'n Goblins (also KH Video's Diamond Run), The Speed Rumbler and Son Son. One core runs them all; the
`.mra` you launch selects the game and its board.

This core targets MiSTer FPGA and aims for accurate gameplay behavior, video timing, and sound reproduction.

---

## Core Information

| Field        | Value |
|--------------|--------|
| Core Name    | Capcom6809 |
| Developer    | Capcom (KH Video) |
| Players      | 1–2 alternating |

## Games

4 games, plus 17 other versions in `_alternatives`:

| Game | Year | Genre | MAME set | Other versions (`_alternatives`) |
|------|------|-------|----------|----------------------------------|
| Ghosts'n Goblins | 1985 | Platform | `gng` | Ghosts'n Goblins (Bootleg), Ghosts'n Goblins (Bootleg With Cross), Ghosts'n Goblins (Italian Bootleg, Harder), Ghosts'n Goblins (Prototype), Ghosts'n Goblins (US), Ghosts'n Goblins (World? Set 2), Ghosts'n Goblins (World? Set 3), Ghosts'n Goblins (World? Set 4), Makaimura (Japan Revision A?), Makaimura (Japan Revision B), Makaimura (Japan Revision B Bootleg), Makaimura (Japan Revision C), Makaimura (Japan Revision G) |
| Diamond Run | 1989 | Maze | `diamrun` | – |
| The Speed Rumbler | 1986 | Driving | `srumbler` | Rush & Crash (Japan), The Speed Rumbler (Set 2), The Speed Rumbler (Set 3) |
| Son Son | 1984 | Platform | `sonson` | Son Son (Japan) |

---

## Controls

Default MiSTer gamepad mapping:

| Games | D-Pad / Joystick | A | B | Select | Start | Right Shoulder | Left Shoulder |
|-------|------------------|---|---|--------|-------|----------------|---------------|
| Ghosts'n Goblins | Move (4-way) | Fire | Button 2 | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| Diamond Run, Son Son | Move (4-way) | Fire | – | Insert Coin | 1 Player Start | 2 Player Start | Pause |
| The Speed Rumbler | Move (8-way) | Fire | Button 2 | Insert Coin | 1 Player Start | 2 Player Start | Pause |

---

## Features

- Arcade-accurate CPU timing
- High score saving support
- Flip Screen option: the whole picture turned 180° in the core (HDMI and analog)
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
Original arcade games © Capcom, KH Video
