# Build

Quartus Prime 17.0 Lite.

- `source/pocket_c/fpga` (`ap_core.qpf`) gives `raiden`.
- `source/r2_pocket/fpga3` (`ap_core.qpf`) gives `raiden2`.

Reverse the bit order of each byte of `ap_core.rbf` to make the `.rbf_r`. The `setup.py` files record how the projects were generated.
