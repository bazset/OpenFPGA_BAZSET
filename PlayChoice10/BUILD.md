# Build

Quartus Prime 17.0. Open `source/pocket/fpga_pc10/ap_core.qpf` and compile (seed 1).
Reverse the bit order of each byte of `ap_core.rbf` to make `pc10.rbf_r`.
`source/pocket/gen.py` and `setup.py` record how the project was generated from the upstream sources.

The MiSTer pause, high-score and NVRAM modules are not part of this build.
