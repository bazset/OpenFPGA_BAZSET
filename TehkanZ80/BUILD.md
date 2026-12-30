# Build

Quartus Prime 17.0 with Cyclone V support. Open `source/pocket/fpga_tzN/ap_core.qpf` (N = 1 to 5) and compile.
Reverse the bit order of each byte of `ap_core.rbf` to make `tzN.rbf_r`.
`source/pocket/setup.py` records how the projects were generated; `groups.py` lists the boards in each bitstream.
