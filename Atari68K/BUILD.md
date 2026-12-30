# Build

Quartus Prime 17.0.2. Open `source/pocket/fpga_<name>/ap_core.qpf` and compile, or run `source/pocket/build.ps1 <name>`.

| Project | Games |
|---|---|
| foodf | Food Fight |
| main | Gauntlet, Gauntlet II, Vindicators, Escape, Guts n' Glory, Klax prototypes |
| main2 | Klax, Atari System 1 games, Xybots, Bad Lands |
| wide | Blasteroids, Skull & Crossbones |

Reverse the bit order of each byte of `ap_core.rbf` (`bitreverse.py`) to make the `.rbf_r`. `setup.py` records how the projects were generated.

The released `foodf.rbf_r` was built from an earlier revision of the Pocket adapter (SDRAM refresh count 370, now 280), so a fresh build of it will not be byte-identical.

The MiSTer pause, NVRAM and high-score modules and the MiSTer artwork loader are not part of this build.
