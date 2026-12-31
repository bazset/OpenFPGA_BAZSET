# setup.py : build gen\ (untouched upstream + scripted Pocket changes) and the Quartus project in fpga\
import os, re, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE)
up = os.path.join(root, 'upstream'); gen = os.path.join(HERE, 'gen'); prj = os.path.join(HERE, 'fpga'); core = os.path.join(prj, 'core')
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')

if os.path.exists(gen): shutil.rmtree(gen)
shutil.copytree(up, gen, ignore=shutil.ignore_patterns('.git', 'releases', 'sim'))
for s in ('make_nossave.py', 'make_pocket_mem.py'):
    subprocess.run([sys.executable, os.path.join(root, 'tools', s), gen], check=True)
# Pocket SDRAM has no chip selects: the refresh meant for MiSTer's second chip would follow the first at once
p = os.path.join(gen, 'rtl', 'sdram.sv'); s = open(p, encoding='utf-8').read().replace('\r\n', '\n')
s, n = re.subn(r'(STATE_RFSH: begin\n\s*state\s*<= STATE_IDLE_5;\n\s*command\s*<= )CMD_AUTO_REFRESH;', r'\1CMD_NOP;', s)
assert n == 1, 'sdram.sv changed upstream'
# BA[0]/[1] must pack into their I/O cells (timing): no separate clear at startup. BA powers up as 0.
s, n = re.subn(r"(?m)^[ \t]*SDRAM_BA[ \t]*<= (0|2'b00);\n", '', s)
assert n == 2, 'sdram.sv changed upstream (BA)'
open(p, 'w', encoding='utf-8').write(s)
shutil.copy(os.path.join(root, 'tools', 'pocket_ddr_psram.sv'), os.path.join(gen, 'pocket_rtl'))

os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head, n = re.subn(r'(?m)^assign\s+(bridge_endian_little|user1|dram_|cram0_|sram_)[^;]*;.*\n', '', head)
assert n >= 14, n
open(os.path.join(core, 'core_top.sv'), 'w').write(head + open(os.path.join(HERE, 'tz_body.sv')).read())
shutil.copy(os.path.join(HERE, 'core_constraints.sdc'), core)

# files.qip -> qsf lines: take the no-savestate branch, leave out the MiSTer top and framework-only files
skip = ('Arcade-TaitoZ', 'video_path.sv', 'mame_keys.sv', 'savestate_ui.sv')
files, on, stack = [], True, []
for line in open(os.path.join(gen, 'files.qip'), encoding='utf-8'):
    t = line.strip()
    m = re.match(r'if \((\d)\) \{', t)
    if m: stack.append(m.group(1) == '1'); on = stack[-1]; continue
    if t == '} else {': on = not stack[-1]; continue
    if t == '}': stack.pop(); on = True; continue
    if not on or not t or any(k in t for k in skip): continue
    m = re.match(r'set_global_assignment -name (\w+_FILE) (\S+)$', t)
    if m: t = f'set_global_assignment -name {m.group(1)} ../gen/{m.group(2).removeprefix("./")}'
    files.append(t)
files.append('set_global_assignment -name SYSTEMVERILOG_FILE ../gen/pocket_rtl/pocket_ddr_psram.sv')
files.append('set_global_assignment -name VERILOG_FILE ../gen/sys/iir_filter.v')
dirs = sorted({os.path.relpath(d, gen).replace('\\', '/') for d, _, f in os.walk(os.path.join(gen, 'rtl'))
               if any(x.endswith(('.mem', '.hex', '.mif', '.vh', '.svh')) for x in f)} | {'rtl'})

qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH|VERILOG_MACRO)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008',
        'set_global_assignment -name VERILOG_INPUT_VERSION SYSTEMVERILOG_2005'] + files
qsf += ['set_global_assignment -name SYSTEMVERILOG_FILE core/core_top.sv',
        'set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
        'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name GENERATE_RBF_FILE ON', 'set_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]']
qsf += [f'set_global_assignment -name SEARCH_PATH ../gen/{d}' for d in dirs]
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n', 'dram_dqm[*]')]
qsf += ['set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in ('cram0_dq[*]', 'cram0_a[*]', 'cram0_adv_n', 'cram0_cre', 'cram0_ce0_n', 'cram0_oe_n', 'cram0_we_n', 'cram0_ub_n', 'cram0_lb_n')]
qsf += [f'set_instance_assignment -name {a} ON -to {n}' for a, n in (('FAST_INPUT_REGISTER', 'cram0_dq[*]'), ('FAST_INPUT_REGISTER', 'cram0_wait'), ('FAST_OUTPUT_ENABLE_REGISTER', 'cram0_dq[*]'))]
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
# microcode that fx68k reads by bare file name
for f in ('microrom.mem', 'nanorom.mem'):
    for d, _, names in os.walk(os.path.join(gen, 'rtl', 'fx68k')):
        if f in names and 'verilator' not in d: shutil.copy(os.path.join(d, f), prj); break
print('project ready')
