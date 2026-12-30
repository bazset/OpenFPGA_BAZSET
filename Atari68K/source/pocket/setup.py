# setup.py foodf : assemble the Quartus project for the Food Fight bitstream (first of the 11 Atari68K boards)
import os, shutil, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE); src = os.path.join(root, 'upstream')
sys.path.insert(0, HERE)
import setup_core as sc
ref = os.path.join('C:\\', 'BAZSET_BUILD', 'CAPCOM6809_POCKET', 'release', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
which = sys.argv[1]
prj = os.path.join(HERE, 'fpga_' + which); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_).*\n', '', head)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + sc.body(which))
open(os.path.join(core, 'atari68k_core.sv'), 'w').write(sc.core_sv(src))
open(os.path.join(core, 'atari68k_dispatcher.sv'), 'w').write(sc.dispatcher(src, sc.SETS[which]))
for f in ('ddram_sdram.sv', 'core_constraints.sdc'):
    shutil.copy(os.path.join(HERE, f), core)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008']
for kind, f in sc.rtl_files(src, sc.SETS[which]):
    qsf.append(f'set_global_assignment -name {kind} ../../upstream/{f}')
qsf += ['set_global_assignment -name SYSTEMVERILOG_FILE core/atari68k_dispatcher.sv',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/atari68k_core.sv',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/core_top.sv',
        'set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/ddram_sdram.sv',
        'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name SEARCH_PATH ../../upstream', 'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]',
        'set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready', which)
