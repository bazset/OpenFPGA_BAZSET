# setup.py [seed] : assemble the Quartus project (run on the PC from VICDUAL_POCKET\pocket)
import os, shutil, re, sys
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p)
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
seed = int(sys.argv[1]) if len(sys.argv) > 1 else 1
prj = os.path.join(p, 'fpga' + ('' if seed == 1 else f'_s{seed}')); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
for d in ('db', 'incremental_db', 'output_files'): shutil.rmtree(os.path.join(prj, d), ignore_errors=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_).*\n', '', head)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + open(os.path.join(p, 'pocket_body.sv')).read())
for f in ('vd_game.sv', 'pocket_vout.sv', 'core_constraints.sdc'): shutil.copy(os.path.join(p, f), core)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s|NUM_PARALLEL_PROCESSORS|\sSEED\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
for l in open(os.path.join(root, 'upstream', 'files.qip')):
    m = re.match(r'set_global_assignment -name (\S+_FILE) (\S+)', l.strip())
    if m and not re.search(r'(^"?Arcade-|pause\.v|hiscore\.v|sdram|rtl/art/|sys/|\.sdc|pll)', m[2]):
        qsf.append(f'set_global_assignment -name {m[1]} ../../upstream/{m[2]}')
qsf += ['set_global_assignment -name SYSTEMVERILOG_FILE core/core_top.sv',
        'set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/vd_game.sv',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/pocket_vout.sv',
        'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_global_assignment -name NUM_PARALLEL_PROCESSORS 8', f'set_global_assignment -name SEED {seed}']
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready', prj)
