# Verification

- Owner tested the T02 build on Analogue Pocket (2026-12-30): all games work. The released bitstream is byte-identical to it.
- SDRAM controller in simulation: 2,500 reads, 0 wrong. Loader in simulation: 65,536 bytes, 0 wrong.
- ROM Builder: 15 of 15 outputs match the ROMs in the tested pack.
- Pocket MRAs: 15 of 15 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: a full-core simulation and the formal Golden Rule 63 boot-regression evidence gate.
