# setup.py : generate the Quartus project in fpga/ from the untouched upstream tree
import os, re, shutil
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE); up = os.path.join(root, 'upstream')
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
prj = os.path.join(HERE, 'fpga'); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)

def sub(t, pat, rep):
    t, n = re.subn(pat, lambda m: rep(m) if callable(rep) else rep, t, count=1, flags=re.S)
    assert n == 1, 'patch did not apply: ' + pat
    return t

t = open(os.path.join(up, 'snk68.sv'), encoding='utf-8', errors='replace').read()
t = sub(t, r'module\s+emu\s*\(', 'module snk68_core\n(\n    input  wire [15:0] pk_joy0, pk_joy1,\n    input  wire        pk_dl, pk_wr,\n    input  wire  [7:0] pk_index, pk_data,\n    input  wire [24:0] pk_addr,\n    output wire        pk_ce, pk_hb, pk_vb, pk_hs, pk_vs,\n    output wire [23:0] pk_rgb,\n    output wire        pk_vid, pk_vid90, pk_clk, pk_locked, pk_pause,\n')
t = sub(t, r'hps_io\s*#\(\.CONF_STR\(CONF_STR\)\)\s*hps_io\s*\(.*?\);',
 '''assign buttons = 0, ps2_key = 0, status = 0, direct_video = 0, hps_forced_scandoubler = 0;
assign ioctl_download = pk_dl, ioctl_upload = 0, ioctl_wr = pk_wr, ioctl_addr = pk_addr, ioctl_dout = pk_data, ioctl_index = pk_index;
assign joy0 = pk_joy0, joy1 = pk_joy1;''')
t = sub(t, r'arcade_video\s*#\(256,24\)\s*arcade_video\s*\(.*?\);',
 '''assign pk_ce = clk_6M, pk_rgb = rgb_pause_out, pk_hb = hbl_delay, pk_vb = vbl_delay, pk_hs = hsync, pk_vs = vsync;
assign pk_clk = clk_sys, pk_locked = pll_locked, pk_pause = pause_cpu;''')
t = sub(t, r'screen_rotate\s+screen_rotate\s*\(\.\*\);', '')
t = sub(t, r'\.outclk_1\(clk_72M\),', '.outclk_1(clk_72M),\n    .outclk_2(pk_vid),\n    .outclk_3(pk_vid90),')
# timing: fx68k -> program cache / CPU data mux missed by 1.5 ns at 72 MHz
t = sub(t, r'/// 68k cpu\s*always @ \(posedge clk_sys\) begin', '''/// 68k cpu
reg [1:0] c18_dly;
reg       rom_cs_s;
reg [16:0] rom_a_s;
always @ (posedge clk_sys) begin
    c18_dly  <= { c18_dly[0], clk_18M };   // CPU bus is taken 2 clocks after the 18M edge, 1 before the next
    rom_cs_s <= m68k_rom_cs;
    rom_a_s  <= m68k_a[17:1];
end

always @ (posedge clk_sys) begin''')
t = sub(t, r'if \( clk_18M == 1 \) begin(\s*// tell 68k)', lambda m: 'if ( c18_dly[1] == 1 ) begin' + m.group(1))
t = sub(t, r'\.cache_req\(m68k_rom_cs\),', '.cache_req(rom_cs_s),')
t = sub(t, r'\.cache_addr\(m68k_a\[17:1\]\),', '.cache_addr(rom_a_s),')
open(os.path.join(core, 'snk68_core.sv'), 'w', encoding='utf-8').write(t)
shutil.copy(os.path.join(up, 'build_id.v'), core)

top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_).*\n', '', head)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + open(os.path.join(HERE, 'pocket_body.sv')).read())
for f in ('pll_pocket.sv', 'core_constraints.sdc'):
    shutil.copy(os.path.join(HERE, f), core)

qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
def add(kind, f): qsf.append(f'set_global_assignment -name {kind} {f}')
for f in ('rtl/t80/T80.qip', 'rtl/fx86k/fx68k.qip', 'rtl/jtopl/hdl/jt26.qip', 'rtl/jt7759/hdl/jt7759.qip'):
    add('QIP_FILE', '../../upstream/' + f)
for f in ('video_timing.v', 'pause.v', 'mem/rom_controller.v', 'mem/tile_cache.v', 'mem/cache.v', 'chip_select.v'):
    add('VERILOG_FILE', '../../upstream/rtl/' + f)
for f in ('math', 'segment', 'download_buffer', 'dual_port_ram'):
    add('VHDL_FILE', f'../../upstream/rtl/mem/{f}.vhd')
for f in ('pll_pocket.sv', 'snk68_core.sv', 'core_top.sv'):
    add('SYSTEMVERILOG_FILE', 'core/' + f)
add('VERILOG_FILE', 'core/core_bridge_cmd.v')
add('SDC_FILE', 'core/core_constraints.sdc')
qsf += ['set_global_assignment -name VERILOG_MACRO "PAUSE_OUTPUT_DIM=1"', 'set_global_assignment -name SEARCH_PATH core', 'set_global_assignment -name SEARCH_PATH ../../upstream/rtl/fx86k',
        'set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008', 'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]',
        'set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
qsf += ['set_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"', 'set_global_assignment -name OPTIMIZATION_TECHNIQUE SPEED',
        'set_global_assignment -name PHYSICAL_SYNTHESIS_REGISTER_RETIMING ON', 'set_global_assignment -name PHYSICAL_SYNTHESIS_COMBO_LOGIC ON',
        'set_global_assignment -name OPTIMIZE_HOLD_TIMING "ALL PATHS"', 'set_global_assignment -name SEED 3']
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready')

# Pocket SDRAM controller with registered pins (generated by mk_sdram.py)
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mk_sdram.py')).read())
import glob
for q in glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fpga', '*.qsf')):
    open(q, 'a').write('\nset_global_assignment -name VHDL_FILE ../sdram_pk.vhd\n')
