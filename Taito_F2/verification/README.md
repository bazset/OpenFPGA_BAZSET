# P106 verification (1.0.2)

- **Build:** Quartus 17.0.2 Lite, 5CEBA4F23C8, fitter seed 2. 14,676 of 18,480 (79%) ALMs, 291 of 308 M10K. All corners pass: worst setup +0.104 ns over 100 checks. See [timing_summary.txt](timing_summary.txt). The post-fit I/O register and fitted sprite audits used for P101 were not repeated for P106; the sprite path is untouched except the out-of-window read fix below.
- **Hardware:** the owner confirmed this exact bitstream on Analogue Pocket on 2026-12-29 ("working perfect"). The 1.0.2 ZIP holds the tested bitstream byte for byte (bit-reversed `bitstream.rbf_r`, sha256 in [RELEASE_RECEIPT.json](../RELEASE_RECEIPT.json)).
- **Package checks:** `openfpga-validator` 0.7.0 exit 0; clean-ZIP check; `pocket_release_check` pass for 42 games; all 42 ROM sets assemble from the MRAs and match the instance JSON MD5.
- **What changed (source/, 8 files):**
  - `f2_expected_crc.vh`, `f2_profiles.vh`: the stream check now accepts all 42 sets (the 1.0.1 core refused 16: the Japan sets, Majestic Twelve and Hat Trick Hero USA).
  - `f2_ddr64_adapter_P018_burst.sv`: a sprite read outside the ROM window now returns blank data. Before, it was never answered and the game stopped. Bad writes are dropped.
  - `f2_host_game.sv`: a memory fault no longer resets the game.
  - `f2_workram_bridge_P021_cache.sv`: a TAS write to work RAM could be lost; fixed.
  - `f2_apf_word_cdc.sv`, `core_bridge_cmd.v`, `core_top_P016_rotation.v`: host commands that arrive after a load or another slot request are harmless, and setup is only reported done without an error. Fixes the black screen on starting again after Quit Core.
- **Bench:** [tb_unit_P106.sv](tb_unit_P106.sv). Old code: an out-of-range sprite read returned 0 of 32 beats (hang) and a TAS write was lost; new code returns 32 of 32 blank beats and stores the write. Host scenarios S0 to S4: old code ran only S0 fully; new code runs all five and sends Ready to Run.
- **Not proven:** the exact cause of the Thunder Fox freeze. The sprite hang needs a 6bpp tile with a high bank, which Thunder Fox cannot reach in simulation. The owner reports it no longer freezes. Pause is on the R trigger and can look like a freeze.
- **Not tested:** Dock (enabled in core.json, untested), multiplayer, every one of the 42 sets on hardware.
