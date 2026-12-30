# Build

Quartus Prime 17.0 or later. Open `source/pocket/fpga/ap_core.qpf` and compile (seed 2). Reverse the bit order of each byte of `ap_core.rbf` to make `seibuspi.rbf_r`.

The ROM Builder converter is built from `source/converter`: verilate `rom_loader.sv` and `spi_flash_derive.sv` with Verilator 5 and compile them with `tb.cpp`. `tools/build.ps1` builds the GUI.
