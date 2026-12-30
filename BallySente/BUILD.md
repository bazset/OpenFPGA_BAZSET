# Build

Quartus Prime 17.0 with Cyclone V support. Open `source/pocket/fpga_sa/ap_core.qpf` and `fpga_sh/ap_core.qpf` and compile.
Reverse the bit order of each byte of `ap_core.rbf` to make `sa.rbf_r` and `sh.rbf_r`.
`source/pocket/setup.py` records how the projects were generated; `groups.py` lists the boards in each bitstream.
