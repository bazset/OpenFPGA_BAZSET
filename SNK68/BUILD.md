# Build

Quartus Prime 17.0. Open `source/pocket/fpga/ap_core.qpf` and compile (seed 3 is set in the project).
Reverse the bit order of each byte of `ap_core.rbf` to make `snk68.rbf_r`.
`source/pocket/setup.py` records how the project was generated from `source/upstream`.
