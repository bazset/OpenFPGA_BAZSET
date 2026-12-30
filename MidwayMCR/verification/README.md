# Verification

- Owner tested the T03 build on Analogue Pocket (2026-12-29). The released bitstream is byte-identical to it.
- Simulation with real ROMs: 8 games reached their attract screens; coin and start were not reached in simulation.
- ROM Builder: 33 of 33 outputs match the ROMs in the tested pack.
- Pocket MRAs: 33 of 33 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
