# Verification

- Owner tested the T02 build on Analogue Pocket (2026-12-30). Both released bitstreams are byte-identical to the build outputs it was packaged from.
- Verilator: ten games booted to their start-up screens; Shrike Avenger did not boot in simulation. Chicken Shift sound was compared with MAME.
- DIP power-up values checked for all 40 sets: factory defaults from the upstream MRAs.
- ROM Builder: 40 of 40 outputs match the ROMs in the tested pack.
- Pocket MRAs: 40 of 40 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
