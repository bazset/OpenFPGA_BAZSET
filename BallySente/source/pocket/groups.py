# Bitstreams: 'sa' = every SAC-1 cartridge board, 'sh' = the same plus Shrike Avenger's 68000. 40 MHz sys, 5 MHz pixel.
import re, os
def gen(up, keep, out):
    t = open(os.path.join(up, 'rtl', 'ballysentesac1_dispatcher.sv'), encoding='utf-8').read()
    if 'shrike' not in keep:                  # no 68000: tie it off so synthesis removes it
        t, n = re.subn(r'(?m)^m68ksv_fleet [^\n]*$', "assign m68k_0_o = '0;", t); assert n == 1
        t, n = re.subn(r'(wire is_shrike\s*=)[^;]*;', r"\g<1> 1'b0;", t); assert n == 1
    open(out, 'w', encoding='utf-8', newline='\n').write(t)
SKIP = r'(^Arcade-|pause\.v|nvram\.v|rtl/art/|ddr_arb|rtl/pll)'
def files(up):
    r = []
    for l in open(os.path.join(up, 'files.qip')):
        m = re.match(r'set_global_assignment -name (\S+_FILE) (\S+)', l.strip())
        if m and not re.search(SKIP, m[2]): r.append((m[1], m[2]))
    return r
GROUPS = {'sa': ['base'], 'sh': ['base', 'shrike']}
CLK = {g: ('40.000000', '5.000000', 50000) for g in GROUPS}
def bitstream(var, flags2): return 'sh' if var == 6 else 'sa'

def gen_cem(up, out):                          # taddr never exceeds 7972, so the range test on the read is not needed
    t = open(os.path.join(up, 'rtl', 'rodimus', 'cem3394', 'cem3394_gen.sv'), encoding='utf-8').read()
    for a, b in (("reg [35:0] tmem [0:7972];", '(* ramstyle = "M10K", romstyle = "M10K" *) reg [35:0] tmem [0:8191];'),
                 ("trq <= (taddr < 13'd7973) ? tmem[taddr] : 36'd0;", "trq <= tmem[taddr];")):
        assert a in t, a; t = t.replace(a, b)
    open(out, 'w', encoding='utf-8', newline='\n').write(t)
