# Boards and which bitstream they go in. The three YM/PSG families share chips; Side Arms has its own dot clock (8 MHz).
import re, os
ALLB = ['tc', 'c1942', 'vulgus', 'exedexes', 'commando', 'gunsmoke', 'higemaru', 'lwings', 'blktiger', 'c1943', 'sidearms']
GROUPS = {'cz1': ['c1942', 'vulgus', 'exedexes', 'commando', 'gunsmoke', 'higemaru'],
          'cz2': ['lwings', 'blktiger', 'c1943'],
          'cz3': ['sidearms']}
FVID = {g: ('8.000000', 31250) if 'sidearms' in b else ('6.000000', 41667) for g, b in GROUPS.items()}
def board(v):
    for hi, b in ((0, 'tc'), (2, 'c1942'), (4, 'vulgus'), (5, 'exedexes'), (6, 'commando'), (7, 'gunsmoke'), (8, 'higemaru'),
                  (14, 'lwings'), (16, 'blktiger'), (18, 'c1943'), (22, 'sidearms')):
        if v <= hi: return b
def gen(up, keep, out):                      # dispatcher with the other boards tied off (synthesis removes them)
    t = open(os.path.join(up, 'rtl', 'capcomz80_dispatcher.sv'), encoding='utf-8').read()
    for b in ALLB:
        if b not in keep:
            t, n = re.subn(rf'(wire is_{b}\s*=)[^;]*;', r"\g<1> 1'b0;", t); assert n == 1, b
    for k in '01':                           # Pocket timing: register each SN76489 sample (one clock, inaudible)
        a = f'assign sn76489_{k}_o.sound = sn76489_{k}_sound;'; assert t.count(a) == 1
        t = t.replace(a, f'logic signed [10:0] sn76489_{k}_q;\nalways_ff @(posedge clk) sn76489_{k}_q <= sn76489_{k}_sound;\nassign sn76489_{k}_o.sound = sn76489_{k}_q;')
    open(out, 'w', encoding='utf-8', newline='\n').write(t)
SKIP = r'(^Arcade-|pause\.v|hiscore\.v|rtl/art/|ddr_arb|rtl/pll|testcard_board_none)'
def files(up):
    r = []
    for l in open(os.path.join(up, 'files.qip')):
        m = re.match(r'set_global_assignment -name (\S+_FILE) (\S+)', l.strip())
        if m and not re.search(SKIP, m[2]): r.append((m[1], m[2]))
    return r
