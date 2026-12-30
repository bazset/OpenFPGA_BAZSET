# setup.py : assemble the Quartus project (pocket\fpga) from upstream + Pocket files
import os, re, shutil
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE); src = os.path.join(root, 'upstream')
TK = os.path.join(root, '..', 'TECHNOS68K_POCKET', 'pocket')
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
prj = os.path.join(HERE, 'fpga'); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
read = lambda f: open(f, encoding='utf-8-sig').read().replace('\r\n', '\n')
def write(name, t):
    open(os.path.join(core, name), 'w', encoding='utf-8').write(t)
def sub1(t, a, b):
    assert t.count(a) == 1, a
    return t.replace(a, b)

def core_sv():
    up = read(os.path.join(src, 'Arcade-Williams.sv'))
    def cut(a, b):
        i = up.index(a)
        return up[i:up.index(b, i)]
    cfg = cut('reg [7:0] game_var ', 'wire game_vert')
    cfg = sub1(cfg, 'if (ioctl_wr && ioctl_index == 8\'d1) begin', 'if (cfg_we) begin')
    cfg = cfg.replace('ioctl_addr', 'cfg_a').replace('ioctl_dout', 'ld_d')
    ctl = cut('wire [2:0] door_pad', 'wire [23:0] rgb_out;')
    a = ctl.index('reg [7:0] dip_sw[8]'); b = ctl.index('wire  [7:0] in_port[8];')
    ctl = ctl[:a] + ctl[b:]
    ctl = 'wire [12:0] kb = 13\'d0;\nwire  [2:0] kbx = 3\'d0;\n' + ctl
    t = read(os.path.join(HERE, 'williams_core.sv'))
    return t.replace('__CONFIG__', cfg).replace('__CONTROLS__', ctl)

def dispatcher():
    t = read(os.path.join(src, 'rtl', 'williams_dispatcher.sv'))
    t = sub1(t, '    input  logic        ioctl_wr0,\n', '''    input  logic        ioctl_wr0,
    output logic [18:0] main_pa,
    input  logic  [7:0] main_q,
    input  logic        rom_miss,
''')
    a = t.index('logic [18:0] rom_a;'); b = t.index('/////////////////////////////  Shared CPU / sound chip pool')
    t = t[:a] + '''logic [18:0] rom_a;
logic  [7:0] rom_d;
wire  [7:0] mpage = map_b[{2'b00, rom_a[15:12]}];
wire [18:0] bank_off = rom_a - 19'h10000;
assign      main_pa  = rom_a[18:16] == 3'd0 ? {mpage[6:0], rom_a[11:0]} : {bank_base[6:0], 12'd0} + bank_off;
wire        main_ok  = rom_a[18:16] == 3'd0 ? mpage != 8'hFF : !rom_a[18];
logic       main_ok_r;
always_ff @(posedge clk) main_ok_r <= main_ok;
assign rom_d = !main_ok_r ? 8'h00 : swap07 ? {main_q[0], main_q[6:1], main_q[7]} : main_q;
wire        sc_rom_wait = main_ok && rom_miss;

logic [15:0] snd1_a, snd2_a;
logic [15:0] tile_a;
logic  [2:0] pc;
logic  [7:0] snd1_d, snd2_d, tile_d;
logic  [1:0] bg_sel;
logic [14:0] bg_a;
wire        joust2 = (variant == 8'd20);
wire  [7:0] s1page = map_b[{3'b010, snd1_a[14:12]}], s2page = map_b[6'd26 + {3'b000, snd2_a[14:12]}];
wire  [7:0] bgbase = bg_sel == 2'd3 ? 8'hFF : map_b[6'd34 + {4'd0, bg_sel}];

// on-chip ROMs, laid out by mra_to_rom.py: tile 60000 (48K), sound 1 70000 (32K), sound 2 / Joust 2 BG 80000 (96K)
wire        tl_we = ioctl_wr0 && ioctl_addr[24:16] == 9'h006;
wire [15:0] tl_a  = tl_we ? ioctl_addr[15:0] : tile_a;
wire  [7:0] tl_q0, tl_q1;
logic       tl_hi;
always_ff @(posedge clk) tl_hi <= tl_a[15];
dpram_dc #(.widthad_a(15)) rom_tile0 (.clock_a(clk), .address_a(tl_a[14:0]), .data_a(ioctl_dout), .wren_a(tl_we && !tl_a[15]), .q_a(tl_q0), .clock_b(clk), .address_b(15'd0), .q_b());
dpram_dc #(.widthad_a(14)) rom_tile1 (.clock_a(clk), .address_a(tl_a[13:0]), .data_a(ioctl_dout), .wren_a(tl_we && tl_a[15] && !tl_a[14]), .q_a(tl_q1), .clock_b(clk), .address_b(14'd0), .q_b());
assign tile_d = tl_hi ? tl_q1 : tl_q0;

wire        s1_we = ioctl_wr0 && ioctl_addr[24:15] == 10'h00E;
wire  [7:0] s1_q;
dpram_dc #(.widthad_a(15)) rom_snd1 (.clock_a(clk), .address_a(s1_we ? ioctl_addr[14:0] : snd1_a[14:0]), .data_a(ioctl_dout), .wren_a(s1_we), .q_a(s1_q), .clock_b(clk), .address_b(15'd0), .q_b());

wire        ax_we = ioctl_wr0 && ioctl_addr[24:19] == 6'h01 && ioctl_addr[18:17] == 2'd0;    // 80000-9FFFF
wire [16:0] ax_a  = ax_we ? ioctl_addr[16:0] : joust2 ? {bg_sel, bg_a} : {2'd0, snd2_a[14:0]};
wire  [7:0] ax_q0, ax_q1;
logic       ax_hi;
always_ff @(posedge clk) ax_hi <= ax_a[16];
dpram_dc #(.widthad_a(16)) rom_aux0 (.clock_a(clk), .address_a(ax_a[15:0]), .data_a(ioctl_dout), .wren_a(ax_we && !ax_a[16]), .q_a(ax_q0), .clock_b(clk), .address_b(16'd0), .q_b());
dpram_dc #(.widthad_a(15)) rom_aux1 (.clock_a(clk), .address_a(ax_a[14:0]), .data_a(ioctl_dout), .wren_a(ax_we && ax_a[16] && !ax_a[15]), .q_a(ax_q1), .clock_b(clk), .address_b(15'd0), .q_b());

logic s1_ok, s2_ok;
always_ff @(posedge clk) begin
    s1_ok <= s1page != 8'hFF && snd1_a[15];
    s2_ok <= joust2 ? bg_sel != 2'd3 && bgbase != 8'hFF : s2page != 8'hFF && snd2_a[15];
end
assign snd1_d = s1_ok ? s1_q : 8'h00;
assign snd2_d = s2_ok ? (ax_hi ? ax_q1 : ax_q0) : 8'h00;

''' + t[b:]
    t = sub1(t, '.din(williams_sc_0_i.din), .vram_q(williams_sc_0_i.vram_q)', '.din(williams_sc_0_i.din), .vram_q(williams_sc_0_i.vram_q), .rom_wait(sc_rom_wait)')
    t = sub1(t, '.tile_d(pool_qa)', '.tile_d(tile_d)')
    return t

