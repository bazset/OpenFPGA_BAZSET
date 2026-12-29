# Build

Quartus Prime 17.0. The core is three bitstreams; open `ap_core.qpf` in each folder under `source/pocket/` and compile:

| Folder | Output | Seed |
|---|---|---:|
| fpga_z80_s2 | k82z80.rbf_r | 2 |
| fpga_mc1 | k82mc1.rbf_r | 1 |
| fpga_mc2 | k82mc2.rbf_r | 1 |

Reverse the bit order of each byte of `ap_core.rbf` to make the `.rbf_r`.
`source/pocket/setup.py` records how the projects were generated.

The MiSTer pause, high-score, NVRAM and artwork modules are not part of this build.
