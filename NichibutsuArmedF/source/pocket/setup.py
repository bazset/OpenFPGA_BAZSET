# setup.py : assemble the Quartus project (pocket/fpga)
import os, re, glob, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE)
subprocess.check_call([sys.executable, os.path.join(HERE, 'gen_core.py')])
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
prj = os.path.join(HERE, 'fpga'); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_|sram_).*\n', '', head)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + open(os.path.join(HERE, 'pocket_body.sv')).read())
for f in ('af_core.sv', 'af_mem.sv', 'af_sdram.sv', 'dual_port_ram.sv', 'core_constraints.sdc'):
    shutil.copy(os.path.join(HERE, f), core)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
up = '../../upstream/rtl/'
files = [('VHDL_FILE', f't80/{n}.vhd') for n in ('T80_Pack', 'T80_ALU', 'T80_Reg', 'T80_MCode', 'T80', 'T80pa')]
files += [('SYSTEMVERILOG_FILE', f'fx86k/{n}.sv') for n in ('fx68k', 'fx68kAlu', 'uaddrPla')]
files += [('VERILOG_FILE', 'jtopl/hdl/' + os.path.basename(f)) for f in sorted(glob.glob(os.path.join(root, 'upstream', 'rtl', 'jtopl', 'hdl', '*.v')))]
files += [('VERILOG_FILE', 'video_timing.v'), ('VERILOG_FILE', 'chip_select.v')]
subprocess.check_call([sys.executable, os.path.join(HERE, 'patch_mcu.py'), os.path.join(core, 'jtframe_8751mcu.v')])
files += [('VERILOG_FILE', f'jtframe/{n}.v') for n in ('jtframe_sync', 'jtframe_dual_ram', 'jtframe_ram')]
up8 = open(os.path.join(root, 'upstream', 'files.qip')).read()
files += [('VHDL_FILE', f[4:]) for f in re.findall(r'rtl/8051/\S+\.vhd', up8)]
qsf += [f'set_global_assignment -name {k} {up}{f}' for k, f in files]
qsf += [f'set_global_assignment -name {k} core/{f}' for k, f in (('SYSTEMVERILOG_FILE', 'dual_port_ram.sv'), ('SYSTEMVERILOG_FILE', 'af_sdram.sv'),
        ('SYSTEMVERILOG_FILE', 'af_mem.sv'), ('SYSTEMVERILOG_FILE', 'af_core.sv'), ('SYSTEMVERILOG_FILE', 'core_top.sv'),
        ('VERILOG_FILE', 'core_bridge_cmd.v'), ('VERILOG_FILE', 'jtframe_8751mcu.v'), ('SDC_FILE', 'core_constraints.sdc'))]
qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008',
        f'set_global_assignment -name SEARCH_PATH {up}fx86k', f'set_global_assignment -name SEARCH_PATH {up}jtopl/hdl',
        'set_global_assignment -name GENERATE_RBF_FILE ON', 'set_global_assignment -name OPTIMIZE_HOLD_TIMING "ALL PATHS"',
        'set_global_assignment -name OPTIMIZE_MULTI_CORNER_TIMING ON',
        'set_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"',
        'set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to sram_dq[*]']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('sram_dq[*]', 'sram_a[*]', 'sram_oe_n', 'sram_we_n', 'sram_ub_n', 'sram_lb_n')]
qsf += [f'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]',
        'set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
if len(sys.argv) > 1:
    qsf.append(f'set_global_assignment -name SEED {int(sys.argv[1])}')
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready')
