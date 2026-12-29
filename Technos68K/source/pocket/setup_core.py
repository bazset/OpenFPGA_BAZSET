"""Generate tk68_core.sv and the per-bitstream dispatcher from the untouched upstream sources."""
import os, re
HERE = os.path.dirname(os.path.abspath(__file__))
# bitstream -> boards kept. tk = 49 MHz / 7 MHz dots; wwf = WWF Superstars, 48 MHz / 6 MHz dots.
SETS = {'tk': ['dd', 'bo', 'sf'], 'wwf': ['ws']}
BOARDS = {'ws': ('is_ws', 'ws_board ws'), 'dd': ('is_dd', 'dd_board dd'),
          'bo': ('is_bo', 'bo_board bo'), 'sf': ('is_sf', 'sf_board sf')}

def read(p):
    return open(p, encoding='utf-8').read().replace('\r\n', '\n')

def core_sv(src):
    up = read(os.path.join(src, 'Arcade-Technos68K.sv'))
    def cut(a, b):
        i = up.index(a)
        return up[i:up.index(b, i)]
    config = cut('reg [7:0] game_var ', 'wire game_vert')
    controls = cut('wire [3:0] dir1_raw', 'wire [23:0] rgb_out;')
    controls = re.sub(r'\bvblank\b(?!\()', 'bvbl', controls).replace('.bvbl(', '.vblank(')
    t = read(os.path.join(HERE, 'tk68_core.sv'))
    # bvbl / bhbl must be declared before the cut blocks use them
    return t.replace('__CONFIG__', config).replace('__CONTROLS__', controls)

def dispatcher(src, keep):
    t = read(os.path.join(src, 'rtl', 'technos68k_dispatcher.sv'))
    t, n = re.subn(r'(wire is_tc = )[^;]*;', r"\g<1>1'b0;", t); assert n == 1
    drop = ['testcard_board testcard'] + [BOARDS[b][1] for b in BOARDS if b not in keep]
    for b in BOARDS:
        if b not in keep:
            t, n = re.subn(rf'(wire {BOARDS[b][0]} = )[^;]*;', r"\g<1>1'b0;", t); assert n == 1
    if not ({'dd', 'sf'} & set(keep)):
        drop.append('tk_video picture')
    for inst in drop:
        i = t.index('\n' + inst + '\n'); j = t.index('\n);\n', i) + 4
        t = t[:i] + '\n' + t[j:]
    return t

def rtl_files(src):
    out = []
    for l in read(os.path.join(src, 'files.qip')).split('\n'):
        m = re.match(r'set_global_assignment -name (\S+_FILE) (rtl/\S+)', l.strip())
        if not m:
            continue
        kind, f = m[1], m[2]
        if re.search(r'(rtl/art/|pause\.v|hiscore\.v|pll_switch|ddr_arb|testcard|technos68k_dispatcher)', f):
            continue
        out.append((kind, f))
    return out

# clocks: (core MHz, dot MHz, vid90 phase ps, SDRAM clock phase ps, scaler slot)
CLK = {'tk': ('49.000000', '7.000000', 35714, 5102, 0), 'wwf': ('48.000000', '6.000000', 41667, 5208, 1)}
NAMES = {'tk': 'Double Dragon 3 / Combatribes / WrestleFest / Block Out / Agress / Shadow Force', 'wwf': 'WWF Superstars'}

def body(which):
    f_sys, f_vid, p90, pram, slot = CLK[which]
    t = read(os.path.join(HERE, 'pocket_body.sv'))
    for k, v in (('__NAME__', NAMES[which]), ('__F_SYS__', f_sys), ('__F_VID__', f_vid),
                 ('__PH_VID90__', p90), ('__PH_RAM__', pram), ('__SLOT__', slot)):
        t = t.replace(k, str(v))
    assert '__' not in re.sub(r'(?m)//.*$', '', t)
    return t

