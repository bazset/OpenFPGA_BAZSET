# Verification

- Owner tested the 0.3.0 all-games pack on Analogue Pocket (2026-12-30). The released bitstreams are byte-identical to it.
- Not every one of the 93 sets was individually verified.
- ROM Builder: 93 of 93 outputs match the ROMs in the tested pack.
- Pocket MRAs: 93 of 93 match with mra-tools-c.
- [Timing](timing_summary.txt)
- openfpga-validator 0.7.0: passed.
- Not run: the formal Golden Rule 63 boot-regression evidence gate.

## Known limits

- Xybots: Twist Left has no Pocket button (L is Pause), so you can only twist right.
- Vindicators and Vindicators Part II were built for twin sticks; the second tread is only partly controllable.
- Marble Madness, Road Runner, Road Blasters, Blasteroids and Bad Lands had analog controls; on Pocket they use the D-pad.
- If a game does not load after you played a different one, power the Pocket off and on.
- High scores and settings are not saved.
- DIP switches are fixed at the arcade defaults.
