# Build

Quartus Prime 17.0. Open `source/pocket/fpga/ap_core.qpf` and compile.

Reverse the bit order of each byte of `output_files/ap_core.rbf` to make `williams.rbf_r`.
`source/pocket/setup.py` (with `fix.py`) records how the project was generated.

The MiSTer pause, high-score save and artwork modules are not part of this build.
