# MRA compatibility

> [!IMPORTANT]
> **REQUIRES A MAME 0.290 OR NEWER DRAGON GUN ROM SET.**
> Your `dragngun.zip` must contain `dvi_decrypt.bin` (1,024 bytes, CRC32 `2d049a30`). Sets from MAME 0.289 or older do not have it, and the ROM Builder will stop with a "Missing authenticated dvi_decrypt.bin" error. MAME 0.290 is not officially released yet (as of December 29, 2026). No ROMs are included.


The included builder-input MRA describes the raw archive interleave. A generic MRA loader cannot generate the DGR2 sprite-cache permutation and DVI reconstruction. Do not directly launch it. The builder performs and verifies those transforms.
No game ROMs are shipped.
