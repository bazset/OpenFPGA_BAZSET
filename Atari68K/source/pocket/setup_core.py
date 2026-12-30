"""Generate atari68k_core.sv and the per-bitstream dispatcher from the untouched upstream sources.
First bitstream: Food Fight only (board key 'f'), the simplest of the 11 boards, used to prove the
BAZFRAME Pocket adapter before folding in the rest. Every other board is forced off and dropped."""
import os, re
HERE = os.path.dirname(os.path.abspath(__file__))
# bitstream -> board keys kept. 'foodf' first; later bitstreams add keys here as boards are folded in.
SETS = {'foodf': ['f'], 'main': ['g', 'v', 'e'], 'main2': ['k', 's', 'x', 'b'], 'wide': ['a', 'c']}
BOARDS = {
    'g': ('is_g', 'gauntlet_board gauntlet'),
    'e': ('is_e', 'escape_board escape'),
    'f': ('is_f', 'foodf_board foodf'),
    'k': ('is_k', 'klax_board klax'),
    's': ('is_s', 'sys1_board sys1'),
    'x': ('is_x', 'xybots_board xybots'),
    'v': ('is_v', 'vindictr_board vindictr'),
    'b': ('is_b', 'badlands_board badlands'),
    'a': ('is_a', 'blstroid_board blstroid'),
    'c': ('is_c', 'skullxbo_board skullxbo'),
}
BOARD_FILE = {
    'g': 'rtl/boards/gauntlet/gauntlet_board.sv', 'e': 'rtl/boards/escape/escape_board.sv',
    'f': 'rtl/boards/foodf/foodf_board.sv', 'k': 'rtl/boards/klax/klax_board.sv',
    's': 'rtl/boards/sys1/sys1_board.sv', 'x': 'rtl/boards/xybots/xybots_board.sv',
    'v': 'rtl/boards/vindictr/vindictr_board.sv', 'b': 'rtl/boards/badlands/badlands_board.sv',
    'a': 'rtl/boards/blstroid/blstroid_board.sv', 'c': 'rtl/boards/skullxbo/skullxbo_board.sv',
}

def read(p):
    return open(p, encoding='utf-8').read().replace('\r\n', '\n')

def core_sv(src):
    up = read(os.path.join(src, 'Arcade-Atari68K.sv'))
    def cut(a, b):
        i = up.index(a)
        return up[i:up.index(b, i)]
    config = cut('reg [7:0] game_var ', 'wire game_vert')
    controls = cut('wire [3:0] dir1_raw', 'wire [23:0] rgb_out;')
    t = read(os.path.join(HERE, 'atari68k_core.sv'))
    return t.replace('__CONFIG__', config).replace('__CONTROLS__', controls)

def dispatcher(src, keep):
    t = read(os.path.join(src, 'rtl', 'atari68k_dispatcher.sv'))
    t, n = re.subn(r"(wire is_tc\s*= )[^;]*;", r"\g<1>1'b0;", t); assert n == 1
    drop = ['testcard_board testcard'] + [BOARDS[b][1] for b in BOARDS if b not in keep]
    for b in BOARDS:
        if b not in keep:
            t, n = re.subn(rf"(wire {BOARDS[b][0]}\s*= )[^;]*;", r"\g<1>1'b0;", t); assert n == 1
    for inst in drop:
        i = t.index('\n' + inst + '\n'); j = t.index('\n);\n', i) + 4
        t = t[:i] + '\n' + t[j:]
    return t

def rtl_files(src, keep):
    out = []
    keep_files = {BOARD_FILE[b] for b in keep}
    for l in read(os.path.join(src, 'files.qip')).split('\n'):
        m = re.match(r'set_global_assignment -name (\S+_FILE) (rtl/\S+)', l.strip())
        if not m:
            continue
        kind, f = m[1], m[2]
        if f in keep_files:
            out.append((kind, f))
            continue
        if re.search(r'(rtl/art/|rtl/boards/|pause\.v|hiscore\.v|nvram\.v|pll_switch|ddr_arb|atari68k_dispatcher)', f):
            continue
        out.append((kind, f))
    return out

# clocks: (core MHz, dot MHz, vid90 phase ps, SDRAM clock phase ps, scaler slot)
CLK = {'foodf': ('36.288000', '6.048000', 41336, 6889, "3'd0"),
       'main': ('42.954545', '7.159091', 34921, 5820, "3'd1"),
       'main2': ('42.954545', '7.159091', 34921, 5820, "3'd1"),
       'wide': ('42.954545', '14.318182', 17460, 5820, "(core_var == 8'd10 ? 3'd3 : 3'd2)")}
NAMES = {'foodf': 'Food Fight', 'main': 'Atari 68K', 'main2': 'Atari 68K B', 'wide': 'Atari 68K wide'}

def body(which):
    f_sys, f_vid, p90, pram, slot = CLK[which]
    t = read(os.path.join(HERE, 'pocket_body.sv'))
    for k, v in (('__NAME__', NAMES[which]), ('__F_SYS__', f_sys), ('__F_VID__', f_vid),
                 ('__PH_VID90__', p90), ('__PH_RAM__', pram), ('__SLOT__', slot)):
        t = t.replace(k, str(v))
    assert '__' not in re.sub(r'(?m)//.*$', '', t)
    return t

PATCHES = {}
