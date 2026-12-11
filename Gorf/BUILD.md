# Build from source

The corresponding hardware-tested FPGA source is in [source/P014_IRQ_AND_CDC](source/P014_IRQ_AND_CDC/), with SHA-256 lock for every input. The release uses the exact P014a tested bitstream. No speech RTL or proprietary game data is included.

From that directory, use Quartus Prime Lite 17.0 (Cyclone V 5CEBA4F23C8), running:

    quartus_map ap_core -c ap_core
    quartus_fit ap_core -c ap_core
    quartus_sta ap_core -c ap_core
    quartus_asm ap_core -c ap_core
    quartus_cpf -c -o bitstream_compression=on output_files/ap_core.sof output_files/ap_core_compressed.rbf

Reverse bits in each byte of the compressed RBF for Pocket bit order, then place it at Cores/bazset.Gorf/bitstream.rbf_r using the metadata tree. Use the included ROM builder separately with user-supplied ROMs. Do not publish ROMs.

P014 fit: 2,658/18,480 ALMs (14%), 2,259 registers, 69/308 RAM blocks; reported STA checks nonnegative (minimum slack 0.139 ns). P014a corrected missing interact.json and shortened slot name; owner confirmed the corrected package worked on hardware. Public release changes metadata only. Speech is disabled pending [approval](https://github.com/shufps/votrax-sc01a-vhdl/issues/4). No claim of exhaustive multiplayer, Dock or audio qualification.

See NOTICE.txt and COPYING for upstream licensing.
