# setup.py a|b : assemble the Quartus project. a = gng/diamrun/sonson (6 MHz video), b = srumbler (8 MHz video)
import os, shutil, re, sys
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); src = os.path.join(root, 'src')
ref = os.environ.get('APF_REF') or os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001',
                                                 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
half = sys.argv[1]
name, off, vmhz, vph = {'a': ('GnG / Diamond Run / Son Son', ('is_srm',), '6', '41667'),
                        'b': ('Speed Rumbler', ('is_gng', 'is_son'), '8', '31250')}[half]
prj = os.path.join(p, 'fpga_' + half); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
if os.path.isdir(os.path.join(ref, 'apf')):
    shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
up = open(os.path.join(src, 'Arcade-Capcom6809.sv')).read().replace('\r\n', '\n')
def cut(a, b):
    i = up.index(a); return up[i:up.index(b, i)]
config = cut('reg [7:0] game_var ', 'wire game_vert')
controls = cut('wire [3:0] dir1_raw', 'wire [23:0] rgb_out;')
controls, n = re.subn(r'\(vblank\)', '(bvbl)', controls); assert n == 4, n   # coin impulse frame tick
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')] if 'wire reset_n,boot_done' in top else None
assert head, 'reference core_top layout changed'
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_).*\n', '', head)
body = open(os.path.join(p, 'pocket_body.sv')).read()
for k, v in (('__HALF__', name), ('__VMHZ__', vmhz), ('__VPH90__', vph), ('__CONFIG__', config), ('__CONTROLS__', controls)):
    assert k in body, k
    body = body.replace(k, v)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + body)
for f in ('ddram_sdram.sv', 'core_constraints.sdc'): shutil.copy(os.path.join(p, f), core)
# the unused boards of this bitstream are tied off so Quartus removes them
t = open(os.path.join(src, 'rtl', 'capcom6809_dispatcher.sv')).read()
for o in off:
    t, n = re.subn(rf'(wire {o}\s*= )[^;]*;', r"\g<1>1'b0;", t); assert n == 1, o
open(os.path.join(core, 'capcom6809_dispatcher.sv'), 'w').write(t)
files = []
for l in open(os.path.join(src, 'files.qip')):
    m = re.match(r'set_global_assignment -name (\S+_FILE) (rtl/\S+)', l.strip())
    if m and not re.search(r'(pause\.v|hiscore\.v|rtl/art/|ddr_arb)', m[2]):
        f = '../../src/' + m[2]
        if m[2].endswith('capcom6809_dispatcher.sv'): f = 'core/capcom6809_dispatcher.sv'
        files.append((m[1], f))
assert any(f == 'core/capcom6809_dispatcher.sv' for _, f in files)
open(os.path.join(prj, 'files.lst'), 'w').write(''.join(f + '\n' for _, f in files))
if os.path.exists(os.path.join(ref, 'ap_core.qsf')):
    shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
    qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
    drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
    qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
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
