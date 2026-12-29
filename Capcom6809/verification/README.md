# Verification

- Owner tested the T02 build on Analogue Pocket (2026-12-29). The released bitstreams are byte-identical to it.
- Simulation: one parent set of each of the four games reaches a game picture with sound, coin and start.
- ROM Builder: 21 of 21 outputs match the ROMs in the tested pack.
- Pocket MRAs: 21 of 21 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not passed: the formal Golden Rule 63 boot-regression evidence gate (it rejects the `core_select` object form used by the game files).
