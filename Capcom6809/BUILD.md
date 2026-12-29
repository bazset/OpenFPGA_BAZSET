# Build

Quartus Prime 17.0 or later. Open `source/pocket/fpga_a` or `fpga_b` (`ap_core.qpf`) and compile.
`fpga_a` gives `gng` (Ghosts'n Goblins, Diamond Run, Son Son); `fpga_b` gives `srumbler`. Reverse the bit order of each byte of `ap_core.rbf` to make the `.rbf_r`.
`source/pocket/setup.py` records how the projects were generated.

The MiSTer pause and high-score modules (GPL-3.0) and the MiSTer artwork loader are not part of this build.
