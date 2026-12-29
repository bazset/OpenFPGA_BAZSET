# setup.py : assemble the Quartus project (fpga_pc10)
import os, re, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE); src = os.path.join(root, 'src')
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
prj = os.path.join(HERE, 'fpga_pc10'); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
subprocess.run([sys.executable, os.path.join(HERE, 'gen.py'), src, core], check=True)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_|sram_).*\n', '', head)
body = open(os.path.join(HERE, 'pocket_body_pc.sv')).read()
for k, v in (('__F_SYS__', '42.954545'), ('__F_VID__', '5.369318'), ('__PH_VID90__', '46561'), ('__PH_RAM__', '5820')):
    body = body.replace(k, v)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + body)
for f in ('ddram_sdram.sv', 'sram_prg.sv', 'pc_video.sv', 'core_constraints.sdc'):
    shutil.copy(os.path.join(HERE, f), core)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008']
skip = re.compile(r'ddr_frame_store|dual_screen|burst_mux|pause\.v|hiscore|nvram|nintendopc_dispatcher|pc10_board|ddr_arb')
for f in re.findall(r'rtl/[^\s\]\)"]+\.s?v\b', open(os.path.join(src, 'files.qip')).read()):
    if not skip.search(f):
        qsf.append(f"set_global_assignment -name {'SYSTEMVERILOG_FILE' if f.endswith('.sv') else 'VERILOG_FILE'} ../../src/{f}")
for f in ('nintendopc_dispatcher', 'pc10_board', 'pc_core', 'core_top', 'ddram_sdram', 'sram_prg', 'pc_video'):
    qsf.append(f'set_global_assignment -name SYSTEMVERILOG_FILE core/{f}.sv')
qsf += ['set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
        'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name SEARCH_PATH ../../src', 'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]',
        'set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to sram_dq[*]']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n',
         'sram_a[*]', 'sram_we_n', 'sram_oe_n', 'sram_ub_n', 'sram_lb_n')]
qsf += [f'set_global_assignment -name SEED {s}' for s in sys.argv[1:2]]
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready')
