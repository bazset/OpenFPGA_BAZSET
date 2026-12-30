# Build

Quartus Prime 17.0. Open `source/pocket/fpga/ap_core.qpf` and compile (seed 1).

Reverse the bit order of each byte of `output_files/ap_core.rbf` to make `mcr.rbf_r`.
`source/pocket/setup.py` records how the project was generated.

The MiSTer pause, NVRAM, tape audio and artwork modules are not part of this build.
