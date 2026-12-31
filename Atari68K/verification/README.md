# Verification

## 1.0.1 (2026-12-31)

- main, main2 and wide rebuilt; foodf unchanged from 1.0.0. Released files are those in the owner test pack.
- Timing met; worst setup slack of the rebuilt files is in timing_summary.txt.
- openfpga-validator 0.7.0: passed.
- Per-game control results were not recorded.

## 1.0.0

- Owner tested the 0.3.0 all-games pack on Analogue Pocket (2026-12-30). The released bitstreams are byte-identical to it.
- Not every one of the 93 sets was individually verified.
- ROM Builder: 93 of 93 outputs match the ROMs in the tested pack.
- Pocket MRAs: 93 of 93 match with mra-tools-c.
- [Timing](timing_summary.txt)
- openfpga-validator 0.7.0: passed.
- Not run: the formal Golden Rule 63 boot-regression evidence gate.

## Known limits

- Vindicators and Vindicators Part II: right tread is X up and B down; their buttons are A, Y, R and L.
- In Vindicators and Xybots, L is a game button: pause with the Pocket menu.
- Marble Madness, Road Runner, Road Blasters, Blasteroids and Bad Lands had analog controls; on Pocket they use the D-pad.
- If a game does not load after you played a different one, power the Pocket off and on.
- High scores and settings are not saved.
- DIP switches are fixed at the arcade defaults.
