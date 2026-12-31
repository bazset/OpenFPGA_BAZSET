// BAZFRAME Pocket: Atari 68000 core, clk_sys side (everything except the APF shell, so it can be simulated whole).
// The config and control-map blocks are cut unchanged from Arcade-Atari68K.sv (C) 2026 Rodimus, MIT licence.
// No save file (BAZFRAME Pocket standard): hiscore + NVRAM pool inputs on the dispatcher stay tied idle.
module atari68k_core (
    input  logic        clk_sys,
    input  logic        pll_locked,
    input  logic        host_reset_n,    // synchronised to clk_sys
    input  logic        host_done,       // synchronised: all data slots loaded
    input  logic        in_menu,         // synchronised
    // loader FIFO (show-ahead): {bridge byte address[24:0], 32-bit big-endian word}
    input  logic        lf_empty,
    input  logic [56:0] lf_q,
    output logic        lf_rd,
    // synchronised Pocket pads
    input  logic [31:0] k1, k2, k3, k4,
    // SDRAM
    output logic [12:0] dram_a,
    output logic  [1:0] dram_ba,
    inout  wire  [15:0] dram_dq,
    output logic  [1:0] dram_dqm,
    output logic        dram_cke, dram_ras_n, dram_cas_n, dram_we_n,
    output logic        sdram_ready,
    // native video / audio
    output logic        ce_pix, video_hs, video_vs, video_hblank, video_vblank,
    output logic  [7:0] video_r, video_g, video_b,
    output logic signed [15:0] audio_l, audio_r,
    output logic        pause_cpu,
    output logic        core_reset,
output logic  [7:0] core_var
);
wire CLK_SYS = clk_sys;

