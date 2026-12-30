# setup.py [seed] : assemble the Quartus project (pocket/fpga)
import os, re, glob, shutil, json, sys
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE)
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
prj = os.path.join(HERE, 'fpga'); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_|sram_).*\n', '', head)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + open(os.path.join(HERE, 'pocket_body.sv')).read())
for f in ('dd_core.sv', 'core_constraints.sdc'):
    shutil.copy(os.path.join(HERE, f), core)
src = json.load(open(os.path.join(HERE, 'sources.json')))
for h in glob.glob(os.path.join(root, 'upstream', 'cores', 'dynduke', 'hdl', '*.hex')):
    shutil.copy(h, prj)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
up = '../../upstream/'
kind = {'.sv': 'SYSTEMVERILOG_FILE', '.v': 'VERILOG_FILE', '.vhd': 'VHDL_FILE'}
qsf += [f'set_global_assignment -name {kind[os.path.splitext(f)[1]]} {up}{f}' for f in src['files']]
qsf += [f'set_global_assignment -name {k} core/{f}' for k, f in (('SYSTEMVERILOG_FILE', 'dd_core.sv'),
        ('SYSTEMVERILOG_FILE', 'core_top.sv'), ('VERILOG_FILE', 'core_bridge_cmd.v'), ('SDC_FILE', 'core_constraints.sdc'))]
qsf += [f'set_global_assignment -name VERILOG_MACRO "{d}"' for d in src['defs']]
qsf += [f'set_global_assignment -name SEARCH_PATH {up}{p}' for p in
        ('modules/jtframe/hdl/inc', 'modules/jtframe/hdl/sound', 'modules/jtopl/hdl', 'modules/jt6295/hdl', 'cores/dynduke/pocket')]
qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008',
        'set_global_assignment -name GENERATE_RBF_FILE ON', 'set_global_assignment -name OPTIMIZE_HOLD_TIMING "ALL PATHS"',
        'set_global_assignment -name OPTIMIZE_MULTI_CORNER_TIMING ON',
        'set_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
qsf += ['set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]']
if len(sys.argv) > 1:
    qsf.append(f'set_global_assignment -name SEED {int(sys.argv[1])}')
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready')
