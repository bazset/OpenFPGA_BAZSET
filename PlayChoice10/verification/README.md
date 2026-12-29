# Verification

- Owner tested the T01 build on Analogue Pocket (2026-12-29). The released bitstream is byte-identical to it.
- After that test, the ROM files for Gradius (Older) and Virus were found to lack the system BIOS chip and were rebuilt. Both reach the PlayChoice screen in simulation; they have not been run on hardware.
- Simulation with real ROMs: Super Mario Bros. to World 1-1 with sound; Duck Hunt to the game screen with crosshair (shots not checked).
- ROM Builder: 56 of 56 outputs match the recorded SHA-256.
- Pocket MRAs: 56 of 56 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
