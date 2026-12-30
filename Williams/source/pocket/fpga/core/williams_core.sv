// BAZFRAME Pocket: Williams machine (loader, main ROM in SDRAM, controls, upstream board dispatcher)
module williams_core (
    input  wire        clk_sys, pll_locked, host_reset_n, host_done, in_menu,
    input  wire        lf_empty,
    input  wire [56:0] lf_q,            // {addr[24:0], data[31:0]}, first file byte in data[31:24]
    output reg         lf_rd,
    input  wire [31:0] k1, k2,
    output wire [12:0] dram_a, output wire [1:0] dram_ba, inout wire [15:0] dram_dq,
    output wire  [1:0] dram_dqm, output wire dram_cke, dram_ras_n, dram_cas_n, dram_we_n,
    output wire        sdram_ready,
    output wire        ce_pix, video_hs, video_vs, video_hblank, video_vblank,
    output wire  [7:0] video_r, video_g, video_b,
    output wire signed [15:0] audio_l, audio_r,
    output wire        pause_cpu,
    output wire  [2:0] video_slot
);
wire CLK_SYS = clk_sys;

// ---------------- loader ----------------
reg         ld_we = 0, loading_word = 0;
reg  [24:0] ld_a = 0, wa = 0;
reg   [7:0] ld_d = 0;
reg  [31:0] wd = 0;
reg   [1:0] bn = 0;
reg  [63:0] sd_line = 0;
reg         sd_wpend = 0;
reg  [15:0] sd_waddr = 0;
wire        sd_busy;
always @(posedge clk_sys) begin
    lf_rd <= 1'b0;
    ld_we <= 1'b0;
    if (!loading_word) begin
        if (!lf_empty && !lf_rd && !sd_wpend && sdram_ready) begin
            {wa, wd} <= lf_q; lf_rd <= 1'b1; loading_word <= 1'b1; bn <= 0;
        end
    end else begin
        ld_we <= 1'b1;
        ld_a  <= {wa[24:2], bn};
        ld_d  <= wd[31:24];
        wd    <= {wd[23:0], 8'h00};
        if (wa < 25'h50000) sd_line[{wa[2], bn, 3'd0} +: 8] <= wd[31:24];
        bn <= bn + 2'd1;
        if (bn == 2'd3) begin
            loading_word <= 1'b0;
            if (wa < 25'h50000 && wa[2]) begin sd_wpend <= 1'b1; sd_waddr <= wa[18:3]; end
        end
    end
    if (sd_wpend && sd_wr) sd_wpend <= 1'b0;
end
wire sd_wr = sd_wpend && !sd_busy;

// config block at 50800, DIP bytes at 508C0, CMOS at 50C00
wire        cfg_we  = ld_we && ld_a[24:8] == 17'h00508 && ld_a[7:0] < 8'd189;
wire        dip_we  = ld_we && ld_a[24:3] == 22'h00A118;
wire        cmos_we = ld_we && ld_a[24:10] == 15'h0143;
wire [24:0] cfg_a   = {17'd0, ld_a[7:0]};

reg [7:0] game_var    = 8'd0;
reg [295:0] rom_map   = {296{1'b1}};
reg [7:0] game_flags  = 8'h00;
reg [5:0] in_map[64];
reg [7:0] port_idle[8] = '{8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00};
reg [7:0] port_dip[8]  = '{8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80};
wire [7:0] map_idx8  = cfg_a[7:0] - 8'd20;
wire [7:0] perm_idx8 = cfg_a[7:0] - 8'd84;
wire [5:0] map_idx   = map_idx8[5:0];
wire [5:0] perm_idx  = perm_idx8[5:0];
wire [2:0] idle_idx  = cfg_a[2:0] - 3'd4;
wire [2:0] dip_idx   = cfg_a[2:0] - 3'd4;
reg  [2:0] dip_bit[64];
initial for (int i = 0; i < 64; i++) dip_bit[i] = i % 8;
initial for (int i = 0; i < 64; i++) in_map[i] = 6'd0;
/* verilator lint_off UNUSED */
reg  [7:0] upd_flags = 8'h00;
reg [15:0] upd_addr  = 16'h0000;
reg  [7:0] upd_bit   = 8'h00;
/* verilator lint_on UNUSED */

always @(posedge CLK_SYS) begin
    if (cfg_we) begin
        if (cfg_a >= 25'd84 && cfg_a < 25'd148) dip_bit[perm_idx] <= ld_d[2:0];
        if (cfg_a == 25'd0) game_var   <= ld_d;
        if (cfg_a == 25'd1) game_flags <= ld_d;
        if (cfg_a >= 25'd4  && cfg_a < 25'd12) port_idle[idle_idx] <= ld_d;
        if (cfg_a >= 25'd12 && cfg_a < 25'd20) port_dip[dip_idx]   <= ld_d;
        if (cfg_a >= 25'd20 && cfg_a < 25'd84) in_map[map_idx] <= ld_d[5:0];
        if (cfg_a >= 25'd148 && cfg_a < 25'd185) rom_map[(cfg_a[7:0] - 8'd148) * 8 +: 8] <= ld_d;
        if (cfg_a == 25'd0)   begin upd_flags <= 8'h00; upd_addr <= 16'h0000; upd_bit <= 8'h00; end
        if (cfg_a == 25'd185) upd_flags      <= ld_d;
        if (cfg_a == 25'd186) upd_addr[7:0]  <= ld_d;
        if (cfg_a == 25'd187) upd_addr[15:8] <= ld_d;
        if (cfg_a == 25'd188) upd_bit        <= ld_d;
    end
end



reg [7:0] dip_sw[8] = '{8'hFF,8'hFF,8'hFF,8'hFF,8'h00,8'h00,8'h00,8'h00};
always @(posedge clk_sys) if (dip_we) dip_sw[ld_a[2:0]] <= ld_d;

wire game_vert = game_flags[4];
wire tb_game   = (game_var == 8'd15);
wire joust2    = (game_var == 8'd20);
wire gen2      = (game_var >= 8'd12 && game_var <= 8'd14) || joust2;
// scaler slots, see video.json
assign video_slot = joust2 ? 3'd5 : gen2 ? 3'd1 : game_var == 8'd8 ? 3'd3 : game_var == 8'd9 ? 3'd4 :
                    game_vert ? 3'd2 : 3'd0;

reg [15:0] rst_cnt = 0;
reg        reset = 1;
always @(posedge clk_sys) begin
    if (!pll_locked || !host_reset_n || !host_done || !lf_empty || loading_word || sd_wpend) begin
        rst_cnt <= 0; reset <= 1'b1;
    end else if (!(&rst_cnt)) rst_cnt <= rst_cnt + 1'd1;
    else reset <= 1'b0;
end

// ---------------- Pocket pad -> MiSTer joystick bits (0 R,1 L,2 D,3 U,4..7 buttons,8 coin,9/10 start,11 pause) -------
wire twin = game_var == 8'd2 || game_var == 8'd5 || game_var == 8'd12;   // fire stick on the face buttons
wire revb = game_var <= 8'd1 || game_var == 8'd12;                       // Defender, Stargate, Inferno: R = button 5
function automatic [31:0] pad(input [31:0] k);
    pad = 32'd0;
    pad[3:0]  = {k[0], k[1], k[2], k[3]};
    pad[7:4]  = twin ? {k[4], k[7], k[5], k[6]} : {k[7], k[6], k[5], k[4]};   // twin: up=X down=B left=Y right=A
    pad[8]    = k[14];
    pad[9]    = k[15];
    pad[10]   = !revb && k[9];
    pad[11]   = !revb && k[8];
    pad[12]   = revb && k[9];
    pad[13]   = game_var == 8'd1 && k[8];
endfunction
wire [31:0] joystick_0 = pad(k1), joystick_1 = pad(k2);
wire [15:0] joy_a0 = 16'd0, joy_a1 = 16'd0, joy_r0 = 16'd0, joy_r1 = 16'd0;
wire [127:0] status = 128'd0;
wire [10:0] ps2_key = 11'd0;
wire [24:0] ps2_mouse = 25'd0;

reg pause_tgl = 0, p_d = 0;
wire m_pause_in;
always @(posedge clk_sys) begin
    p_d <= m_pause_in;
    if (reset) pause_tgl <= 0; else if (m_pause_in && !p_d) pause_tgl <= ~pause_tgl;
end
assign pause_cpu = pause_tgl | in_menu;

wire vblank = video_vblank;
wire [12:0] kb = 13'd0;
wire  [2:0] kbx = 3'd0;
wire [2:0] door_pad = joystick_0[16:14] | joystick_1[16:14];
reg        door_up_d = 0, pad_up_tgl = 0;
always @(posedge CLK_SYS) begin
	door_up_d <= door_pad[1];
	if (door_pad[1] & ~door_up_d & ~pause_cpu) pad_up_tgl <= ~pad_up_tgl;
end
wire auto_up = kbx[1] ^ pad_up_tgl, kb_hsreset = kbx[2] | door_pad[2];
wire kb_pause = kb[12];

wire [3:0] dir1_raw = {joystick_0[3] | kb[0], joystick_0[2] | kb[1], joystick_0[1] | kb[2], joystick_0[0] | kb[3]};
wire [3:0] dir2_raw = joystick_1[3:0];
wire [3:0] dir1, dir2;

ctl_joy4way u_j4w1(.clk(CLK_SYS), .en(game_flags[0]), .in(dir1_raw), .out(dir1));
ctl_joy4way u_j4w2(.clk(CLK_SYS), .en(game_flags[0]), .in(dir2_raw), .out(dir2));

wire upd_pause;
wire m_pause = joystick_0[11] | kb_pause | upd_pause;

wire [3:0] rs0, rs1;
ctl_stick_dirs #(.MODE(0), .THRESH(7'd40)) u_rs0(.stick(joy_r0), .dir(rs0));
ctl_stick_dirs #(.MODE(0), .THRESH(7'd40)) u_rs1(.stick(joy_r1), .dir(rs1));
wire [3:0] fire1 = joystick_0[7:4] | {rs0[0], rs0[1], rs0[2], rs0[3]};
wire [3:0] fire2 = joystick_1[7:4] | {rs1[0], rs1[1], rs1[2], rs1[3]};

/* verilator lint_off UNUSED */
wire [35:0] ids;
/* verilator lint_on UNUSED */
ctl_ids u_ids
(
	.joy0(joystick_0[15:0]), .joy1(joystick_1[15:0]), .kb({kb[12:11], kbx[0] | door_pad[0], kb[9:0]}), .dir1(dir1), .dir2(dir2),
	.coin1(joystick_0[8] | kb[8]), .coin2(joystick_1[8] | kb[9]), .coin3(1'b0), .ctl(ids)
);
wire [63:0] ctl_raw =
{
	16'd0,
	kb_hsreset,
	auto_up,
	6'd0,
	joystick_1[5] | joystick_1[9] | joystick_1[10] | kb[7],
	joystick_0[5] | joystick_0[9] | kb[6],
	dir1[3] | dir1[2], dir1[1] | dir1[0],
	ids[35:32],
	fire2,
	fire1,
	ids[23:0]
};

wire [63:0] ctl;
wire [15:0] cpu_wa;
wire  [7:0] cpu_wd;
wire        cpu_we;
williams_updctl u_updctl
(
	.clk(CLK_SYS), .reset(reset), .pause(pause_cpu), .en((status[29:28] != 2'd0) & upd_flags[0]), .mode1(status[29:28] == 2'd1),
	.swap56(upd_flags[1]),
	.face_addr(upd_addr), .face_bit(upd_bit[2:0]), .face_pol(upd_bit[7]),
	.wa(cpu_wa), .wd(cpu_wd), .we(cpu_we), .vblank(vblank),
	.ctl_in(ctl_raw), .ctl_out(ctl), .pause_btn(upd_pause)
);

wire       ms_ev;
wire [9:0] ms_dx, ms_dy;
/* verilator lint_off UNUSED */
wire [2:0] ms_btn;
wire [1:0] track_dir0, track_dir1;
/* verilator lint_on UNUSED */
wire [7:0] track_x0, track_y0, track_x1, track_y1;
wire       tb_tick;
ctl_mouse u_ms(.clk(CLK_SYS), .ps2_mouse(ps2_mouse), .ev(ms_ev), .dx(ms_dx), .dy(ms_dy), .btn(ms_btn));
ctl_tick #(.MODE(1), .DW(14)) u_tbt(.clk(CLK_SYS), .pause(pause_cpu), .vblank(1'b0), .period(14'd16383), .tick(tb_tick));
ctl_trackball #(.CW(16), .OUT_W(8), .MOUSE_SH(7), .STICK_RSH(0), .DPAD_STEP(64), .DZ(24), .LIVE_ANY(1)) u_tb0
(
	.clk(CLK_SYS), .reset(1'b0), .pause(pause_cpu), .rev(2'b10), .unit_sh(2'd0), .base_sh(4'd8), .speed(2'd0), .osd_sens(status[47:45]), .sens_fast(status[48]),
	.mouse_ev(ms_ev), .mouse_dx(ms_dx), .mouse_dy(ms_dy), .spinner(9'd0), .quad_ce(2'b00), .quad_dir(2'b00),
	.tick(tb_tick), .stick_en(1'b1), .stick(joy_a0), .dpad(dir1), .x(track_x0), .y(track_y0), .dir(track_dir0)
);
ctl_trackball #(.CW(16), .OUT_W(8), .MOUSE_SH(7), .STICK_RSH(0), .DPAD_STEP(64), .DZ(24), .LIVE_ANY(1)) u_tb1
(
	.clk(CLK_SYS), .reset(1'b0), .pause(pause_cpu), .rev(2'b10), .unit_sh(2'd0), .base_sh(4'd8), .speed(2'd0), .osd_sens(status[47:45]), .sens_fast(status[48]),
	.mouse_ev(1'b0), .mouse_dx(10'd0), .mouse_dy(10'd0), .spinner(9'd0), .quad_ce(2'b00), .quad_dir(2'b00),
	.tick(tb_tick), .stick_en(1'b1), .stick(joy_a1), .dpad(dir2), .x(track_x1), .y(track_y1), .dir(track_dir1)
);

wire signed [7:0] ax = joy_a0[7:0], ay = joy_a0[15:8];
wire       a_on  = (ax  > 8'sd24) || (ax  < -8'sd24) || (ay  > 8'sd24) || (ay  < -8'sd24);

function [3:0] way49(input [2:0] p);
	case (p) 3'd0: way49 = 4'h0; 3'd1: way49 = 4'h4; 3'd2: way49 = 4'h6; 3'd3: way49 = 4'h7;
	         3'd4: way49 = 4'hB; 3'd5: way49 = 4'h9; default: way49 = 4'h8; endcase
endfunction
wire [10:0] px7 = ({3'd0, ~ax[7], ax[6:0]}) * 11'd7, py7 = ({3'd0, ~ay[7], ay[6:0]}) * 11'd7;
wire  [8:0] s49 = {a_on, way49(px7[10:8]), way49(3'd6 - py7[10:8])};

reg  [5:0] gun_x = 6'd32, gun_y = 6'd32;
reg [18:0] gun_div = 19'd0;
always @(posedge CLK_SYS) begin
	gun_div <= gun_div + 1'd1;
	if (a_on) begin
		gun_x <= {~ax[7], ax[6:2]};
		gun_y <= {~ay[7], ay[6:2]};
	end
	else if (!gun_div) begin
		if (dir1[1] && gun_x != 6'd0)  gun_x <= gun_x - 1'd1;
		if (dir1[0] && gun_x != 6'd63) gun_x <= gun_x + 1'd1;
		if (dir1[3] && gun_y != 6'd0)  gun_y <= gun_y - 1'd1;
		if (dir1[2] && gun_y != 6'd63) gun_y <= gun_y + 1'd1;
	end
end

wire  [7:0] in_port[8];
wire [63:0] pm_idle, pm_sel, pm_dips, pm_ports;
wire [511:0] pm_map;
wire [191:0] pm_dbit;
// genvars at module scope: Quartus 17 rejects `for (genvar ...)` (error 10170)
genvar pm_p, pm_b;
generate
	for (pm_p = 0; pm_p < 8; pm_p = pm_p + 1) begin : g_pm
		assign pm_idle[pm_p*8 +: 8] = port_idle[pm_p];
		assign pm_sel[pm_p*8 +: 8]  = port_dip[pm_p];
		assign pm_dips[pm_p*8 +: 8] = dip_sw[pm_p];
		assign in_port[pm_p]        = pm_ports[pm_p*8 +: 8];
		for (pm_b = 0; pm_b < 8; pm_b = pm_b + 1) begin : g_b
			assign pm_map[(pm_p*8 + pm_b)*8 +: 8]  = {2'b00, in_map[pm_p*8 + pm_b]};
			assign pm_dbit[(pm_p*8 + pm_b)*3 +: 3] = dip_bit[pm_p*8 + pm_b];
		end
	end
endgenerate
ctl_port_map #(.NP(8), .IDW(6), .BASE_MODE(2)) u_pm
(
	.clk(CLK_SYS), .idle(pm_idle), .in_map(pm_map), .dips(32'd0), .port_sel(pm_sel), .dip_bytes(pm_dips),
	.dip_bit(pm_dbit), .ctl(ctl), .ovr_mask(64'd0), .ovr_val(64'd0), .ports(pm_ports)
);


assign m_pause_in = m_pause;

// ---------------- main ROM line buffer in SDRAM ----------------
wire [18:0] main_pa;
reg  [63:0] line = 0;
reg  [15:0] tag = 0, tag_req = 0;
reg         valid = 0, pending = 0;
wire        want = !reset && !pending && (!valid || tag != main_pa[18:3]);
wire        sd_rd = want && !sd_busy && !sd_wr;
wire [63:0] sd_dout;
wire        sd_ready;
reg   [7:0] main_q = 0;
reg         q_ok = 0;
reg  [18:0] q_pa = 0;
always @(posedge clk_sys) begin
    if (sd_rd) begin pending <= 1'b1; tag_req <= main_pa[18:3]; valid <= 1'b0; end
    if (pending && sd_ready) begin line <= sd_dout; tag <= tag_req; valid <= 1'b1; pending <= 1'b0; end
    if (reset && !pending) valid <= 1'b0;
    main_q <= line[{main_pa[2:0], 3'd0} +: 8];
    q_ok   <= valid && tag == main_pa[18:3];
    q_pa   <= main_pa;
end
wire rom_miss = !(q_ok && q_pa == main_pa);

ddram_sdram #(.BASE_W(29'd0)) sdram (
    .clk(clk_sys), .init(!pll_locked), .busy(sd_busy), .rd(sd_rd), .we(sd_wr),
    .addr(sd_wr ? {13'd0, sd_waddr} : {13'd0, main_pa[18:3]}), .din(sd_line), .be(8'hFF),
    .dout(sd_dout), .dout_ready(sd_ready), .ready(sdram_ready),
    .dram_a(dram_a), .dram_ba(dram_ba), .dram_dq(dram_dq), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n));

williams_dispatcher board (
    .clk(clk_sys), .reset(reset), .pause(pause_cpu), .variant(game_var),
    .no_wd(game_flags[5]), .swap07(game_flags[6]), .snd312(game_flags[1]), .ce_pix(ce_pix),
    .in0(in_port[0]), .in1(in_port[1]), .in2(in_port[2]), .in3(in_port[3]), .in4(in_port[4]),
    .gun_x(gun_x), .gun_y(gun_y), .an({track_x1, track_y1, track_x0, track_y0}), .s49(s49),
    .ioctl_addr(ld_a), .ioctl_dout(ld_d), .ioctl_wr0(ld_we), .rom_map(rom_map),
    .main_pa(main_pa), .main_q(main_q), .rom_miss(rom_miss),
    .nv_addr(ld_a[9:0]), .nv_din(ld_d), .nv_we(cmos_we), .nv_dout(),
    .crt_flip(1'b0), .h_adj(4'd0), .v_adj(4'd0),
    .video_r(video_r), .video_g(video_g), .video_b(video_b), .video_hs(video_hs), .video_vs(video_vs),
    .video_hblank(video_hblank), .video_vblank(video_vblank),
    .audio(audio_l), .audio_r(audio_r), .cpu_wa(cpu_wa), .cpu_wd(cpu_wd), .cpu_we(cpu_we));
endmodule
