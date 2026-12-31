# Verification

- Owner tested the T05 build on Analogue Pocket (2026-12-30): all four games work. The released bitstream is byte-identical to that test pack.
- Verilator: boot screens reached for all four games; gameplay was not simulated.
- DIP power-up values come from the upstream MRA defaults.
- ROM Builder: 4 of 4 outputs match the ROMs in the tested pack.
- Pocket MRAs: 4 of 4 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
