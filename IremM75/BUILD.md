# Build

Quartus Prime 17.0 or later. Open `source/pocket/fpga_m75`, `fpga_bowmen`, `fpga_m77` or `fpga_m80` (`ap_core.qpf`) and compile.
Each gives the bitstream of the same name. Reverse the bit order of each byte of `ap_core.rbf` to make the `.rbf_r`.
`source/pocket/setup.py` records how the projects were generated.

The MiSTer pause and high-score modules (GPL-3.0) and the MiSTer artwork loader are not part of this build.
