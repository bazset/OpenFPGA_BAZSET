# Verification

- The owner tested the T01 build on Analogue Pocket (2026-12-29). The released bitstreams are byte-identical to it.
- ROM Builder: 33 of 33 outputs match the ROMs in the tested pack.
- Pocket MRAs: 33 of 33 match with mra-tools-c.
- openFPGA validator 0.7.0: exit code 0.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
