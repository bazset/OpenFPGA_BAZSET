# P002 verification (1.0.1)

- **Change:** `source/vendor/bazframe/rtl/bf_pocket_boot.sv` only, plus fitter seed 2. Fixes the black screen on relaunch (issue #6).
- **Cause found in simulation:** a verified ROM was refused if the Pocket took over 1 second to answer the ready message, sent a command the core did not know, or sent Reset Exit early. Which of these the Pocket does when a Settings folder exists was not captured.
- **Bench:** [tb_issue6.sv](tb_issue6.sv). With a good ROM, P001 starts in 3 of 11 host scenarios and P002 in 11 of 11. Both refuse a corrupt ROM.
- **Quartus 17.0.2 Lite, 5CEBA4F23C8:** 14,400 (78%) ALMs, 234 of 308 M10K. All corners pass: worst setup +0.109 ns. See [timing_summary.txt](timing_summary.txt).
- **Hardware:** the owner confirmed this exact bitstream on Analogue Pocket on 2026-12-29.
- **Not repeated for P002:** the full-game simulation below. Game logic is unchanged.

# P001 verification (1.0.0)

- **Quartus 17.0.2 Lite, 5CEBA4F23C8:** 14,119 (76%) ALMs, 234 of 308 M10K. All corners pass: worst setup +0.091 ns.
- **Limits:** memory I/O timing uses assumed board delays, because Analogue does not publish trace delays. 4 input and 23 output ports have no timing constraint.
- **Full system:** Simulation with a local ROM booted, took a coin, started a game and played 1,500 frames, including a fight, with no SDRAM timing errors, no tile or ROZ line underruns and no dropped sprites.
- **Load path:** the same source family loaded a 64 KB test image through the real APF SPI pins. Every SDRAM word, the CRC, the pad mapping, a menu restart and a host reset passed.
- **ROM loader:** the file-to-memory map matched an independent map built from the upstream MRA, with 0 bad bytes.
- **Hardware:** the owner confirmed this exact bitstream works on Analogue Pocket on 2026-12-23. It was tested inside a private two-game pack; the release changes only the packaging.
