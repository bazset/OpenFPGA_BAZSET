#!/usr/bin/env python3
"""Generate MRAs for the TehkanZ80 core straight from MAME source. Engine: RodimusCoresMaster_MiSTer/tools/mra_lib.py
(its docstring has the release layout, the ioctl index map and the game-ID block).

Usage:
    gen_mra.py <releases_dir> [set ...]      (no sets: every supported set)
    gen_mra.py --check                       every GAME() in DRIVERS accounted for, every ROM_START parsed
    gen_mra.py --rom-budget                  passaudit 5c: block-RAM footprint of the index-0 map vs max-game packing

Index-0 layout (index0() hook; per set, never per variant in the loader):
    0x000000  packed store (block RAM, dispatcher "Shared ROM blocks"): every on-chip region of the set, packed in
              REGION_ORDER order from 0, each region 256-byte aligned
    0x040000  ROM_PARALLEL "proms" block (colour PROMs read every pixel)
    0x080000  off-chip image (DDR3 through ddr_rom, top level ROM_DDR = 1): every ROM_OFFCHIP region, packed the same way
CPU regions are split at DIRECT (the top of the CPU's directly mapped ROM): bytes at or above it become region
<cpu>_bank (offset - DIRECT) and go off-chip with the graphics (bank windows, e.g. f000-f7ff = <cpu> + 0x10000 + n * 0x800).
Game-ID byte 3 (flags2) bits 1-0: core clock set for pll_switch (PLL_SET; 0 = 48.384, 1 = 48.000, 2 = 40.000,
3 = 36.864 MHz).
Game-ID block bytes from 84 (PORT_SLOTS 8): [0] board sub-variant, [1] decryption id (CRYPT), then 3 bytes (little
endian, index-0 byte address) per slot of REGION_ORDER[driver] (0xFFFFFF = absent in this set).
"""
import re
import sys
sys.path.insert(0, "/Work/Projects/RodimusCoresMaster_MiSTer/tools")
import mra_lib


STORE_BASE, PROM_BASE, OFF_BASE, ALIGN = 0x000000, 0x040000, 0x080000, 0x100

# decryption id (game-ID core byte 1): what decodes the main CPU's opcode / data fetches
CRYPT = {"none": 0, "315-5015": 1, "315-5018": 2, "315-5128": 3, "317-0004": 4, "lvcardsa": 5, "pbaction2": 6}

# canonical region order per driver = the board's region slot numbers (cfg byte 2 + 3 * slot)
REGION_ORDER = {
    "senjyo.cpp":   ["maincpu", "sub", "dac", "decryption_proms", "fgtiles", "bgtiles1", "bgtiles2", "bgtiles3", "sprites"],
    "bombjack.cpp": ["maincpu", "audiocpu", "fgtiles", "bgtiles", "bgmaps", "sprites"],
    "tehkanwc.cpp": ["maincpu", "sub", "audiocpu", "gfx1", "gfx2", "gfx3", "adpcm"],
    "solomon.cpp":  ["maincpu", "audiocpu", "fgtiles", "bgtiles", "sprites"],
    "tecmo.cpp":    ["maincpu", "soundcpu", "maincpu_bank", "txtiles", "fgtiles", "bgtiles", "sprites", "adpcm"],
    "pbaction.cpp": ["maincpu", "audiocpu", "subcpu", "fgchars", "bgchars", "sprites"],
    # wc90: audiocpu_bank (sound ROM bytes above c000, never mapped) last = slot 12, past the board's 12 decoded bases
    "wc90.cpp":     ["maincpu", "sub", "audiocpu", "maincpu_bank", "sub_bank", "chars", "tiles1_2", "tiles3_4",
                     "sprites_hi", "sprites_lo", "ymsnd", "ym2608", "audiocpu_bank"],
    "wc90b.cpp":    ["maincpu", "sub", "audiocpu", "maincpu_bank", "sub_bank", "audiocpu_bank", "chargfx",
                     "tilegfx", "spritegfx"],
    "lvcards.cpp":  ["maincpu", "proms", "tiles"],
}

