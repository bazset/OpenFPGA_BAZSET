# Build

Quartus Prime 17.0. Open `source/pocket/fpga_all/ap_core.qpf` and compile (seed 4).
Reverse the bit order of each byte of `ap_core.rbf` to make `t6502.rbf_r`. Pocket limits bitstream filenames to 15 characters.
`source/pocket/setup.py` records how the project was generated; the APF framework it used is already in `fpga_all`.

The MiSTer pause, high-score and artwork modules are not part of this build.
