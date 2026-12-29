# Verification

- Owner tested the T01 build on Analogue Pocket (2026-12-29). All three released bitstreams are byte-identical to it.
- Simulation with real ROMs ran 29 main games; video size and SDRAM reads checked. The Yie Ar board was checked to its title screen only.
- ROM Builder: 86 of 86 outputs match the ROMs in the tested pack.
- Pocket MRAs: 86 of 86 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
