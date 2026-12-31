# Taito Z System MiSTer Core

An FPGA implementation of the Taito Z arcade system for the [MiSTer](https://github.com/MiSTer-devel) platform. Taito used this hardware from 1987 to 1991, mostly for driving games. It has two 68000 CPUs, large zoomed sprites, a road layer and scrolling tilemaps.

The core is work in progress. Four of the ten games are supported.

## Games

### Supported

| Game | Year | Versions |
|------|------|----------|
| **Special Criminal Investigation** | 1989 | World (set 1 and 2), US, Japan, Negro Torino hack |
| **Battle Shark** | 1989 | World, US, Japan, Japan (Joystick) |
| **Double Axle** / **Power Wheels** | 1991 | US, US Rev 1, US Rev 1 (Linkable), Japan Rev 2 (Linkable) |
| **Racing Beat** | 1991 | World, Japan |

Linked play between cabinets (Double Axle, Power Wheels and Racing Beat) and the motors of the moving cabinets are not implemented.

### Unsupported

These games have no MRA. Their boards use different sprite chips that are not implemented yet, so they have no sprites, and their controls are not finished.

| Game | Year | State |
|------|------|-------|
| **Continental Circus** | 1987 | Boots |
| **Chase H.Q.** | 1988 | Boots |
| **Enforce** | 1988 | Boots |
| **Night Striker** | 1989 | Boots. Also needs its analog controls |
| **Aqua Jack** | 1990 | Boots |
| **Space Gun** | 1990 | Stops at its EEPROM check. Also needs its analog controls |

## Installation

1. Copy the MRA files from `releases` to `_Arcade` on the SD card, and the `_alternatives` folder too if you want the other versions.
2. Copy the core to `_Arcade/cores` as `TaitoZ.rbf`.
3. Copy the ROM zip files to `games/mame`. The MRAs are made for the ROM sets of MAME 0.277. With split sets, the other versions of a game also need the zip of the main version.

No ROMs are included.

## Controls

The default buttons are named after the positions on a SNES controller. They can be changed with "Define TaitoZ buttons" in the OSD.

| Default | S.C.I. | Double Axle | Racing Beat | Battle Shark |
|---------|--------|-------------|-------------|--------------|
| B | Accelerator | Accelerator | Accelerator | Fire |
| A | Brake | Brake | Brake | Warp |
| X | Nitro | Nitro | Pit In | |
| Y | Gear | Gear | Gear | |
| R | Gun | Reverse | | |
| Start | Start | Start | Start | Start |
| Select | Coin | Coin | Coin | Coin |
| Left stick | Steering | Steering | Steering | Aim |
| D-pad | Steering, if selected | Steering, if selected | Steering, if selected | Aim |
| *Not assigned* | Pause, SS | Pause, SS | Pause, SS | Pause, SS |

Pause and SS (save states) have no default because some games need all the buttons. Assign them the same way.

### Keyboard

The keyboard has the usual MAME keys for player 1:

| Key | Driving games | Battle Shark |
|-----|---------------|--------------|
| Left Ctrl | Accelerator | Fire |
| Left Alt | Brake | Warp |
| Space | Nitro / Pit In | |
| Left Shift | Gear | |
| Left / Right | Steering, if D-Pad is selected | Aim |
| Up / Down | | Aim |
| 1 | Start | Start |
| 5 | Coin | Coin |
| P | Pause | Pause |

There is no key for the gun of S.C.I. or the reverse gear of Double Axle.

### Steering

These options are in the OSD:

- **Steering Input** selects a joystick (analog stick), paddle, spinner or D-pad. The default is the joystick.
- **Steering Sensitivity** scales the movement of the joystick, paddle and spinner. For the D-pad it is the speed the wheel turns at: 8 frames from the center to a full turn at 100%, and at once at 200%. The wheel returns to the center at the same speed when the D-pad is released.
- **Steering Invert** swaps left and right.

They do not change the aim in Battle Shark.

### Gear shift

**Gear Shift** in the OSD has two settings. With **Toggle**, the default, every press changes between low and high gear, and the game starts in low. With **Hold**, it is in high gear while the button is held. The driving games show the gear in the lower right of the screen.

## Save states

There are four slots. Save states can be used from the OSD, a controller or the keyboard:

| | Controller | Keyboard |
|---|------------|----------|
| Save | Hold SS, press Down | Alt + F1 to F4 |
| Load | Hold SS, press Up | F1 to F4 |
| Change slot | Hold SS, press Left or Right | The key selects the slot |

## Video

If a CRT stays blank or does not sync, check that **Consumer CRT Sync** in the video settings is on, which is the default. Off is the shorter sync of the arcade board, which not all displays accept. **Analog Video H-Pos** and **V-Pos** move the picture.

## Hardware

| Chip | Function |
|------|----------|
| 2x 68000 | Main and sub CPU, at 12 MHz. 16 MHz on Double Axle and Racing Beat |
| Z80 | Sound CPU. Battle Shark does not have one |
| YM2610 | FM synthesis and ADPCM samples |
| TC0100SCN / TC0480SCP | Tilemaps. The TC0480SCP is on Double Axle and Racing Beat |
| TC0150ROD | Road |
| TC0370MSO, TC0300FLA, TC0270MOD, TC0380BSH | Sprites |
| TC0260DAR | Palette |
| TC0170ABT | Shares RAM between the two 68000s |
| TC0140SYT | Communication with the sound CPU |
| TC0220IOC / TC0510NIO | Inputs. The TC0510NIO is on Double Axle and Racing Beat |

S.C.I. and Double Axle were compared with real boards. What was measured is in [docs/discoveries.md](docs/discoveries.md).

## Development

- `make releases` writes the MRAs, from the settings in `util/mame2mra.toml`.
- `testroms` has test programs for S.C.I. and Double Axle that also run on the real boards.
- `sim` has a simulator that uses Verilator. To build it and run a game, with the ROM zips in `roms`:

      cd sim && make sim && ./sim "../releases/Special Criminal Investigation (World set 1).mra"

The first byte of the MRA selects the hardware of the game, see `rtl/game_board_config.sv`.

## Credits

Many people, knowingly or not, contributed to this work.

- MAME project and all those who contributed to the Taito Z and F2 drivers: David Graves, Bryan McPhail, Brad Oliver, Andrew Prime, Brian Troha, Nicola Salmoria
- @sorgelig, for developing and maintaining MiSTer.
- @jotego, for the YM2610 implementation, various utility modules and lots of examples of 68000 usage.
- @ArtemioUrbina, for their support building MDfourier tests.
- The MiSTer FPGA discord server for support, advice and testing.

## License

GNU General Public License, version 2. See [LICENSE](LICENSE).
