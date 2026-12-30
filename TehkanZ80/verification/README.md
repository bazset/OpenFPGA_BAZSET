# Verification

- Owner tested the T01 build on Analogue Pocket (2026-12-30). All five released bitstreams are byte-identical to it.
- Verilator, 600 frames without coin or start, 17 main sets: ROM load check clean and no SDRAM errors. The World Cup bootleg bitstream was not simulated.
- ROM Builder: 61 of 61 outputs match the ROMs in the tested pack.
- Pocket MRAs: 61 of 61 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
