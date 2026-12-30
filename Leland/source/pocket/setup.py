# assemble the Quartus project (build 1: Off-Road, Track-Pak, Pig Out)
import os, shutil, re
import sys
BUILD = int(sys.argv[1]) if len(sys.argv) > 1 else 1
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE)
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
tk = os.path.join(root, '..', 'TECHNOS68K_POCKET', 'pocket')
def read(p): return open(p, encoding='utf-8').read().replace('\r\n', '\n')

t = read(os.path.join(tk, 'pocket_body.sv'))
a = t.index('// ---- the game machine ----'); b = t.index('// ---- audio: I2S')
game = '''// ---- the game machine ----
wire o_ce, p_de, p_hs, p_vs;
wire [23:0] p_rgb;
wire signed [15:0] audio_l;
leland_core #(.BUILD(__BUILD__)) core (
    .cr_dq(cram0_dq), .cr_adv_n(cram0_adv_n), .cr_ce_n(cram0_ce0_n), .cr_oe_n(cram0_oe_n), .cr_we_n(cram0_we_n),
    .clk_sys(clk_sys), .clk_sdram(clk_ram), .pll_locked(pll_locked), .host_reset_n(s_reset_n[2]), .host_done(s_done[2]),
    .lf_empty(lf_empty), .lf_q(lf_q), .lf_rd(lf_rd), .k1(k1), .k2(k2), .k3(k3), .k4(k4),
    .joy1(cont1_joy), .joy2(cont2_joy), .joy3(cont3_joy),
    .dram_a(dram_a), .dram_ba(dram_ba), .dram_dq(dram_dq), .dram_dqm(dram_dqm), .dram_clk(dram_clk), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n),
    .sram_a(sram_a), .sram_dq(sram_dq), .sram_oe_n(sram_oe_n), .sram_we_n(sram_we_n), .sram_ub_n(sram_ub_n), .sram_lb_n(sram_lb_n),
    .o_ce(o_ce), .o_de(p_de), .o_hs(p_hs), .o_vs(p_vs), .o_rgb(p_rgb), .audio(audio_l));
wire [15:0] audio_r = audio_l;
wire pause_cpu = 1'b0;

// ---- video: registered on clk_vid (same PLL, edge aligned) ----
reg [23:0] o_rgb; reg o_de, o_hs, o_vs;
always @(posedge clk_vid) begin o_rgb <= p_rgb; o_de <= p_de; o_hs <= p_hs; o_vs <= p_vs; end
assign video_rgb = o_rgb;
assign video_de  = o_de;
assign video_hs  = o_hs;
assign video_vs  = o_vs;
assign video_skip = 1'b0;

'''
t = t[:a] + game.replace('__BUILD__', str(BUILD)) + t[b:]
t = t.replace('Technos 68000 multicore (__NAME__)', 'Leland multicore, build %d' % BUILD)
for k, v in (('__F_SYS__', '48.000000'), ('__F_VID__', '6.000000'), ('__PH_VID90__', '41667'), ('__PH_RAM__', '3472')):
    t = t.replace(k, v)
t = re.sub(r'wire\s+sdram_ready;\n.*s_ramrdy = 0;\n.*sdram_ready\};\n', '', t)
t = t.replace('pll_locked && s_ramrdy[2]', 'pll_locked')
assert 'sdram_ready' not in t and '__' not in t

sdc = read(os.path.join(tk, 'core_constraints.sdc'))
sdc = sdc[:sdc.index('# game config bytes')].replace('general[3]', 'general[1]')
sdc = re.sub(r'# SDRAM clock is \+90.*', '# SDRAM clock is +60 deg, as upstream', sdc)

prj = os.path.join(HERE, 'fpga_gen3' if BUILD == 1 else 'fpga_gen4'); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = read(os.path.join(ref, 'core', 'core_top.v'))
head = top[:top.index('wire reset_n,boot_done')]
head, n = re.subn(r'(?m)^assign cram0_(dq|adv_n|ce0_n|oe_n|we_n)\b.*\n', '', head)
assert n == 5
head = re.sub(r'(?m)^assign cram0_(ub_n|lb_n)\b.*$', r"assign cram0_\1 = 1'b0;", head)
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_|sram_).*\n', '', head)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + t)
open(os.path.join(core, 'core_constraints.sdc'), 'w').write(sdc)
for f in ('leland_core.sv', 'pocket_retimer.sv'):
    shutil.copy(os.path.join(HERE, f), core)
qsf = read(os.path.join(ref, 'ap_core.qsf')).splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
skip = re.compile(r'Leland\.s|retimer|ddr_loader')
for l in read(os.path.join(root, 'src', 'files.qip')).split('\n'):
    m = re.match(r'set_global_assignment -name (\S+) (\S+)', l.strip())
    if m and not skip.search(m[2]):
        qsf.append(f'set_global_assignment -name {m[1]} ../../src/{m[2]}')
qsf += ['set_global_assignment -name SEARCH_PATH ../../src',
        'set_global_assignment -name SEARCH_PATH ../../src/rtl/s80x86',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/pocket_retimer.sv',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/leland_core.sv',
        'set_global_assignment -name SYSTEMVERILOG_FILE core/core_top.sv',
        'set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
        'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready')
