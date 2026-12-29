# Verification

- The owner tested the P005 build on Analogue Pocket and confirmed it fixes the loading fault (2026-12-29). The release uses the same bitstream, byte for byte.
- [Boot test bench](tb_boot.sv): ModelSim, game JSON load then ROM load, and two relaunch command orderings, all start the game.
- ROM Builder: 5 of 5 outputs match the recorded SHA-256.
- Pocket MRAs: 5 of 5 match with mra-tools-c.
- [Timing](timing_summary.txt)
- Not run: the formal Golden Rule 63 boot-regression evidence gate.
