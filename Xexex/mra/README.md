# Xexex Pocket ROM recipes

Each version needs two files in `Assets/xexex/common/`: the game (`.rom`) and its 128-byte factory settings (`.nv`).
The Windows ROM Builder makes both from your own MAME ZIP. With mra-tools:

`mra -z <rom folder> -O <out folder> -o xexex.rom xexex.mra`
`mra -z <rom folder> -O <out folder> -o xexex_eeprom.rom xexex.settings.xml`

Then rename `xexex_eeprom.rom` to `xexex.nv` (mra-tools always writes a `.rom` extension).

| Version | Archives | Output | Bytes | SHA-256 | Settings file |
|---|---|---|---:|---|---|
| Orius (FF ver UAA) | orius.zip, xexex.zip | orius.rom | 11927552 | `11b7238879ccdbb7ad39368b571c302c3ff70c55a9175f3d2d97c7f2a16ac408` | orius.nv |
| Xexex (FF ver AAA) | xexexa.zip, xexex.zip | xexexa.rom | 11927552 | `670bb9d8b5c0c18cb3a07922d487c448fcceb90ad0a99fe3cc61ffdd71cc627c` | xexexa.nv |
| Xexex (FF ver EAA) | xexex.zip | xexex.rom | 11927552 | `6e3e5517b3620404e5a4409ab69e9026252f6a98171e81f3daf2de48e75eec87` | xexex.nv |
| Xexex (FF ver JAA) | xexexj.zip, xexex.zip | xexexj.rom | 11927552 | `a9e2f5b43bc0d646cb22b628a7c82e0a3d1d3888c5af927233f52857dec4d63c` | xexexj.nv |
