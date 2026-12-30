# Verification

- Owner tested the T01 build on Analogue Pocket (2026-12-29). The released bitstream is byte-identical to it.
- ROM loading in simulation at full bridge speed: all 85 sets read back with 0 wrong bytes.
- Simulation with real ROMs drew all ten board types and took coin and start.
- ROM Builder: 85 of 85 outputs match the ROMs in the tested pack.
- Pocket MRAs: 85 of 85 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
