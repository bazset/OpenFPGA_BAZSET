# setup.py <group> [seed] : assemble that bitstream's Quartus project (run on the PC from TEHKANZ80_POCKET\pocket)
import os, shutil, re, sys
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p); sys.path.insert(0, p)
import groups
up = os.path.join(root, 'upstream')
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
grp = sys.argv[1]; seed = int(sys.argv[2]) if len(sys.argv) > 2 else 1
prj = os.path.join(p, 'fpga_' + grp + ('' if seed == 1 else f'_s{seed}')); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
for d in ('db', 'incremental_db', 'output_files'): shutil.rmtree(os.path.join(prj, d), ignore_errors=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_).*\n', '', head)
body = open(os.path.join(p, 'pocket_body.sv')).read()
fs, fv, p90 = groups.CLK[grp]; body = body.replace('__FSYS__', fs).replace('__FVID__', fv).replace('__P90__', str(p90))
open(os.path.join(core, 'core_top.sv'), 'w').write(head + body)
for f in ('tech_game.sv', 'sdram_bank.sv', 'pocket_vout.sv', 'core_constraints.sdc'): shutil.copy(os.path.join(p, f), core)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s|NUM_PARALLEL_PROCESSORS|\sSEED\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
import patch_adpcma
ad = 'rtl/rodimus/ym2608sv/ym2608sv_adpcma.sv'
open(os.path.join(core, 'ym2608sv_adpcma.sv'), 'w').write(patch_adpcma.patch(open(os.path.join(up, ad), encoding='utf-8').read()))
for kind, f in groups.files(up):
    qsf.append(f'set_global_assignment -name {kind} ' + ('core/tehkanz80_dispatcher.sv' if f.endswith('tehkanz80_dispatcher.sv') else 'core/ym2608sv_adpcma.sv' if f == ad else '../../upstream/' + f))
groups.gen(up, groups.GROUPS[grp], os.path.join(core, 'tehkanz80_dispatcher.sv'))
qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/core_top.sv',
        'set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/tech_game.sv',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/sdram_bank.sv',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/pocket_vout.sv',
        'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name SEARCH_PATH ../../upstream', 'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_global_assignment -name NUM_PARALLEL_PROCESSORS 8', f'set_global_assignment -name SEED {seed}']
for a, pin in [('FAST_INPUT_REGISTER', 'dram_dq[*]'), ('FAST_OUTPUT_REGISTER', 'dram_dq[*]'), ('FAST_OUTPUT_ENABLE_REGISTER', 'dram_dq[*]'),
               ('FAST_OUTPUT_REGISTER', 'dram_a[*]'), ('FAST_OUTPUT_REGISTER', 'dram_ba[*]'), ('FAST_OUTPUT_REGISTER', 'dram_dqm[*]'),
               ('FAST_OUTPUT_REGISTER', 'dram_ras_n'), ('FAST_OUTPUT_REGISTER', 'dram_cas_n'), ('FAST_OUTPUT_REGISTER', 'dram_we_n')]:
    qsf.append(f'set_instance_assignment -name {a} ON -to {pin}')
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready', prj)
