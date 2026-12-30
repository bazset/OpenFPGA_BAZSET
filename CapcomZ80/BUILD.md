# Build

Quartus Prime 17.0. There are three bitstreams: `source/pocket/fpga_cz1`, `fpga_cz2` (seed 3) and `fpga_cz3`. Open `ap_core.qpf` in each and compile.
Reverse the bit order of each byte of `ap_core.rbf` to make `cz1.rbf_r`, `cz2.rbf_r` and `cz3.rbf_r`. Pocket limits bitstream filenames to 15 characters.
`source/pocket/setup.py` records how the project was generated; the APF framework it used is already in `fpga_all`.

The MiSTer pause, high-score and artwork modules are not part of this build.
