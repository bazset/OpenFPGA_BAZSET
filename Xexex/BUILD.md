# Building Xexex for Analogue Pocket

Intel Quartus Prime Lite 17.0.2, Cyclone V 5CEBA4F23C8.

Open `source/pocket/fpga/ap_core.qpf`, or run `quartus_sh --flow compile ap_core` in that folder. Bit-reverse each byte of `output_files/ap_core.rbf` to make `xexex.rbf_r`.

No game ROMs are needed to build. A new build is not a hardware-tested release.