# Timing: upstream decodes a voice in one clock (step table, add, clamp, multiply, accumulate). On the Pocket that is
# the only path that misses 49 MHz (-0.99 ns, slow 0C). Split over four clocks; a sample tick has thousands to spare.
OKI = 'rtl/rodimus/okim6295/okim6295.sv'
def oki(src):
    return patch(os.path.join(src, OKI), (
        ("S_VD = 4'd7, S_VN = 4'd8;", "S_VD = 4'd7, S_VN = 4'd8,\n                 S_VE = 4'd9, S_VM = 4'd10, S_VS = 4'd11;\nreg  signed [12:0] r_diff;\nreg  signed [18:0] r_out;"),
        ("wire signed [13:0] n_sum  = {{2{v_sig[v][11]}}, v_sig[v]} + {n_diff[12], n_diff};",
         "wire signed [13:0] n_sum  = {{2{v_sig[v][11]}}, v_sig[v]} + {r_diff[12], r_diff};"),
        ("wire signed [18:0] n_out = n_sig * $signed({1'b0, v_vol[v]});",
         "wire signed [18:0] n_out = v_sig[v] * $signed({1'b0, v_vol[v]});     // v_sig already holds the new signal"),
        ("""            S_VD: begin
                v_sig[v] <= n_sig;
                v_stp[v] <= n_stp;
                acc      <= acc + {n_out[18], n_out};
                v_idx[v] <= n_idx;
                if (n_idx >= v_cnt[v]) playing[v] <= 1'b0;
                st       <= S_VN;
            end
""", """            S_VD: begin
                r_diff <= n_diff;
                st     <= S_VE;
            end
            S_VE: begin
                v_sig[v] <= n_sig;
                v_stp[v] <= n_stp;
                v_idx[v] <= n_idx;
                if (n_idx >= v_cnt[v]) playing[v] <= 1'b0;
                st       <= S_VM;
            end
            S_VM: begin
                r_out <= n_out;
                st    <= S_VS;
            end
            S_VS: begin
                acc <= acc + {r_out[18], r_out};
                st  <= S_VN;
            end
""")))

# A tile cache entry keeps its old tag while its rows are refilled. If the next line starts mid-fill (the prefetch pass
# is cut there), the old tile later "hits" and draws the new tile's rows: seen in simulation as a stuck dashed line on
# the WrestleFest FBI screen with the Pocket's slower SDRAM. Retire the tag before the first row write.
TILES = 'rtl/dispatcher/tk_tiles.sv'
def tiles(src):
    return patch(os.path.join(src, TILES), ((
        """        ca_we = have != 3'd0;
    end
end
""", """        ca_we = have != 3'd0;
        if (have == 3'd0 && done == 3'd0) begin     // retire the old tag before its rows are overwritten
            ca_a  = t ? {2'd3, 3'd0, band, col, 2'd2} : {lay, band, col[4:0], 3'd6, 1'b0, 2'd2};
            ca_d  = 8'h00;
            ca_we = 1'b1;
        end
    end
end
"""),))

WSL = 'rtl/boards/ws/ws_layer.sv'
def ws_layer(src):
    return patch(os.path.join(src, WSL), ((
        """            ea  = got == 3'd4 ? {6'b100000, par, col, wbyte[0]} : {2'b01, par, col, wcol, wbyte};
            ed  = got == 3'd4 ? (wbyte[0] ? tag[7:0] : tag[15:8]) : fb;
""", """            ea  = got == 3'd4 ? {6'b100000, par, col, !wbyte[0]} : {2'b01, par, col, wcol, wbyte};
            ed  = got == 3'd4 ? (wbyte[0] ? tag[15:8] : tag[7:0]) : fb;   // high (valid) byte written last
            if (!ewe && got == 3'd0) begin      // retire the old tag before its rows are overwritten
                ewe = 1'b1;
                ea  = {6'b100000, par, col, 1'b0};
                ed  = 8'h00;
            end
"""), ("            if (go && ewe) begin\n", "            if (go && (bv[0] || got == 3'd4)) begin\n")))

PATCHES = {OKI: ('okim6295.sv', oki), TILES: ('tk_tiles.sv', tiles), WSL: ('ws_layer.sv', ws_layer)}

def patch(path, pairs):
    t = read(path)
    for a, b in pairs:
        assert t.count(a) == 1, a
        t = t.replace(a, b)
    return t