def blitter():
    t = read(os.path.join(src, 'rtl', 'rodimus', 'williams_sc', 'williams_sc.sv'))
    t = sub1(t, '    input  logic  [7:0] vram_q\n', '    input  logic  [7:0] vram_q,\n    input  logic        rom_wait      // ROM byte at the current address not here yet\n')
    t = sub1(t, "4'd4: begin\n", "4'd4: if (!rom_wait) begin\n")
    t = sub1(t, "4'd11: begin\n", "4'd11: if (!rom_wait) begin\n")
    return t

def body():
    t = read(os.path.join(TK, 'pocket_body.sv'))
    t = t.replace('Technos 68000 multicore (__NAME__)', 'Williams multicore')
    for k, v in (('__F_SYS__', '48.000000'), ('__F_VID__', '6.000000'), ('__PH_VID90__', '41667'), ('__PH_RAM__', '5208')):
        t = t.replace(k, v)
    t = sub1(t, 'tk68_core core (', 'williams_core core (')
    t = sub1(t, '.k2(k2), .k3(k3), .k4(k4),', '.k2(k2),')
    t = sub1(t, '.pause_cpu(pause_cpu), .core_reset()', '.pause_cpu(pause_cpu), .video_slot(video_slot)')
    t = sub1(t, "3'd__SLOT__", 'video_slot')
    t = sub1(t, 'wire ce_pix, hs, vs,', 'wire [2:0] video_slot;\nwire ce_pix, hs, vs,')
    return t

shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = read(os.path.join(ref, 'core', 'core_top.v'))
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_).*\n', '', head)
write('core_top.sv', head + body())
write('williams_core.sv', core_sv())
import fix
write('williams_dispatcher.sv', fix.dispatcher(dispatcher()))
write('williams_sc.sv', fix.blitter(blitter()))
write('williams1_main.sv', fix.main_board(read(os.path.join(src, 'rtl', 'boards', 'williams1', 'williams1_main.sv'))))
shutil.copy(os.path.join(TK, 'ddram_sdram.sv'), core)
sdc = read(os.path.join(TK, 'core_constraints.sdc'))
sdc = sdc[:sdc.index('# game config bytes')]
write('core_constraints.sdc', sdc)

qsf = read(os.path.join(ref, 'ap_core.qsf')).split('\n')
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
for l in read(os.path.join(src, 'files.qip')).split('\n'):
    m = re.match(r'set_global_assignment -name (\S+_FILE) (rtl/\S+)', l.strip())
    if not m or re.search(r'(pause\.v|rom_pool|williams_dispatcher|williams_sc\.sv|williams1_main)', m[2]):
        continue
    qsf.append(f'set_global_assignment -name {m[1]} ../../upstream/{m[2]}')
for f in ('williams1_main.sv', 'williams_dispatcher.sv', 'williams_sc.sv', 'williams_core.sv', 'core_top.sv', 'ddram_sdram.sv'):
    qsf.append(f'set_global_assignment -name SYSTEMVERILOG_FILE core/{f}')
qsf += ['set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
        'set_global_assignment -name SDC_FILE core/core_constraints.sdc',
        'set_global_assignment -name SEARCH_PATH ../../upstream/rtl/boards/williams1',
        'set_global_assignment -name SEARCH_PATH ../../upstream',
        'set_global_assignment -name GENERATE_RBF_FILE ON',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]',
        'set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready')
