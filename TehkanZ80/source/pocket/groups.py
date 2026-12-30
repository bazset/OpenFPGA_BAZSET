# Boards of rtl/tehkanz80_dispatcher.sv; gen() ties the others off so synthesis removes them.
import re, os
ALLB = ['sj', 'bj', 'cal', 'twc', 'sol', 'tec', 'pb', 'wc', 'lv']
def gen(up, keep, out):
    t = open(os.path.join(up, 'rtl', 'tehkanz80_dispatcher.sv'), encoding='utf-8').read()
    for b in ALLB:
        if b in keep: continue
        for n_ in ([b, 'wcb'] if b == 'wc' else [b]):
            t, n = re.subn(rf'(wire is_{n_}\s*=)[^;]*;', r"\g<1> 1'b0;", t); assert n == 1, n_
    open(out, 'w', encoding='utf-8', newline='\n').write(t)
SKIP = r'(^Arcade-|pause\.v|hiscore\.v|nvram\.v|rtl/art/|ddr_arb|rtl/pll)'
def files(up):
    r = []
    for l in open(os.path.join(up, 'files.qip')):
        m = re.match(r'set_global_assignment -name (\S+_FILE) (\S+)', l.strip())
        if m and not re.search(SKIP, m[2]): r.append((m[1], m[2]))
    return r
# One bitstream per board clock (upstream pll_switch set). FVID: pixel clock, its 90 degree shift in ps, system clock
GROUPS = {'tz1': ['sj', 'bj', 'cal', 'pb'], 'tz2': ['sol', 'tec'], 'tz3': ['twc', 'lv'], 'tz4': ['wc'], 'tz5': ['wc']}
CLK = {'tz1': ('48.384000', '6.048000', 41336), 'tz2': ('48.000000', '6.000000', 41667),
       'tz3': ('36.864000', '6.144000', 40690), 'tz4': ('40.000000', '5.000000', 50000), 'tz5': ('48.000000', '6.000000', 41667)}
def bitstream(var, flags2):                  # (board variant, clock set) -> group
    if var in (9, 10): return 'tz4' if flags2 & 3 == 2 else 'tz5'
    return {1: 'tz1', 2: 'tz1', 3: 'tz1', 7: 'tz1', 5: 'tz2', 6: 'tz2', 4: 'tz3', 11: 'tz3'}[var]