# top of each CPU's directly mapped ROM (MAME address maps); the rest of the region is bank data / unused
DIRECT = {
    ("tecmo.cpp", "maincpu"): 0xC000,
    ("wc90.cpp", "maincpu"): 0x8000, ("wc90.cpp", "sub"): 0xC000, ("wc90.cpp", "audiocpu"): 0xC000,
    ("wc90b.cpp", "maincpu"): 0x8000, ("wc90b.cpp", "sub"): 0x10000, ("wc90b.cpp", "audiocpu"): 0x8000,
}
# MAME region size where the board reads past the loaded data: the MRA writes the zeros, so DDR3 past the image
# is never read (tehkanwc: the ADPCM counter parks in the empty half of adpcm when quiet)
REGION_FILL = {("tehkanwc.cpp", "adpcm"): 0x8000, ("lvcards.cpp", "tiles"): 0x10000, ("wc90.cpp", "ymsnd"): 0x20000,
               ("wc90.cpp", "sub_bank"): 0x14000}   # pac90: the bank ROM is not dumped (reads zeros)
DIRECT_BY_SET = {("calorieb", "maincpu"): 0x20000}    # 0x10000-0x17fff = /M1 opcode table, fetched like the program

# core clock set per driver (pll_switch, top level); PLL_SET_BY_SET overrides one set
PLL_MHZ = [48.384, 48.0, 40.0, 36.864]
PLL_SET = {"senjyo.cpp": 0, "bombjack.cpp": 0, "pbaction.cpp": 0, "tecmo.cpp": 1, "wc90.cpp": 1,
           "solomon.cpp": 1, "wc90b.cpp": 2, "tehkanwc.cpp": 3, "lvcards.cpp": 3}
PLL_SET_BY_SET = {"geminib": 0}
# board raster per variant (clocks per pixel at the board's clock set, H total, V total), for the hiscore wait
RASTER = {4: (6, 384, 264), 9: (8, 384, 264), 11: (6, 384, 264), 1: (8, 384, 264), 2: (8, 384, 264), 3: (8, 384, 264), 5: (8, 384, 264),   # 5 solomon: #unverified (no raw timing)
          6: (8, 384, 264), 7: (8, 384, 264),                                          # 7 pbaction: #unverified (no raw timing)
          10: (8, 320, 264)}                                                           # 10 wc90b: #unverified (no raw timing)

GFX = ["fgtiles", "bgtiles", "bgtiles1", "bgtiles2", "bgtiles3", "sprites", "bgmaps", "gfx1", "gfx2", "gfx3", "txtiles",
       "fgchars", "bgchars", "characters", "bg_tiles", "chars", "tiles1_2", "tiles3_4", "chargfx", "tilegfx", "spritegfx"]
# lvcards "tiles" stay on chip: the board's only layer, read through the store's second port (no sound CPU)
BANKS = ["maincpu_bank", "sub_bank", "audiocpu_bank"]
# ROM_OFFCHIP: estimated DDR3 read rates per region kind (latency, not rate, is the cost for CPU bank windows)


