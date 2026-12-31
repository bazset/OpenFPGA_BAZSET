# setup.py [seed] : assemble the Raiden II Quartus project (r2_pocket/fpga)
import os, re, shutil, sys, glob
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE)
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
prj = os.path.join(HERE, 'fpga' + (sys.argv[1] if len(sys.argv) > 1 else '')); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core); shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
shutil.copytree(os.path.join(HERE, 'rtl'), os.path.join(prj, 'rtl'), dirs_exist_ok=True)
for h in glob.glob(os.path.join(HERE, '*.hex')) + glob.glob(os.path.join(HERE, '*.mem')): shutil.copy(h, prj)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_|sram_|cram).*\n', '', head)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + open(os.path.join(HERE, 'pocket_body.sv')).read())
for f in ('r2_core.sv', 'r2_bridge.sv', 'r2_mem.sv', 'r2_pk.sv', 'core_constraints.sdc'): shutil.copy(os.path.join(HERE, f), core)
for f in glob.glob(os.path.join(prj, 'rtl', '**', '*.*v'), recursive=True) + glob.glob(os.path.join(prj, 'rtl', '**', '*.v'), recursive=True) + [os.path.join(core, n) for n in ('r2_core.sv', 'r2_bridge.sv', 'r2_mem.sv', 'r2_pk.sv')]:
    t = open(f, encoding='utf-8', errors='surrogateescape').read()
    if not t.startswith('`default_nettype'): open(f, 'w', encoding='utf-8', errors='surrogateescape').write('`default_nettype wire\n' + t)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
qsf = [l for l in qsf if not re.search(r'(_FILE|SEARCH_PATH)\s', l) or 'apf/apf.qip' in l]
kind = {'.sv': 'SYSTEMVERILOG_FILE', '.v': 'VERILOG_FILE', '.vhd': 'VHDL_FILE'}
files = ['../../rtl/chip_pool_pkg.sv'] + open(os.path.join(HERE, 'files.txt')).read().split() + [
    '../../rtl/x86sv_all.sv', '../../rtl/x86sv_fleet.sv', '../../rtl/cpu_v30_bridge.sv', 'rtl/sdram.sv', 'rtl/Raiden2/rom_cache.sv',
    'core/r2_bridge.sv', 'core/r2_mem.sv', 'core/r2_core.sv', 'core/r2_pk.sv', 'core/core_top.sv', 'core/core_bridge_cmd.v']
qsf += [f'set_global_assignment -name {kind[os.path.splitext(f)[1]]} {f}' for f in files]
qsf += ['set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name SEARCH_PATH rtl/sound/jt51', 'set_global_assignment -name SEARCH_PATH rtl/sound/jt6295',
        'set_global_assignment -name VERILOG_MACRO "CE_STALL_ON=1"', 'set_global_assignment -name VERILOG_MACRO "SYNTHESIS=1"',
        'set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008', 'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_global_assignment -name OPTIMIZE_HOLD_TIMING "ALL PATHS"', 'set_global_assignment -name OPTIMIZE_MULTI_CORNER_TIMING ON',
        'set_global_assignment -name OPTIMIZATION_MODE "' + ('AGGRESSIVE AREA' if int(sys.argv[1]) == 2 else 'BALANCED') + '"']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
qsf += ['set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]', 'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]']
qsf += ['set_global_assignment -name ALLOW_REGISTER_MERGING ON', 'set_global_assignment -name REMOVE_DUPLICATE_REGISTERS ON', 'set_global_assignment -name FITTER_AGGRESSIVE_ROUTABILITY_OPTIMIZATION ALWAYS', 'set_global_assignment -name AUTO_PACKED_REGISTERS_STRATIXII "MINIMIZE AREA"', 'set_global_assignment -name MUX_RESTRUCTURE ON']
if len(sys.argv) > 1: qsf.append(f'set_global_assignment -name SEED {int(sys.argv[1])}')
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready', prj)


