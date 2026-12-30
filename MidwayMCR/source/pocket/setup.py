# setup.py [seed] : assemble the Quartus project (run on the PC from MCR_POCKET\pocket)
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
# APF commands, audio serialiser etc. are the Konami 82 body with the PLLs, SDRAM and game instance replaced
k = open(os.path.join(root, '..', 'KONAMI82_POCKET', 'pocket', 'pocket_body.sv')).read()
cmds = k[k.index('// ---- APF commands'):k.index('wire signed [15:0] audio_l')]
audio = k[k.index('// ---- audio: I2S'):]
game = '''wire signed [15:0] audio_l, audio_r;
wire pause_cpu;
tech_game game (
    .clk_74a(clk_74a), .clk(clk_sys), .clk_vid(clk_vid),
    .bridge_wr(bridge_wr), .bridge_addr(bridge_addr), .bridge_wr_data(bridge_wr_data),
    .host_reset_n(reset_n), .allcomplete(allcomplete), .inmenu(osnotify_inmenu),
    .cont1_key(cont1_key), .cont2_key(cont2_key), .cont3_key(cont3_key), .cont4_key(cont4_key),
    .cont1_joy(cont1_joy), .cont2_joy(cont2_joy),
    .video_rgb(video_rgb), .video_de(video_de), .video_hs(video_hs), .video_vs(video_vs),
    .audio_l(audio_l), .audio_r(audio_r), .paused(pause_cpu)
);
assign video_skip = 1'b0;

'''
open(os.path.join(core, 'core_top.sv'), 'w').write(head + open(os.path.join(p, 'pocket_body.sv')).read() + '\n' + cmds + game + audio)
for f in ('tech_game.sv', 'pocket_vout.sv', 'core_constraints.sdc', 'tcs.sv', 'ssio.sv', 'tms5220.sv'): shutil.copy(os.path.join(p, f), core)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s|NUM_PARALLEL_PROCESSORS|\sSEED\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
for l in open(os.path.join(root, 'upstream', 'files.qip')):
    m = re.match(r'set_global_assignment -name (\S+_FILE) (\S+)', l.strip())
    if m and not re.search(r'(^Arcade-|pause\.v|rtl/art/|tape_deck|mcr_field_rotate|rtl/pll)', m[2]):
        mod = [n for n in ('tcs.sv', 'ssio.sv', 'tms5220.sv') if m[2].endswith('/' + n)]
        f = 'core/' + mod[0] if mod else '../../upstream/' + m[2]
        qsf.append(f'set_global_assignment -name {m[1]} {f}')
qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/core_top.sv',
        'set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/tech_game.sv',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/pocket_vout.sv',
        'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name SEARCH_PATH ../../upstream',
        'set_global_assignment -name SEARCH_PATH ../../upstream/rtl/rodimus/tms5220', 'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_global_assignment -name NUM_PARALLEL_PROCESSORS 8', f'set_global_assignment -name SEED {seed}']
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready', prj)