class Core(mra_lib.Core):
    RBF = "TehkanZ80"
    DRIVERS = ["senjyo.cpp", "bombjack.cpp", "tehkanwc.cpp", "solomon.cpp", "tecmo.cpp", "pbaction.cpp",
               "wc90.cpp", "wc90b.cpp", "lvcards.cpp"]
    PER_DRIVER = True
    PARENT_DRIVERS = ["pacman.cpp"]          # pac90's parent puckman (Pac-Man hardware, not this core)
    MACRO_HEADERS = []
    CLK_HZ, FRAME_HZ = 48_384_000, 48_384_000 / 8 / (384 * 264)  # set 0, Bomb Jack raster; per set in hiscore_xml()
    ART_NATIVE = (256, 224)
    IGNORED_REGIONS = {"plds", "prom"}     # eurogael GALs / 82S129: board logic, never read
    PORT_SLOTS = 8                           # silkwormp: 8 nibble ports
    # frame of the last boot write to each hiscore.dat area on this core (clones share their parent's entry); senjyo
    # family: the first frame the areas hold their end values; wc90 / wc90b: the boot RAM test is the only write
    # (twcup90 f24, twcup90b1 f26: the later frame for both families)
    HISCORE_INIT_FRAME = {"bombjack": 1202, "calorie": 4, "starforc": 165, "senjyo": 378, "baluba": 12, "solomon": 597,
                          "rygar": 374, "gemini": 742, "silkworm": 780, "silkwormp": 535, "pbaction": 628, "tehkanwc": 268,
                          "tehkanwcd": 268, "tehkanwch": 268, "twcup90": 26}
    # hiscore.dat lines dropped: counters MAME's plugin uses as a start gate (wc90 804d: frame counter; tecmo c848:
    # text RAM stepping every 2 frames); hiscore.v checks every line's sentinels once, so a gate makes the restore miss
    HS_DROP = {("wc90.cpp", 0x804D), ("wc90b.cpp", 0x804D), ("tecmo.cpp", 0xC848)}
    HISCORE_FROM = {"bombjackbl": "bombjack",   # no hiscore.dat entry; same areas and initial table as bombjack
                    "twcup90b3": "twcup90b1",   # no entry; same writes as twcup90b1
                    "silkwormg": "silkworm"}    # no entry; silkworm's table on the gemini layout's RAM (hiscore_addr)
    NVRAM = {"lvcardsa": 0x800, "lvpoker": 0x800, "ponttehk": 0x800}   # MAME NVRAM device (6000-67ff, DEFAULT_ALL_1)

    # region -> (virtual base for place(), size); index0() repacks every set (see the docstring)
    REGIONS = {r: (i * 0x100000, 0x100000)
               for i, r in enumerate(sorted({r for v in REGION_ORDER.values() for r in v} | {"proms"}))}

    ROM_PARALLEL = {"proms": "lvcards / lvpoker / ponttehk colour PROMs (R, G, B) read every pixel while the CPU "
                             "fetches from the packed store"}
    ROM_OFFCHIP = {**{r: "graphics planes, ~0.4-0.8 M rows/s per layer" for r in GFX},
                   "adpcm": "MSM5205 samples (4-8 kHz x 4 bit)", "ymsnd": "YM2608 ADPCM-B samples",
                   "ym2608": "YM2608 internal rhythm ROM (ADPCM-A, MAME device ROM ym2608.zip)",
                   **{r: "CPU bank windows (f000-f7ff / 8000-bfff) and unmapped bytes above the direct ROM" for r in BANKS}}

    # (driver, machine, init) -> (board variant, sub-variant, decryption): variant 0 = test card, 1 senjyo, 2 bombjack,
    # 3 calorie, 4 tehkanwc, 5 solomon, 6 tecmo, 7 pbaction, 8 unused (Tecmo Bowl: own core), 9 wc90, 10 wc90b, 11 lvcards
    # MRA <category> per parent
    CATEGORY_BY_PARENT = {"senjyo": "Shooter", "starforc": "Shooter", "baluba": "Platform", "bombjack": "Platform",
                          "calorie": "Platform", "tehkanwc": "Sports", "gridiron": "Sports", "teedoff": "Sports",
                          "solomon": "Puzzle", "rygar": "Platform", "gemini": "Shooter", "silkworm": "Shooter",
                          "backfirt": "Shooter", "pbaction": "Pinball", "twcup90": "Sports",
                          "puckman": "Maze", "lvcards": "Casino", "ponttehk": "Casino"}

    SUPPORTED = {
        ("senjyo.cpp", "senjyo", "init_senjyo"): (1, 0, "none"),
        ("senjyo.cpp", "senjyo", "init_starforc"): (1, 1, "none"),
        ("senjyo.cpp", "senjyox_e", "init_starfore"): (1, 3, "315-5015"),
        ("senjyo.cpp", "starforb", "init_starfore"): (1, 2, "315-5015"),
        ("senjyo.cpp", "senjyox_a", "init_starfora"): (1, 1, "315-5018"),
        ("bombjack.cpp", "bombjack", "empty_init"): (2, 0, "none"),
        ("bombjack.cpp", "calorie", "empty_init"): (3, 0, "317-0004"),
        ("bombjack.cpp", "calorieb", "init_calorieb"): (3, 1, "none"),
        ("tehkanwc.cpp", "tehkanwc", "empty_init"): (4, 0, "none"),
        ("tehkanwc.cpp", "tehkanwcb", "empty_init"): (4, 1, "none"),
        ("solomon.cpp", "solomon", "empty_init"): (5, 0, "none"),
        ("tecmo.cpp", "rygar", "init_rygar"): (6, 0, "none"),
        ("tecmo.cpp", "gemini", "init_gemini"): (6, 1, "none"),
        ("tecmo.cpp", "geminib", "init_gemini"): (6, 2, "none"),
        ("tecmo.cpp", "silkworm", "init_silkworm"): (6, 3, "none"),
        ("tecmo.cpp", "silkwormj", "init_silkworm"): (6, 4, "none"),
        ("tecmo.cpp", "silkwormp", "init_silkworm"): (6, 5, "none"),
        ("tecmo.cpp", "backfirtb", "init_gemini"): (6, 6, "none"),
        ("pbaction.cpp", "pbaction", "empty_init"): (7, 0, "none"),
        ("pbaction.cpp", "pbactionx", "init_pbaction2"): (7, 1, "pbaction2"),
        ("pbaction.cpp", "pbactionx", "empty_init"): (7, 1, "315-5128"),
        ("pbaction.cpp", "pbactiont", "empty_init"): (7, 2, "none"),
        ("wc90.cpp", "wc90", "empty_init"): (9, 0, "none"),
        ("wc90.cpp", "wc90t", "empty_init"): (9, 1, "none"),
        ("wc90.cpp", "pac90", "empty_init"): (9, 2, "none"),
        ("wc90b.cpp", "wc90b", "init_wc90b"): (10, 0, "none"),
        ("wc90b.cpp", "eurogael", "init_wc90b"): (10, 1, "none"),
        ("lvcards.cpp", "lvcards", "empty_init"): (11, 0, "none"),
        ("lvcards.cpp", "lvcardsa", "init_lvcardsa"): (11, 1, "lvcardsa"),
        ("lvcards.cpp", "lvpoker", "empty_init"): (11, 2, "none"),
        ("lvcards.cpp", "ponttehk", "empty_init"): (11, 3, "none"),
    }

    PORTS = [("P1",), ("P2",), ("SYSTEM",), ("DSW1", "SW1"), ("DSW2", "SW2")]
    _TEH = [("P1BUT",), ("P2BUT",), ("SYSTEM",), ("DSW1",), ("DSW2",), ("DSW3",)]
    _TEC = lambda sys_: [("JOY1",), ("BUTTONS1",), ("JOY2",), ("BUTTONS2",)] + [(s,) for s in sys_] + [("DSWA",), ("DSWB",)]
    PORTS_BY_MACHINE = {
        "tehkanwc": _TEH, "tehkanwcb": _TEH,
        "rygar": _TEC(["SYS_0"]), "gemini": _TEC(["SYS_1"]), "geminib": _TEC(["SYS_1"]), "backfirtb": _TEC(["SYS_1"]),
        "silkworm": _TEC(["SYS_2"]), "silkwormj": _TEC(["SYS_2"]), "silkwormp": _TEC(["SYS_2", "SYS_3"]),
        "wc90": [("P1",), ("P2",), ("SYSTEM",), ("DSW1",), ("DSW2",)],
        "wc90t": [("P1",), ("P2",), ("SYSTEM",), ("DSW1",), ("DSW2",)],
        "pac90": [("P1",), ("P2",), ("SYSTEM",), ("DSW1",), ("DSW2",)],
        "wc90b": [("P1",), ("P2",), ("DSW1",), ("DSW2",)], "eurogael": [("P1",), ("P2",), ("DSW1",), ("DSW2",)],
        **{m: [("IN0",), ("IN1",), ("IN2",), ("DSW0",), ("DSW1",)] for m in ("lvcards", "lvcardsa", "lvpoker", "ponttehk")},
    }
    # Lovely Cards board, one pad: A Deal / Double, B Bet, X Black, Y Red; holds 1-5 across the
    # top of the pad = L, D-pad Left, Up, Right, R; D-pad Down = Cancel / Take Score; Start also deals (top level wire)
    LV_SETS = ("lvcards", "lvcardsa", "lvpoker", "ponttehk")
    _GAMBLE = {("GAMBLE_DEAL", 0): 5, ("GAMBLE_BET", 0): 6, ("GAMBLE_LOW", 0): 7, ("GAMBLE_HIGH", 0): 8,
               ("POKER_HOLD1", 0): 32, ("POKER_HOLD2", 0): 3, ("POKER_HOLD3", 0): 1, ("POKER_HOLD4", 0): 4,
               ("POKER_HOLD5", 0): 33, ("POKER_CANCEL", 0): 2, ("MEMORY_RESET", 0): 51,
               ("OTHER", 0): 9}             # Call Attendant / Hopper Reset / Coinout Sensor share one id (gambling sets)
    # operator inputs (fleet rule): unmapped J1 slots after Rack Test, 11-15 = joystick_0[19:15] (the top level ORs each
    # into its id), named per set from the ids its map uses, no pad default. id -> (J1 slot, name)
    OP_SLOTS = {22: (11, "Service Mode"), 50: (12, "Service"), 51: (13, "Reset All"), 52: (14, "Clear Stats"),
                55: (15, "Remove Credit"), 53: (16, "Call Attendant"), 54: (17, "Hopper Reset")}
    # several IPT_OTHER bits per machine: own ids by MAME port name (Coinout Sensor, a hopper sensor, stays on id 9)
    CTL_BY_NAME = {"ponttehk": {("OTHER", 0, "Call Attendant"): 53, ("OTHER", 0, "Hopper Reset"): 54},
                   "lvpoker": {("OTHER", 0, "Hopper Reset"): 54}}
    OP_NAMES = {"lvcards": {22: "Analyzer"}, "lvcardsa": {22: "Analyzer"},
                "lvpoker": {22: "Analyzer", 51: "Memory Reset"}}
    CTL = {**mra_lib.Core.CTL, ("SERVICE1", 0): 50}   # service credit: its own id
    CTL_BY_MACHINE = {**dict.fromkeys(("lvcards", "lvcardsa"), _GAMBLE),
                      "lvpoker": {**_GAMBLE, ("SERVICE2", 0): 52, ("SERVICE3", 0): 55},   # Clear Stats, Remove Credit
                      "ponttehk": {**_GAMBLE, ("SERVICE2", 0): 51, ("SERVICE3", 0): 52}}  # Reset All, Clear Stats
    BUTTONS_BY_MACHINE = {**dict.fromkeys(("lvcards", "lvcardsa", "lvpoker"),
                                          {1: "Deal / Double", 2: "Bet", 3: "Black", 4: "Red", 5: "Hold 1", 6: "Hold 5"}),
                          "ponttehk": {1: "Hit", 2: "Stand", 3: "Bonus Game", 4: "Use Credit", 5: "Remove Credit"}}
    # L / R carry holds 1 / 5, so Start 2P (no second player) and Pause get no pad default
    LV_PAD = "A,B,X,Y,Select,Start,,,L,R"
    # Pontoon (blackjack): Hit / Stand / Bonus Game / Use Credit on the face buttons, Pause L, Remove Credit R
    PONT_PAD = "A,B,X,Y,Select,Start,,L,R"
    # wc90b: the 4 RGN_FRAC planes of each graphics region byte-interleaved (MRA <interleave>), so one 8 x 8 unit's 4
    # planes x 8 rows are 32 contiguous bytes = 4 consecutive DDR3 rows (scattered planes cost a DDR3 page miss each)
    INTERLEAVE = {**{("wc90b.cpp", r): 4 for r in ("chargfx", "tilegfx", "spritegfx")},
                  # wc90: the ROM_LOAD16_BYTE sprite halves merged back into word layout (one 8 x 8 packed tile =
                  # 32 contiguous bytes)
                  ("wc90.cpp", ("sprites_hi", "sprites_lo")): 2}

    def extra_segments(self, g):
        # wc90 / pac90: the YM2608's internal rhythm ROM (MAME device ROM, not in the sets' zips) -> DDR3
        if g["drv"] != "wc90.cpp":
            return []
        return [dict(region="ym2608", dst=0, len=0x2000, name="ym2608_adpcm_rom.bin", crc="23c9e0d8", src=0,
                     flen=0x2000, zip="ym2608.zip")]

    # pbaction.cpp buttons: BUTTON1 left flipper, BUTTON2 right flipper, BUTTON3 ball start, BUTTON4 shake. The top
    # level swaps pad A / B for this board, so names= lists the pad slots after that wire: slot 1 (A) = BUTTON2 Right
    # Flipper, slot 2 (B) = BUTTON1 Left Flipper
    PB_BUTTONS = {"BUTTON1": "Right Flipper", "BUTTON2": "Left Flipper", "BUTTON3": "Ball Start", "BUTTON4": "Shake"}

    def port_fixup(self, g, ports):
        if g["drv"] != "pbaction.cpp":
            return ports
        return {t: [dict(f, name=self.PB_BUTTONS.get(f["type"], f["name"])) if t in ("P1", "P2") else f for f in fl]
                for t, fl in ports.items()}

    def mra(self, g, games, with_art=False):
        text = super().mra(g, games, with_art)
        imap = self.setup(g)["imap"]
        used = set(imap.values() if isinstance(imap, dict) else imap)
        ops = {sl: self.OP_NAMES.get(g["machine"], {}).get(i, nm) for i, (sl, nm) in self.OP_SLOTS.items() if i in used}
        if ops:
            def add(m):
                names = m.group(1).split(",")
                if len(names) != 11:
                    raise SystemExit(f'{g["name"]}: {len(names)} J1 names, expected 11 before the operator slots')
                names += ["-"] * (max(ops) + 1 - len(names))
                for sl, nm in ops.items():
                    names[sl] = nm
                return f'<buttons names="{",".join(names)}"'
            text, n = re.subn(r'<buttons names="([^"]*)"', add, text, count=1)
            if n != 1:
                raise SystemExit(f'{g["name"]}: no <buttons> element for the operator slots')
        if g["machine"] not in self.LV_SETS:
            return text
        pad = self.PONT_PAD if g["machine"] == "ponttehk" else self.LV_PAD
        text, n = re.subn(r'(<buttons names="[^"]*" default=")[^"]*"', rf'\g<1>{pad}"', text, count=1)
        if n != 1:
            raise SystemExit(f'{g["name"]}: no <buttons> element for the Lovely Cards pad defaults')
        return text

    def pll_set(self, g):
        return PLL_SET_BY_SET.get(g["name"], PLL_SET[g["drv"]])

    def flags2(self, g):
        return self.pll_set(g)

    def hiscore_addr(self, g, a):
        # silkwormg (gemini board layout): silkworm's work RAM 0x1000 lower - table c262-c2c5, score copies c54e / c572
        if g["name"] == "silkwormg" and 0xD000 <= a < 0xE000:
            return a - 0x1000
        return a

    def hiscore_xml(self, g):
        drop = {a for d, a in self.HS_DROP if d == g["drv"]}
        if drop:
            self.hiscores = {k: [ln for ln in v if not (ln.startswith("@:") and int(ln.split(",")[2], 16) in drop)]
                             for k, v in self.hiscores.items()}
        variant = self.board(g)[0]
        self.CLK_HZ = round(PLL_MHZ[self.pll_set(g)] * 1_000_000)
        if variant in RASTER:
            div, ht, vt = RASTER[variant]
            self.FRAME_HZ = self.CLK_HZ / div / (ht * vt)
        return super().hiscore_xml(g)

    # ------------------------------------------------------------ index-0 layout

    def pre_place(self, segs, g, variant):
        """CPU regions split at their direct-ROM top: the rest becomes <cpu>_bank (offset - top)."""
        out = []
        for s in segs:
            top = DIRECT_BY_SET.get((g["name"], s["region"]), DIRECT.get((g["drv"], s["region"])))
            if top is None or s["dst"] + s["len"] <= top:
                out.append(s)
                continue
            if s["dst"] < top:
                n = top - s["dst"]
                out.append(dict(s, len=n))
                s = dict(s, src=s["src"] + n, dst=top, len=s["len"] - n)
            out.append(dict(s, region=s["region"] + "_bank", dst=s["dst"] - top))
        return out

    @staticmethod
    def _base(r):
        return re.sub(r"_n?(lo|hi)$", "", r or "")

    def index0(self, segs, g, variant):
        order = REGION_ORDER[g["drv"]]
        regions = {}
        for s in segs:
            regions.setdefault(s["region"], []).append(s)
        unknown = set(regions) - set(order) - set(self.ROM_PARALLEL)
        if unknown:
            raise SystemExit(f'{g["name"]}: regions {sorted(unknown)} not in REGION_ORDER[{g["drv"]}]')
        vbase = {r: self.REGIONS[r][0] for r in regions}
        for r in regions:
            size = REGION_FILL.get((g["drv"], r))
            ext = max(s["addr"] - vbase[r] + s["len"] for s in regions[r])
            if size and ext < size:
                regions[r].append({"region": r, "addr": vbase[r] + ext, "dst": ext, "src": 0, "len": size - ext, "fill": 0, "name": "", "crc": ""})
        out, bases = [], {}
        cursor = {"on": STORE_BASE, "off": OFF_BASE}
        for r in order + [p for p in sorted(self.ROM_PARALLEL) if p not in order]:
            if r not in regions:
                continue
            ext = max(s["addr"] - vbase[r] + s["len"] for s in regions[r])
            if r in self.ROM_PARALLEL:
                base = PROM_BASE
            else:
                side = "off" if self._base(r) in self.ROM_OFFCHIP else "on"
                base = cursor[side]
                cursor[side] = -(-(base + ext) // ALIGN) * ALIGN
            bases[r] = base
            out += [dict(s, addr=s["addr"] - vbase[r] + base) for s in regions[r]]
        if cursor["on"] > PROM_BASE:
            raise SystemExit(f'{g["name"]}: packed store {cursor["on"]:#x} overruns {PROM_BASE:#x}')
        _, sub, crypt = variant
        tail = [sub, CRYPT[crypt]]
        for r in order:
            b = bases.get(r, 0xFFFFFF)
            tail += [b & 0xFF, (b >> 8) & 0xFF, (b >> 16) & 0xFF]
        return sorted(out, key=lambda s: s["addr"]), tail


if __name__ == "__main__":
    Core().main(sys.argv)