// ---- ROM loader: .rom = 96 config/DIP bytes, index-0 image at 128 ----
reg         ioctl_wr = 0;
reg  [24:0] ioctl_addr = 0;
reg   [7:0] ioctl_dout = 0, ioctl_index = 0;
reg   [1:0] bn = 0;
reg   [1:0] gap = 0;
reg         pk_we = 0;
reg  [21:0] pk_a = 0;
reg  [63:0] pk_d = 0;
wire        g_busy;
wire [24:0] lf_a = lf_q[56:32] + {23'd0, bn};
wire  [7:0] lf_b = lf_q[31 - 8*bn -: 8];
wire [24:0] img_a = lf_a - 25'd128;
initial lf_rd = 0;
always @(posedge clk_sys) begin
    ioctl_wr <= 0;
    lf_rd    <= 0;
    if (pk_we && !g_busy) pk_we <= 0;
    if (gap != 0) gap <= gap - 2'd1;
    else if (!lf_empty && sdram_ready && !(pk_we && g_busy)) begin
        ioctl_dout <= lf_b;
        if (lf_a >= 25'd128) begin
            ioctl_wr <= 1; ioctl_index <= 8'd0; ioctl_addr <= img_a;
            pk_d[{img_a[2:0], 3'b000} +: 8] <= lf_b;
            if (img_a[2:0] == 3'd7) begin pk_we <= 1; pk_a <= img_a[24:3]; end
        end else begin
            ioctl_wr <= lf_a < 25'd96; ioctl_index <= 8'd1; ioctl_addr <= lf_a;
        end
        bn <= bn + 2'd1;
        if (bn == 2'd3) begin lf_rd <= 1; gap <= 2'd2; end
    end
end
wire ioctl_download = !host_done || !lf_empty || pk_we;
reg [15:0] boot_cnt = 0;
always @(posedge clk_sys)
    if (ioctl_download) boot_cnt <= 0; else if (!(&boot_cnt)) boot_cnt <= boot_cnt + 16'd1;
reg reset = 1;
always @(posedge clk_sys) reset <= !host_reset_n || ioctl_download || !(&boot_cnt);
assign core_reset = reset;
assign core_var = game_var;

// ---- controls in MiSTer joystick bit order ----
function automatic [15:0] joy(input [31:0] k);
    joy = 16'd0;
    joy[0] = k[3]; joy[1] = k[2]; joy[2] = k[1]; joy[3] = k[0];
    joy[4] = k[4]; joy[5] = k[5]; joy[6] = k[6]; joy[7] = k[7];    // A B X Y
    joy[8] = k[14]; joy[9] = k[15]; joy[10] = k[9];                // Coin = Select, Start, 2P start = R
    joy[12] = k[10]; joy[13] = k[11];                              // L2 / R2 (dock pads)
endfunction
wire [15:0] joystick_1 = joy(k2), joystick_2 = joy(k3), joystick_3 = joy(k4);
wire [12:0] kb = 13'd0;
// no OSD on the Pocket (BAZFRAME standard: Display Modes and Controls only) and no spinner/analog-stick
// pad on this board family yet -- every upstream config/control reference below reads as 0 / disabled
wire [127:0] status = 128'd0;
wire [15:0] joystick_l_analog_0 = 16'd0, joystick_l_analog_1 = 16'd0;
wire [15:0] joystick_r_analog_0 = 16'd0, joystick_r_analog_1 = 16'd0;
wire  [7:0] joystick_rt_analog_0 = 8'd0;
wire  [8:0] spinner_0 = 9'd0;

// Pause: L toggles, cleared by reset; the Pocket menu also pauses
reg pause_t = 0, l_q = 0;
always @(posedge clk_sys) begin
    l_q <= k1[8];
    if (reset) pause_t <= 0;
    else if (k1[8] && !l_q) pause_t <= !pause_t;
end
reg no_pause = 1'b0;    // Vindicators and Xybots use L as a game button
assign pause_cpu = in_menu || (pause_t && !no_pause);
wire bhbl, bvbl;

// ---- from Arcade-Atari68K.sv, unchanged: game config ----
reg [7:0] game_var    = 8'd0;
reg [7:0] game_flags  = 8'h90;
reg [7:0] core_byte   = 8'd0;
reg [7:0] game_flags2 = 8'd0;
reg [255:0] game_cfg  = 256'd0;
reg [6:0] in_map[48];
reg [7:0] port_idle[6] = '{8'hFF,8'hFF,8'hFF,8'hFF,8'hFF,8'h00};
reg [7:0] port_dip[6]  = '{8'h80,8'h80,8'h80,8'h80,8'h80,8'h80};
wire [5:0] map_idx  = ioctl_addr[5:0] - 6'd16;
wire [2:0] idle_idx = ioctl_addr[2:0] - 3'd4;
wire [3:0] dip_idx4 = ioctl_addr[3:0] - 4'd10;
wire [2:0] dip_idx  = dip_idx4[2:0];

always @(posedge CLK_SYS) begin
    if (ioctl_wr && ioctl_index == 8'd1) begin
        if (ioctl_addr == 25'd0) game_var    <= ioctl_dout;
        if (ioctl_addr == 25'd1) game_flags  <= ioctl_dout;
        if (ioctl_addr == 25'd2) core_byte   <= ioctl_dout;
        if (ioctl_addr == 25'd3) game_flags2 <= ioctl_dout;
        if (ioctl_addr >= 25'd4  && ioctl_addr < 25'd10) port_idle[idle_idx] <= ioctl_dout;
        if (ioctl_addr >= 25'd10 && ioctl_addr < 25'd16) port_dip[dip_idx]   <= ioctl_dout;
        if (ioctl_addr >= 25'd16 && ioctl_addr < 25'd64) in_map[map_idx] <= ioctl_dout[6:0];
        if (ioctl_addr >= 25'd64 && ioctl_addr < 25'd96) game_cfg[{ioctl_addr[4:0], 3'b000} +: 8] <= ioctl_dout;
    end
end


wire [2:0] an_mode = game_cfg[194:192];   // System 1 input mode (unused on Food Fight; needed by the controls cut below)
// signals the controls block needs (MiSTer declares them outside the cut); vblank clocks every analog control
wire vblank = video_vblank;
wire osd_dl = game_var == 8'd8 || game_var == 8'd9;     // Bad Lands, Blasteroids dials
wire [7:0] paddle_0 = 8'd0;
wire [24:0] ps2_mouse = 25'd0;
reg twin = 1'b0;                                        // game uses P1 right stick (control id 40)
always @(posedge clk_sys) begin
    if (ioctl_wr && ioctl_index == 8'd1) begin
        if (ioctl_addr == 25'd0) twin <= 1'b0;
        else if (ioctl_addr >= 25'd16 && ioctl_addr < 25'd64 && ioctl_dout[6:0] == 7'd40) twin <= 1'b1;
    end
    no_pause <= twin || game_var == 8'd6;
end
reg [15:0] joystick_0;
always @* begin
    joystick_0 = joy(k1);
    if (twin) begin            // Vindicators: right tread X up / B down; buttons A, Y, R, L
        joystick_0[4] = k1[4]; joystick_0[5] = k1[7]; joystick_0[6] = k1[9]; joystick_0[7] = k1[8];
        joystick_0[10] = 1'b0; joystick_0[12] = k1[5] | k1[10]; joystick_0[13] = k1[6] | k1[11];
    end
    if (game_var == 8'd6) joystick_0[11] = k1[8];       // Xybots: L = twist left
end
// ---- from Arcade-Atari68K.sv: controls and port map ----
wire [3:0] dir1_raw = {joystick_0[3] | kb[0], joystick_0[2] | kb[1], joystick_0[1] | kb[2], joystick_0[0] | kb[3]};
wire [3:0] dir2_raw = joystick_1[3:0];
wire [3:0] dir1, dir2, dir3, dir4;

ctl_joy4way joy4way_1(.clk(CLK_SYS), .en(game_flags[0]), .in(dir1_raw), .out(dir1));
ctl_joy4way joy4way_2(.clk(CLK_SYS), .en(game_flags[0]), .in(dir2_raw), .out(dir2));
ctl_joy4way joy4way_3(.clk(CLK_SYS), .en(game_flags[0]), .in(joystick_2[3:0]), .out(dir3));
ctl_joy4way joy4way_4(.clk(CLK_SYS), .en(game_flags[0]), .in(joystick_3[3:0]), .out(dir4));

// Xybots (variant 6) only, the owner's layout (nonstandard, as the cabinet): A Fire, X Pause, Y Start 2P, L Twist Left,
// R Twist Right, B unused. The MRA keeps the positional defaults (A / B / X / Y = button slots 1-4, R = Start 2P slot,
// L = Pause slot); the remap is here. Both pads: L (bit 11) -> Twist Left (button 2, bit 5), R (bit 10) -> Twist Right
// (button 3, bit 6), Y (button 4 slot, bit 7) -> Start 2P (bit 10); B (bit 5) dropped. Pad 1's X (bit 6) = Pause.
wire xy_pad = game_var == 8'd6;
function automatic [15:0] xy_joy(input [15:0] j);
	xy_joy = {j[15:12], 1'b0, j[7], j[9:8], 1'b0, j[10], j[11], j[4:0]};
endfunction
wire [15:0] joy0_c = xy_pad ? xy_joy(joystick_0) : joystick_0;
wire [15:0] joy1_c = xy_pad ? xy_joy(joystick_1) : joystick_1;

wire m_pause = (xy_pad ? joystick_0[6] : joystick_0[11]) | kb[12];

// analog sticks for the boards ({P2 Y, P2 X, P1 Y, P1 X}, signed, left / up negative); a held direction (pad /
// keyboard, dir1 / dir2 = {U, D, L, R}) pins its axis to full scale
function automatic [7:0] stick_axis(input [7:0] an, input neg, input pos);
	stick_axis = neg ? 8'h80 : pos ? 8'h7F : an;
endfunction
wire [31:0] stick =
{
	stick_axis(joystick_l_analog_1[15:8], dir2[3], dir2[2]),
	stick_axis(joystick_l_analog_1[7:0],  dir2[1], dir2[0]),
	stick_axis(joystick_l_analog_0[15:8], dir1[3], dir1[2]),
	stick_axis(joystick_l_analog_0[7:0],  dir1[1], dir1[0])
};

// System 1 analog ports {IN3, IN2, IN1, IN0} by input mode (game_cfg byte 24): 1 = Marble Madness trackballs
// (IPT_TRACKBALL, sensitivity 30, key delta 30, X reversed; P1 = mouse + left stick + D-pad, P2 = left stick + D-pad;
// OSD Trackball Speed (16 steps, 0.125x-8x: bit 72 = ctl_dial_mame sens_fast) = osd_sens, Trackball X / Y = direction, XORed with the board's own reversed X);
wire       ms_ev;
wire [9:0] ms_dx, ms_dy;
/* verilator lint_off PINCONNECTEMPTY */
ctl_mouse mouse(.clk(CLK_SYS), .ps2_mouse(ps2_mouse), .ev(ms_ev), .dx(ms_dx), .dy(ms_dy), .btn());
/* verilator lint_on PINCONNECTEMPTY */
wire an_tick;
ctl_tick an_tk(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .period(18'd0), .tick(an_tick));
wire [7:0] tb_p1x, tb_p1y, tb_p2x, tb_p2y;
ctl_dial_mame tb1y(.clk(CLK_SYS), .reset(reset), .pause(pause_cpu), .frame(an_tick), .sens(8'd38), .keyd(8'd30),
                   .reverse(status[63]), .osd_sens(status[71:69]), .sens_fast(status[72]), .wheel(1'b0), .spinner(9'd0), .mouse_ev(ms_ev), .mouse_d(ms_dy[8:0]),
                   .stick(joystick_l_analog_0[15:8]), .paddle(8'd0), .use_paddle(1'b0), .dec(dir1[3]), .inc(dir1[2]),
                   .pos(tb_p1y));
ctl_dial_mame tb2y(.clk(CLK_SYS), .reset(reset), .pause(pause_cpu), .frame(an_tick), .sens(8'd38), .keyd(8'd30),
                   .reverse(status[63]), .osd_sens(status[71:69]), .sens_fast(status[72]), .wheel(1'b0), .spinner(9'd0), .mouse_ev(1'b0), .mouse_d(9'd0),
                   .stick(joystick_l_analog_1[15:8]), .paddle(8'd0), .use_paddle(1'b0), .dec(dir2[3]), .inc(dir2[2]),
                   .pos(tb_p2y));
// 3 = Road Runner Hall-effect stick (IPT_AD_STICK 0x10-0xF0, rest 0x80, key delta 10; IN0 = Y, IN1 = X reversed)
wire [7:0] ad_p1y, ad_p1x;
ctl_ad_stick ad1y(.clk(CLK_SYS), .reset(reset), .pause(pause_cpu), .tick(an_tick), .rest(8'h80), .lo(8'h10), .hi(8'hF0),
                  .keyd(8'd10), .stick(joystick_l_analog_0[15:8]), .inc(dir1[2]), .dec(dir1[3]), .val(ad_p1y));
ctl_ad_stick ad1x(.clk(CLK_SYS), .reset(reset), .pause(pause_cpu), .tick(an_tick), .rest(8'h80), .lo(8'h10), .hi(8'hF0),
                  .keyd(8'd10), .stick(8'd0 - joystick_l_analog_0[7:0]), .inc(dir1[1]), .dec(dir1[0]), .val(ad_p1x));
// 4 = Road Blasters: IN0 steering (IPT_AD_STICK_X 0x00-0x7F single scale, reversed: rest 0x40, right = 0x00), IN1
// pedal (IPT_PEDAL 0x00-0xFF: right analog trigger, left stick up, D-pad up or button 1, named "Gas" in the MRA;
// the larger analog level wins, a held button overrides). No brake on this board.
// OSD Steering Control: Stick / Wheel = ctl_ad_stick (left stick or wheel as an absolute position, D-pad, recentres);
// Spinner / Paddle / Mouse = ctl_paddle (paddle knob absolute, spinner and mouse X relative, stick / D-pad as a rate;
// the yoke holds where it is left). Steering Direction flips both paths; Steering Speed scales the ctl_paddle path.
wire [7:0] st_val, st_ad, st_pd, pd_acc;
wire       st_rev = status[68];
ctl_ad_stick st1(.clk(CLK_SYS), .reset(reset), .pause(pause_cpu), .tick(an_tick), .rest(8'h40), .lo(8'h00), .hi(8'h7F),
                 .keyd(8'd5), .stick(st_rev ? joystick_l_analog_0[7:0] : 8'd0 - joystick_l_analog_0[7:0]),
                 .inc(st_rev ? dir1[0] : dir1[1]), .dec(st_rev ? dir1[1] : dir1[0]), .val(st_ad));
ctl_paddle #(.PMIN(8'h00), .PMAX(8'h7F), .PCEN(8'h40), .PAUSE_MODE(1)) st2(.clk(CLK_SYS), .reset(reset),
                 .pause(pause_cpu), .tick(an_tick), .sensitivity(status[75:73]), .sens_fast(status[76]), .reverse(~st_rev), .paddle(paddle_0),
                 .spinner(spinner_0), .mouse_ev(ms_ev), .mouse_dx(ms_dx), .stick_x(joystick_l_analog_0[7:0]),
                 .left(dir1[1]), .right(dir1[0]), .pos(st_pd));
assign st_val = status[64] ? st_pd : st_ad;
/* verilator lint_off PINCONNECTEMPTY */
ctl_pedal #(.FULL(8'hFF), .RAMP(8'd64), .PAUSE_MODE(1)) pd1(.clk(CLK_SYS), .pause(pause_cpu), .tick(an_tick),
                 .accel_btn(dir1[3] | joystick_0[4] | kb[4]), .brake_btn(1'b0), .analog_en(1'b1), .axis(joystick_l_analog_0[15:8]),
                 .trig_en(1'b1), .accel_trig(joystick_rt_analog_0), .accel(pd_acc), .brake());
/* verilator lint_on PINCONNECTEMPTY */
// Bad Lands (variant 8: two steering wheels) and Blasteroids (variant 9: rotation dials DIAL0 / DIAL1) share one
// dial pair: both are IPT_DIAL free-running 8-bit counters, key delta 10, with the same sources (P1 = mouse X + spinner +
// left stick X + D-pad left / right, P2 = its left stick X + D-pad); only the dial sensitivity differs (Bad Lands 50 ->
// sens 64, Blasteroids 60). One game runs at a time, so each keeps exactly its own behaviour (shared to fit: the OSD
// Dial Speed made the scaling live in all four former instances). analog = {-, -, P2, P1}
wire [7:0] dl_p1, dl_p2;
wire [7:0] dl_sens = game_var == 8'd8 ? 8'd64 : 8'd60;
// X axes shared between Marble Madness's trackball (tb_p1x / tb_p2x: every game but Bad Lands / Blasteroids) and the Bad Lands / Blasteroids dials
// (dl_p1 / dl_p2): same sources (P1 = mouse X + stick X + D-pad left / right, P2 = stick X + D-pad); sensitivity, key
// delta, direction, OSD speed and the P1 spinner are chosen per game (one game runs at a time; shared to fit)
ctl_dial_mame ax1(.clk(CLK_SYS), .reset(reset), .pause(pause_cpu), .frame(an_tick), .sens(osd_dl ? dl_sens : 8'd38),
                  .keyd(osd_dl ? 8'd10 : 8'd30), .reverse(~osd_dl & ~status[62]),
                  .osd_sens(osd_dl ? status[79:77] : status[71:69]), .sens_fast(osd_dl ? status[80] : status[72]),
                  .wheel(1'b0), .spinner(osd_dl ? spinner_0 : 9'd0), .mouse_ev(ms_ev), .mouse_d(ms_dx[8:0]),
                  .stick(joystick_l_analog_0[7:0]), .paddle(8'd0), .use_paddle(1'b0), .dec(dir1[1]), .inc(dir1[0]),
                  .pos(tb_p1x));
ctl_dial_mame ax2(.clk(CLK_SYS), .reset(reset), .pause(pause_cpu), .frame(an_tick), .sens(osd_dl ? dl_sens : 8'd38),
                  .keyd(osd_dl ? 8'd10 : 8'd30), .reverse(~osd_dl & ~status[62]),
                  .osd_sens(osd_dl ? status[79:77] : status[71:69]), .sens_fast(osd_dl ? status[80] : status[72]),
                  .wheel(1'b0), .spinner(9'd0), .mouse_ev(1'b0), .mouse_d(9'd0),
                  .stick(joystick_l_analog_1[7:0]), .paddle(8'd0), .use_paddle(1'b0), .dec(dir2[1]), .inc(dir2[0]),
                  .pos(tb_p2x));
assign dl_p1 = tb_p1x;
assign dl_p2 = tb_p2x;
wire [31:0] analog  = game_var == 8'd8 ? {16'h0000, dl_p2, dl_p1}
                    : game_var == 8'd9 ? {16'h0000, dl_p2, dl_p1}
                    : an_mode == 3'd1 ? {tb_p2y, tb_p2x, tb_p1y, tb_p1x}
                    : an_mode == 3'd3 ? {16'h8080, ad_p1x, ad_p1y}
                    : an_mode == 3'd4 ? {16'h8080, pd_acc, st_val} : 32'h80808080;

wire coin1, coin2, coin3, coin4;
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp1(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
                           .coin_raw(joystick_0[8] | kb[8]), .coin(coin1));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp2(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
                           .coin_raw(joystick_1[8] | kb[9]), .coin(coin2));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp3(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
                           .coin_raw(joystick_2[8]), .coin(coin3));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp4(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
                           .coin_raw(joystick_3[8]), .coin(coin4));

wire rack_btn = joystick_0[14] | joystick_1[14];
wire rack_tog;
ctl_toggle rack_toggle(.clk(CLK_SYS), .clear(ioctl_download), .btn(rack_btn), .pause(pause_cpu), .q(rack_tog));

wire [3:0] rstick0, rstick1;
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_0(.stick(joystick_r_analog_0), .dir(rstick0));
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_1(.stick(joystick_r_analog_1), .dir(rstick1));

wire [35:0] ctl36;
ctl_ids ids(.joy0(joy0_c), .joy1(joy1_c), .kb(kb), .dir1(dir1), .dir2(dir2),
            .coin1(coin1), .coin2(coin2), .coin3(coin3), .ctl(ctl36));
wire [22:0] ctl34;
ctl_ids34 ids34(.joy2(joystick_2), .joy3(joystick_3), .dir3(dir3), .dir4(dir4), .coin4(coin4), .ctl(ctl34));
wire [127:0] ctl =
{
	41'd0,
	ctl34,
	14'd0,
	joystick_1[5]  | rstick1[1],
	joystick_1[4]  | rstick1[0],
	joystick_0[5]  | rstick0[1],
	joystick_0[4]  | rstick0[0],
	joystick_1[13] | rstick1[3],
	joystick_1[12] | rstick1[2],
	joystick_1[7]  | rstick1[1],
	joystick_1[6]  | rstick1[0],
	joystick_0[13] | rstick0[3],
	joystick_0[12] | rstick0[2],
	joystick_0[7]  | rstick0[1],
	joystick_0[6]  | rstick0[0],
	rack_tog,
	rack_btn,
	ctl36
};

reg [7:0] dip_sw[8] = '{8'hFF,8'hFF,8'hFF,8'hFF,8'h00,8'h00,8'h00,8'h00};
always @(posedge CLK_SYS) begin
	if (ioctl_wr && (ioctl_index == 8'd254) && !ioctl_addr[24:3])
		dip_sw[ioctl_addr[2:0]] <= ioctl_dout;
end

wire [47:0]  port_idle_flat, port_sel_flat, in_ports;
wire [63:0]  dip_bytes_flat;
wire [383:0] in_map_flat;
genvar gi;
generate
	for (gi = 0; gi < 6; gi = gi + 1) begin : g_port
		assign port_idle_flat[gi*8 +: 8] = port_idle[gi];
		assign port_sel_flat[gi*8 +: 8]  = port_dip[gi];
	end
	for (gi = 0; gi < 8; gi = gi + 1) begin : g_dip
		assign dip_bytes_flat[gi*8 +: 8] = dip_sw[gi];
	end
	for (gi = 0; gi < 48; gi = gi + 1) begin : g_map
		assign in_map_flat[gi*8 +: 8] = {1'b0, in_map[gi]};
	end
endgenerate
ctl_port_map #(.NP(6), .IDW(7), .BASE_MODE(1)) port_map
(
	.clk(CLK_SYS), .idle(port_idle_flat), .in_map(in_map_flat), .dips(32'd0), .port_sel(port_sel_flat),
	.dip_bytes(dip_bytes_flat), .dip_bit(144'd0), .ctl(ctl), .ovr_mask(48'd0), .ovr_val(48'd0), .ports(in_ports)
);



// ---- ROM in SDRAM (upstream ddr_rom unchanged, DDR3 replaced by ddram_sdram) ----
wire        row_req, row_rdy, byte_en, byte_rdy, ram_we, ram_wbusy;
wire [24:0] row_addr, byte_addr, ram_addr;
wire [63:0] row_q, ram_din;
wire  [7:0] byte_q, ram_be;
wire        r_rd, r_we, g_dout_ready;
wire [28:0] r_addr;
wire [63:0] r_din, g_dout;
wire  [7:0] r_be;
ddr_rom #(.ROW_INFL(8), .RAM_WR(1'b0)) rom (
    .clk(clk_sys), .ioctl_download(ioctl_download), .ioctl_wr0(1'b0), .ioctl_addr(25'd0), .ioctl_dout(8'd0), .ioctl_wait(),
    .row_req(row_req), .row_addr(row_addr), .row_q(row_q), .row_rdy(row_rdy),
    .byte_en(byte_en), .byte_addr(byte_addr), .byte_q(byte_q), .byte_rdy(byte_rdy),
    .ram_we(1'b0), .ram_addr(25'd0), .ram_din(64'd0), .ram_be(8'd0), .ram_wbusy(ram_wbusy),
    .sr_we(1'b0), .sr_addr(29'd0), .sr_din(64'd0), .sr_be(8'd0),
    .DDRAM_CLK(), .DDRAM_BUSY(g_busy || pk_we), .DDRAM_BURSTCNT(), .DDRAM_ADDR(r_addr), .DDRAM_DOUT(g_dout),
    .DDRAM_DOUT_READY(g_dout_ready), .DDRAM_RD(r_rd), .DDRAM_DIN(r_din), .DDRAM_BE(r_be), .DDRAM_WE(r_we)
);
ddram_sdram sdram (
    .clk(clk_sys), .init(!pll_locked), .busy(g_busy),
    .rd(r_rd && !pk_we), .we(pk_we || r_we),
    .addr(pk_we ? 29'h07800000 + {7'd0, pk_a} : r_addr), .din(pk_we ? pk_d : r_din), .be(pk_we ? 8'hFF : r_be),
    .dout(g_dout), .dout_ready(g_dout_ready), .ready(sdram_ready),
    .dram_a(dram_a), .dram_ba(dram_ba), .dram_dq(dram_dq), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n)
);

// ---- board (variant forced to Food Fight by the trimmed dispatcher; no save file: hiscore/NVRAM tied idle) ----
atari68k_dispatcher board (
    .clk(clk_sys), .reset(reset), .pause(pause_cpu),
    .variant(game_var), .core_byte(core_byte), .game_flags2(game_flags2), .game_cfg(game_cfg),
    .ce_pix(ce_pix), .in_ports(in_ports), .stick(stick), .analog(analog),
    .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr0(ioctl_wr & (ioctl_index == 8'd0)),
    .rom_req(row_req), .rom_addr(row_addr), .rom_q(row_q), .rom_rdy(row_rdy),
    .rom_b_en(byte_en), .rom_b_addr(byte_addr), .rom_b_q(byte_q), .rom_b_rdy(byte_rdy),
    .crt_flip(1'b0), .h_adj(4'd0), .v_adj(4'd0),
    .video_r(video_r), .video_g(video_g), .video_b(video_b), .video_hs(video_hs), .video_vs(video_vs),
    .video_hblank(video_hblank), .video_vblank(video_vblank),
    .audio_l(audio_l), .audio_r(audio_r),
    .ioctl_wr4(1'b0), .nv_addr(11'd0), .nv_q(),
    .hs_a(17'd0), .hs_d(8'd0), .hs_we(1'b0), .hs_q()
);
assign bhbl = video_hblank;
assign bvbl = video_vblank;
endmodule
