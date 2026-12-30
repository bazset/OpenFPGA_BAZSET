# Verification

- Owner tested the T04 build on Analogue Pocket (2026-12-30): works. The released bitstream is byte-identical to it.
- Simulated with real ROMs before the hardware test.
- ROM Builder: 12 of 12 outputs match the ROMs in the tested pack.
- Pocket MRAs: 12 of 12 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
