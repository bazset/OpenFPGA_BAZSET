# Build

Quartus Prime 17.0 or later. Open `source/pocket/fpga_tk` or `fpga_wwf` (`ap_core.qpf`) and compile.
`fpga_tk` gives `tk` (Double Dragon 3, The Combatribes, WrestleFest, Block Out, Agress, Shadow Force). `fpga_wwf` gives `wwf` (WWF Superstars).
Reverse the bit order of each byte of `ap_core.rbf` to make the `.rbf_r`.
`source/pocket/setup.py` records how the projects were generated; the APF framework it copies is already in each `fpga_*` folder.
