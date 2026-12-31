# Verification

- Owner tested the T02 pack on Analogue Pocket (2026-12-30). The released bitstreams are byte-identical to it.
- ROM Builder: 8 of 8 outputs match the ROMs in the tested pack.
- Pocket MRAs: 8 of 8 byte-identical with mra-tools-c.
- openfpga-validator 0.7.0: exit 0.
- [Timing](timing_summary.txt): not met. This is a known limitation.
