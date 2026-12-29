# setup.py m75|bowmen|m77|m80 : assemble one Quartus project (one bitstream per board clock / video clock)
import os, shutil, re, sys
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); src = os.path.join(root, 'src')
ref = os.environ.get('APF_REF') or os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001',
                                                 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
half = sys.argv[1]
#          name, clk_sys MHz, video MHz, slot
HALVES = {'m75':    ('Vigilante / Buccaneers / Captain X', 36.864, 6.144, 0),
          'bowmen': ('Bowmen',                             36.0,   6.0,   0),
          'm77':    ('Meikyu Jima',                        48.0,   8.0,   1),
          'm80':    ('Match It / Shisensho / Sichuan II',  48.0,  12.0,   2)}
name, smhz, vmhz, slot = HALVES[half]
refn = int(smhz * 7.7)          # SDRAM refresh interval in clk_sys cycles (< 7.8 us)
afs = round(smhz * 1e6 / 48000) - 1
prj = os.path.join(p, 'fpga_' + half); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
up = open(os.path.join(src, 'Arcade-IremM75.sv')).read().replace('\r\n', '\n')
def cut(a, b):
    i = up.index(a); return up[i:up.index(b, i)]
config = cut('reg [7:0] game_var ', 'wire game_vert')
controls = cut('wire [3:0] dir1_raw', 'wire [23:0] rgb_out;')
controls, n = re.subn(r'\(vblank\)', '(bvbl)', controls); assert n == 4, n   # coin impulse frame tick
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
assert 'wire reset_n,boot_done' in top, 'reference core_top layout changed'
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_).*\n', '', head)
body = open(os.path.join(p, 'pocket_body.sv')).read()
for k, v in (('__HALF__', name), ('__SMHZ__', f'{smhz:.6f}'), ('__VMHZ__', f'{vmhz:.6f}'),
             ('__VPH90__', str(round(250000 / vmhz))), ('__SPH90__', str(round(250000 / smhz))),
             ('__SLOT__', str(slot)), ('__AFS__', str(afs)), ('__CONFIG__', config), ('__CONTROLS__', controls)):
    assert k in body, k
    body = body.replace(k, v)
assert body.count('ddram_sdram sdram (') == 1
body = body.replace('ddram_sdram sdram (', f'ddram_sdram #(.INIT_N({int(smhz * 250)}), .REF_N({refn})) sdram (')
open(os.path.join(core, 'core_top.sv'), 'w').write(head + body)
for f in ('ddram_sdram.sv', 'core_constraints.sdc'): shutil.copy(os.path.join(p, f), core)

# ---- prune what this bitstream's games never use (Pocket has less than half the DE10-Nano's logic) ----
t = open(os.path.join(src, 'rtl', 'iremm75_dispatcher.sv')).read().replace('\r\n', '\n')
def sub(text, pat, rep, count=1):
    text, n = re.subn(pat, lambda m: rep, text, flags=re.S); assert n == count, (pat, n); return text
if half == 'm80':
    t = sub(t, r'wire is_m75 = [^;]*;', "wire is_m75 = 1'b0;")
    t = sub(t, r'\n// m75 board \(variants.*?\n\);\n', '\nassign m75_pr_i = \'0;\n')
else:
    t = sub(t, r'wire is_m80 = [^;]*;', "wire is_m80 = 1'b0;")
    t = sub(t, r'\n// m80 board \(variant 6\).*?\n\);\n', '\nassign m80_pr_i = \'0;\n')
def drop(inst, outsig):
    global t
    t = sub(t, rf'\n(ym\w+|mc68705p3 #\(\.R3\(1\'b1\)\)) {inst}\b.*?\);\n', f"\nassign {outsig} = '0;\n")
if half in ('bowmen',): drop('ym2151_0', 'ym2151_0_o')
if half in ('m77', 'm80'):
    drop('ym2203_0', 'ym2203_0_o'); drop('ym2203_1', 'ym2203_1_o')
if half != 'm75': drop('mc68705p3_0', 'mc68705p3_0_o')
open(os.path.join(core, 'iremm75_dispatcher.sv'), 'w').write(t)
b = open(os.path.join(src, 'rtl', 'boards', 'm75', 'm75_board.sv')).read().replace('\r\n', '\n')
for sig in {'m75': ('is_bowmen', 'is_m77'), 'bowmen': ('is_duin', 'is_m77', 'is_capx'),
            'm77': ('is_bowmen', 'is_duin', 'is_capx'), 'm80': ()}[half]:
    b, n = re.subn(rf'(wire {sig}\s*= )[^;]*;', r"\g<1>1'b0;", b); assert n == 1, sig
open(os.path.join(core, 'm75_board.sv'), 'w').write(b)

files = []
for l in open(os.path.join(src, 'files.qip')):
    m = re.match(r'set_global_assignment -name (\S+_FILE) (\S+)', l.strip())
    if not m or re.search(r'(Arcade-IremM75\.sv|pause\.v|hiscore\.v|rtl/art/|ddr_arb|pll_switch)', m[2]): continue
    f = '../../src/' + m[2]
    for n in ('iremm75_dispatcher.sv', 'm75_board.sv'):
        if m[2].endswith(n): f = 'core/' + n
    files.append((m[1], f))
assert sum(f.startswith('core/') for _, f in files) == 2
open(os.path.join(prj, 'files.lst'), 'w').write(''.join(f + '\n' for _, f in files))
if os.path.exists(os.path.join(ref, 'ap_core.qsf')):
    shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
    qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
    drop_re = re.compile(r'(_FILE|SEARCH_PATH)\s')
    qsf = [l for l in qsf if not drop_re.search(l) or 'apf/apf.qip' in l]
    qsf += [f'set_global_assignment -name {k} {f}' for k, f in files]
    qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008',
            'set_global_assignment -name SYSTEMVERILOG_FILE core/core_top.sv',
            'set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
            'set_global_assignment -name SYSTEMVERILOG_FILE core/ddram_sdram.sv',
            'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
            'set_global_assignment -name SEARCH_PATH ../../src', 'set_global_assignment -name GENERATE_RBF_FILE ON',
            'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]',
            'set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]']
    qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
            ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
    open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready', half)
