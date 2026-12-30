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
import subprocess
subprocess.check_call([sys.executable, '-I', os.path.join(HERE, 'patch.py')])
for f in ('kp_core.sv', 'kp_mem.sv', 'kp_top_pocket.sv', 'core_constraints.sdc'):
    shutil.copy(os.path.join(HERE, f), core)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
up = '../../upstream/'
files, extra = [], []
for l in open(os.path.join(root, 'upstream', 'files.qip'), encoding='utf-8'):
    m = re.match(r'set_global_assignment -name (\w+) (\S+)', l.strip())
    if not m:
        continue
    k, f = m.groups()
    if k == 'SEARCH_PATH':
        extra.append(f'set_global_assignment -name SEARCH_PATH {up}{f}')
    elif k.endswith('VERILOG_FILE') and re.search(r'rtl/(rmZ80|rm8051|rmYM2203|rmOKIADPCM|rmRam|ss/(savestate|ss_chip|memory_stream|raiden_ddr_if)|common/ddram_4port|kaneko/(kaneko_pandora|kp_bg|kaneko_calc1)|rmSdram/sdrc(_job)?\.sv)', f):
        files.append((k, up + f))
files += [('SYSTEMVERILOG_FILE', 'core/' + f) for f in ('kp_mem.sv', 'kp_top_pocket.sv', 'kp_core.sv', 'core_top.sv')]
files += [('VERILOG_FILE', 'core/core_bridge_cmd.v')]
# Quartus carries `default_nettype from one file into the next; APF leaves it at none
open(os.path.join(core, 'nettype_wire.v'), 'w').write('`default_nettype wire\n')
files.insert(0, ('VERILOG_FILE', 'core/nettype_wire.v'))
qsf += [f'set_global_assignment -name {k} {f}' for k, f in files] + extra
# memory initialisation files some chips load by name
for ext in ('mem', 'hex', 'mif'):
    for h in glob.glob(os.path.join(root, 'upstream', 'rtl', '*', f'*.{ext}')):
        shutil.copy(h, prj)
qsf += ['set_global_assignment -name SDC_FILE core/core_constraints.sdc']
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
