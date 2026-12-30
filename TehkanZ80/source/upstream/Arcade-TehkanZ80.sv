//============================================================================
//
//  TehkanZ80: arcade hardware for MiSTer
//  Copyright (C) 2026 Rodimus
//
//  Top level from the RodimusCoresMaster template (Konami82 / Pac-Man lineage, MikeJ / Sorgelig)
//
//  Permission is hereby granted, free of charge, to any person obtaining a
//  copy of this software and associated documentation files (the "Software"),
//  to deal in the Software without restriction, including without limitation
//  the rights to use, copy, modify, merge, publish, distribute, sublicense,
//  and/or sell copies of the Software, and to permit persons to whom the
//  Software is furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
//  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
//  DEALINGS IN THE SOFTWARE.
//
//============================================================================

module emu
(
    `include "sys/emu_ports.vh"
);

wire        CLK_SYS;
wire        locked;
wire [127:0] status;
wire  [1:0] buttons;
wire        forced_scandoubler;
wire [10:0] ps2_key;
wire        ioctl_download;
wire        ioctl_upload;
wire        ioctl_upload_req;
wire  [7:0] ioctl_din;
wire        ioctl_wr;
wire  [7:0] ioctl_index;
wire [26:0] ioctl_addr27;
wire [24:0] ioctl_addr = ioctl_addr27[24:0];
wire  [7:0] ioctl_dout;
wire [31:0] joystick_0;                       // [21:15] = player 1's operator slots (Service Mode ... Hopper Reset)
wire [15:0] joystick_1, joystick_2, joystick_3;
wire [15:0] joystick_r_analog_0, joystick_r_analog_1, joystick_r_analog_2, joystick_r_analog_3;
wire [15:0] joystick_l_analog_0, joystick_l_analog_1;
wire [24:0] ps2_mouse;
wire [21:0] gamma_bus;
wire        direct_video;
wire        video_rotated;
wire        pause_cpu;
wire        hblank, vblank;

assign ADC_BUS  = 'Z;
assign {UART_RTS, UART_TXD, UART_DTR} = 0;
assign {SD_SCK, SD_MOSI, SD_CS} = 'Z;
assign {SDRAM_DQ, SDRAM_A, SDRAM_BA, SDRAM_CLK, SDRAM_CKE, SDRAM_DQML, SDRAM_DQMH, SDRAM_nWE, SDRAM_nCAS, SDRAM_nRAS, SDRAM_nCS} = 'Z;

assign VGA_F1 = 0;
assign VGA_SCALER = 0;
assign VGA_DISABLE = 0;
assign FB_FORCE_BLANK = 0;
assign HDMI_FREEZE = 0;
assign HDMI_BLACKOUT = 0;
assign HDMI_BOB_DEINT = 0;

wire signed [15:0] audio_l, audio_r;
assign AUDIO_L = pause_cpu ? 16'd0 : audio_l;
assign AUDIO_R = pause_cpu ? 16'd0 : audio_r;
assign AUDIO_S = 1;
assign AUDIO_MIX = 0;

assign LED_DISK  = 0;
assign LED_POWER = 0;
assign LED_USER  = ioctl_download;
assign BUTTONS = 0;

reg [7:0] game_var    = 8'd0;
reg [7:0] game_flags  = 8'h90;
reg [7:0] core_byte   = 8'd0;
reg [7:0] game_flags2 = 8'd0;
localparam int    NP     = 8;                  // input port slots: 6, or 8 with tools/gen_mra.py PORT_SLOTS = 8
localparam [24:0] DIP_AT = 25'd4 + NP[24:0];   // game-ID block: idle bytes at 4, then DIP selects, input map, core bytes
localparam [24:0] MAP_AT = DIP_AT + NP[24:0];
localparam [24:0] CFG_AT = MAP_AT + {NP[21:0], 3'b000};
reg [6:0] in_map[NP*8];
reg [7:0] port_idle[8] = '{8'hFF,8'hFF,8'hFF,8'hFF,8'hFF,8'h00,8'hFF,8'hFF};
reg [7:0] port_dip[8]  = '{8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80};
wire [5:0] map_idx  = ioctl_addr[5:0] - MAP_AT[5:0];
wire [2:0] idle_idx = ioctl_addr[2:0] - 3'd4;
wire [2:0] dip_idx  = ioctl_addr[2:0] - DIP_AT[2:0];

always @(posedge CLK_SYS) begin
    if (ioctl_wr && ioctl_index == 8'd1) begin
        if (ioctl_addr == 25'd0) game_var    <= ioctl_dout;
        if (ioctl_addr == 25'd1) game_flags  <= ioctl_dout;
        if (ioctl_addr == 25'd2) core_byte   <= ioctl_dout;
        if (ioctl_addr == 25'd3) game_flags2 <= ioctl_dout;
        if (ioctl_addr >= 25'd4  && ioctl_addr < DIP_AT) port_idle[idle_idx] <= ioctl_dout;
        if (ioctl_addr >= DIP_AT && ioctl_addr < MAP_AT) port_dip[dip_idx]   <= ioctl_dout;
        if (ioctl_addr >= MAP_AT && ioctl_addr < CFG_AT) in_map[map_idx] <= ioctl_dout[6:0];
    end
end

wire game_vert = game_flags[4];
wire tb_game   = game_var == 8'd4;          // tehkanwc board: two trackballs
wire nv_game   = game_var == 8'd11;         // Lovely Cards board: battery RAM saved as NVRAM, no hiscore
wire [15:0] hs_address, hs_addr_hi;
wire  [7:0] hs_data_in, hs_din_hi;
wire        hs_we_hi, hs_upreq, nv_upreq, nv_pause;
wire  [7:0] hs_din, nv_din;
wire [10:0] nv_address;
wire  [7:0] hs_data_out;
wire        hs_write_enable;
wire        hs_access_read;
wire        hs_access_write;
wire        hs_pause;
wire        hs_configured;
wire turned    = game_vert ^ status[12];

wire [1:0] ar = status[9:8];

wire        art_fb;
wire        art_wait, art_avail;
wire        rom_wait;
wire [11:0] art_cw, art_ch;
assign VIDEO_ARX = (!ar) ? (art_fb ? art_cw : turned ? 12'd3 : 12'd4) : (ar - 1'd1);
assign VIDEO_ARY = (!ar) ? (art_fb ? art_ch : turned ? 12'd4 : 12'd3) : 12'd0;

`include "build_id.v"
localparam CONF_STR = {
	"TEHKANZ80;;",
	"P1,Video Options;",
	"P1O89,Aspect Ratio,Original,Full screen,[ARC1],[ARC2];",
	"H4P1OC,Orientation,Vert,Horz;",
	"H5P1OC,Orientation,Horz,Vert;",
	"P1OM,Flip Screen,Off,On;",
	"P1O[40:37],H Position (CRT),0,+1,+2,+3,+4,+5,+6,+7,-8,-7,-6,-5,-4,-3,-2,-1;",
	"P1O[44:41],V Position (CRT),0,+1,+2,+3,+4,+5,+6,+7,-8,-7,-6,-5,-4,-3,-2,-1;",
	"P1OGI,Scandoubler Fx,None,HQ2x,CRT 25%,CRT 50%,CRT 75%;",
	"-;",
	"H1P2,Game Options;",
	"H6P2O[62:59],Trackball Speed,1.0x,0.75x,0.5x,0.25x,0.125x,1.25x,1.5x,2.0x,2.5x,3.0x,3.5x,4.0x,5.0x,6.0x,7.0x,8.0x;",
	"H6P2O[63],SNAC Trackball,Off,On;",
	"H3P2-,Artwork (MAME layout views);",
	"H3P2O[52:49],View,Off,View 1,View 2,View 3,View 4,View 5,View 6,View 7,View 8,View 9,View 10,View 11,View 12,View 13,View 14,View 15;",
	"H3P2O[53],Backdrop,On,Off;",
	"H3P2O[54],Overlay,On,Off;",
	"H3P2O[55],Bezel,On,Off;",
	"H3P2O[58],Control Panel,On,Off;",
	"H3P2O[56],Side Art,On,Off;",
	"H3P2O[57],Zoom to Screen,Off,On;",
	"H1-;",
	"P3,Pause Options;",
	"P3OJ,Pause when OSD is open,On,Off;",
	"P3OK,Dim video after 10s,On,Off;",
	"-;",
	"P4,High Score Options;",
	"P4OL,Autosave Hiscores,Off,On;",
	"-;",
	"DIP;",
	"-;",
	"R0,Reset;",
	"J1,Button 1,Button 2,Button 3,Button 4,Coin,Start 1P,Start 2P,Pause,Button 5,Button 6,Rack Test,Service Mode,Service,Reset All,Clear Stats,Remove Credit,Call Attendant,Hopper Reset;",
	"jn,A,B,X,Y,Select,Start,R,L;",
	"V,v",`BUILD_DATE
};

hps_io #(.CONF_STR(CONF_STR)) hps_io
(
	.clk_sys(CLK_SYS),
	.HPS_BUS(HPS_BUS),
	.EXT_BUS(),
	.gamma_bus(gamma_bus),
	.direct_video(direct_video),
	.video_rotated(video_rotated),

	.forced_scandoubler(forced_scandoubler),

	.buttons(buttons),
	.status(status),
	.status_menumask({~tb_game, game_vert, ~game_vert, ~art_avail, 1'b1, ~art_avail & ~tb_game, direct_video}),

	.ioctl_download(ioctl_download),
	.ioctl_upload(ioctl_upload),
	.ioctl_upload_req(ioctl_upload_req),
	.ioctl_wr(ioctl_wr),
	.ioctl_addr(ioctl_addr27),
	.ioctl_dout(ioctl_dout),
	.ioctl_din(ioctl_din),
	.ioctl_index(ioctl_index),
	.ioctl_wait(art_wait | rom_wait),

	.joystick_0(joystick_0),
	.joystick_1(joystick_1),
	.joystick_2(joystick_2),
	.joystick_3(joystick_3),
	.joystick_r_analog_0(joystick_r_analog_0),
	.joystick_r_analog_1(joystick_r_analog_1),
	.joystick_r_analog_2(joystick_r_analog_2),
	.joystick_r_analog_3(joystick_r_analog_3),
	.joystick_l_analog_0(joystick_l_analog_0),
	.joystick_l_analog_1(joystick_l_analog_1),
	.ps2_key(ps2_key),
	.ps2_mouse(ps2_mouse)
);

// Core clock per board crystal: pll_switch reprograms the PLL after an MRA load (game-ID byte 3 bits 1-0 = set).
// set 0 48.384 MHz (12.096 MHz boards), 1 48.000, 2 40.000, 3 36.864; the PLL is compiled at set 0.
wire [63:0] reconfig_to_pll, reconfig_from_pll;
wire        cfg_waitrequest, cfg_write, pll_hold;
wire  [5:0] cfg_address;
wire [31:0] cfg_data;

pll pll
(
	.refclk(CLK_50M),
	.rst(0),
	.outclk_0(CLK_SYS),
	.reconfig_to_pll(reconfig_to_pll),
	.reconfig_from_pll(reconfig_from_pll),
	.locked(locked)
);

pll_cfg pll_cfg
(
	.mgmt_clk(CLK_50M),
	.mgmt_reset(1'b0),
	.mgmt_waitrequest(cfg_waitrequest),
	.mgmt_read(1'b0),
	.mgmt_readdata(),
	.mgmt_write(cfg_write),
	.mgmt_address(cfg_address),
	.mgmt_writedata(cfg_data),
	.reconfig_to_pll(reconfig_to_pll),
	.reconfig_from_pll(reconfig_from_pll)
);

pll_switch #(
	.M_REG({32'h00000404, 32'h00000404, 32'h00000404, 32'h00000404}),
	.C_REG({32'h00020605, 32'h00000505, 32'h00020504, 32'h00020504}),
	.K_REG({32'h1C2E33EF, 32'h00000001, 32'hA3D70A3D, 32'hB588E368})
) pll_switch
(
	.clk(CLK_50M),
	.sel_in(game_flags2[1:0]),
	.busy_in(ioctl_download | status[0]),
	.locked_in(locked),
	.hold(pll_hold),
	.mgmt_write(cfg_write),
	.mgmt_address(cfg_address),
	.mgmt_writedata(cfg_data),
	.mgmt_waitrequest(cfg_waitrequest)
);

wire reset = RESET | status[0] | buttons[1] | ioctl_download | ~locked | pll_hold;

wire [12:0] kb;
/* verilator lint_off PINCONNECTEMPTY */
ctl_keyboard keyboard(.clk(CLK_SYS), .ps2_key(ps2_key), .pause(pause_cpu), .kb(kb), .kbx());
/* verilator lint_on PINCONNECTEMPTY */

wire [3:0] dir1_raw = {joystick_0[3] | kb[0], joystick_0[2] | kb[1], joystick_0[1] | kb[2], joystick_0[0] | kb[3]};
wire [3:0] dir2_raw = joystick_1[3:0];
wire [3:0] dir1, dir2, dir3, dir4;

ctl_joy4way joy4way_1(.clk(CLK_SYS), .en(game_flags[0]), .in(dir1_raw), .out(dir1));
ctl_joy4way joy4way_2(.clk(CLK_SYS), .en(game_flags[0]), .in(dir2_raw), .out(dir2));
ctl_joy4way joy4way_3(.clk(CLK_SYS), .en(game_flags[0]), .in(joystick_2[3:0]), .out(dir3));
ctl_joy4way joy4way_4(.clk(CLK_SYS), .en(game_flags[0]), .in(joystick_3[3:0]), .out(dir4));

wire m_pause = joystick_0[11] | kb[12];

// Tehkan World Cup board trackballs (IPT_TRACKBALL, 1 count per mouse count): left stick / D-pad (rate), mouse
// (player 1), SNAC trackball (player 1, USER_IN 2-5 quadrature, 0 = button, 1 = coin)
wire snac_en = status[63] & tb_game;
assign USER_OUT = snac_en ? 7'b0111111 : 7'b1111111;
reg  [1:0] user_s1 = 2'b11, user_s = 2'b11;
always @(posedge CLK_SYS) begin user_s1 <= USER_IN[1:0]; user_s <= user_s1; end
wire snac_fire = snac_en & ~user_s[0];
wire snac_coin = snac_en & ~user_s[1];

wire       tb_mouse_ev;
wire [9:0] tb_mouse_dx, tb_mouse_dy;
/* verilator lint_off UNUSED */
wire [2:0] tb_mouse_btn;
/* verilator lint_on UNUSED */
ctl_mouse tb_mouse(.clk(CLK_SYS), .ps2_mouse(ps2_mouse), .ev(tb_mouse_ev), .dx(tb_mouse_dx), .dy(tb_mouse_dy), .btn(tb_mouse_btn));
wire tb_tick;
ctl_tick #(.MODE(0)) tb_frame(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .period(18'd0), .tick(tb_tick));
wire q_h_ce, q_h_dir, q_v_ce, q_v_dir;
ctl_quad_decoder tb_quad_h(.clk(CLK_SYS), .a(USER_IN[4]), .b(USER_IN[5]), .ce(q_h_ce), .dir(q_h_dir));
ctl_quad_decoder tb_quad_v(.clk(CLK_SYS), .a(USER_IN[2]), .b(USER_IN[3]), .ce(q_v_ce), .dir(q_v_dir));
wire [7:0] tb1x, tb1y, tb2x, tb2y;
/* verilator lint_off UNUSED */
wire [1:0] tb1_dir, tb2_dir;
/* verilator lint_on UNUSED */
ctl_trackball #(.CW(12), .OUT_W(8), .MOUSE_SH(0), .SPIN_SH(0), .STICK_RSH(2), .DPAD_STEP(24), .DZ(12), .LIVE_ANY(0)) tb_p1
(
	.clk(CLK_SYS), .reset(1'b0), .pause(pause_cpu), .rev(2'b00), .unit_sh(2'd0), .base_sh(4'd0),
	.speed(2'd0), .osd_sens(status[61:59]), .sens_fast(status[62]),
	.mouse_ev(tb_mouse_ev & tb_game), .mouse_dx(tb_mouse_dx), .mouse_dy(tb_mouse_dy), .spinner(9'd0),
	.quad_ce({q_v_ce & snac_en, q_h_ce & snac_en}), .quad_dir({q_v_dir, q_h_dir}),
	.tick(tb_tick), .stick_en(tb_game), .stick(joystick_l_analog_0), .dpad(dir1_raw),
	.x(tb1x), .y(tb1y), .dir(tb1_dir)
);
ctl_trackball #(.CW(12), .OUT_W(8), .MOUSE_SH(0), .SPIN_SH(0), .STICK_RSH(2), .DPAD_STEP(24), .DZ(12), .LIVE_ANY(0)) tb_p2
(
	.clk(CLK_SYS), .reset(1'b0), .pause(pause_cpu), .rev(2'b00), .unit_sh(2'd0), .base_sh(4'd0),
	.speed(2'd0), .osd_sens(status[61:59]), .sens_fast(status[62]),
	.mouse_ev(1'b0), .mouse_dx(10'd0), .mouse_dy(10'd0), .spinner(9'd0),
	.quad_ce(2'b00), .quad_dir(2'b00),
	.tick(tb_tick), .stick_en(tb_game), .stick(joystick_l_analog_1), .dpad(dir2_raw),
	.x(tb2x), .y(tb2y), .dir(tb2_dir)
);

wire coin1, coin2, coin3, coin4;
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp1(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
                           .coin_raw(joystick_0[8] | kb[8] | snac_coin), .coin(coin1));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp2(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
                           .coin_raw(joystick_1[8] | kb[9]), .coin(coin2));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp3(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
                           .coin_raw(joystick_2[8]), .coin(coin3));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp4(.clk(CLK_SYS), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
                           .coin_raw(joystick_3[8]), .coin(coin4));

wire rack_btn = joystick_0[14] | joystick_1[14];
wire rack_tog;
ctl_toggle rack_toggle(.clk(CLK_SYS), .clear(ioctl_download), .btn(rack_btn), .pause(pause_cpu), .q(rack_tog));

wire [3:0] rstick0, rstick1, rstick2, rstick3;
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_0(.stick(joystick_r_analog_0), .dir(rstick0));
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_1(.stick(joystick_r_analog_1), .dir(rstick1));
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_2(.stick(joystick_r_analog_2), .dir(rstick2));
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_3(.stick(joystick_r_analog_3), .dir(rstick3));

// Pinball Action (variant 7): pad A / B swapped (A = Right Flipper, B = Left Flipper). Tehkan World Cup board: the mouse
// left button and the SNAC trackball button are player 1's button 1 too. Lovely Cards board (no start input): Start
// 1P is button 1 (Deal / Double) too.
wire        ab_swap = game_var == 8'd7;
wire        tb_fire = tb_game & (ps2_mouse[0] | snac_fire);
wire        lv_deal = nv_game & (joystick_0[9] | kb[6]);
wire [15:0] joy0_ab = (ab_swap ? {joystick_0[15:6], joystick_0[4], joystick_0[5], joystick_0[3:0]} : joystick_0[15:0]) |
                      {11'd0, tb_fire | lv_deal, 4'd0};
wire [15:0] joy1_ab = ab_swap ? {joystick_1[15:6], joystick_1[4], joystick_1[5], joystick_1[3:0]} : joystick_1;
// Operator inputs (unmapped pad slots 11-17, named per set in the MRA, no pad default): Service Mode = id 22 (also
// the keyboard service key), Service = id 50 (also the keyboard service key, as when it shared id 22), Reset All /
// Memory Reset = 51, Clear Stats = 52, Call Attendant = 53, Hopper Reset = 54, Remove Credit (Lovely Poker's operator
// key) = 55.
wire [6:0] op_pad = joystick_0[21:15];
wire [35:0] ctl36;
ctl_ids ids(.joy0(joy0_ab), .joy1(joy1_ab), .kb(kb), .dir1(dir1), .dir2(dir2),
            .coin1(coin1), .coin2(coin2), .coin3(coin3), .ctl(ctl36));
wire [22:0] ctl34;
ctl_ids34 ids34(.joy2(joystick_2), .joy3(joystick_3), .dir3(dir3), .dir4(dir4), .coin4(coin4), .ctl(ctl34));
wire [7:0] ctlrs34;
ctl_rstick34 rstick34(.joy2(joystick_2), .joy3(joystick_3), .rdir3(rstick2), .rdir4(rstick3), .ctl(ctlrs34));
wire [127:0] ctl =
{
	33'd0,
	ctlrs34,
	ctl34,
	8'd0,                           // 63-56
	op_pad[4],                      // 55 Remove Credit (lvpoker)
	op_pad[6],                      // 54 Hopper Reset
	op_pad[5],                      // 53 Call Attendant
	op_pad[3],                      // 52 Clear Stats
	op_pad[2],                      // 51 Reset All / Memory Reset
	op_pad[1] | kb[10],             // 50 Service (SERVICE1)
	joy1_ab[5]    | rstick1[1],
	joy1_ab[4]    | rstick1[0],
	joy0_ab[5]    | rstick0[1],
	joy0_ab[4]    | rstick0[0],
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
	ctl36[35:23],
	ctl36[22] | op_pad[0],          // 22 Service Mode
	ctl36[21:0]
};

reg [7:0] dip_sw[8] = '{8'hFF,8'hFF,8'hFF,8'hFF,8'h00,8'h00,8'h00,8'h00};
always @(posedge CLK_SYS) begin
	if (ioctl_wr && (ioctl_index == 8'd254) && !ioctl_addr[24:3])
		dip_sw[ioctl_addr[2:0]] <= ioctl_dout;
end

wire [NP*8-1:0]  port_idle_flat, port_sel_flat, in_ports;
wire [63:0]      dip_bytes_flat;
wire [NP*64-1:0] in_map_flat;
genvar gi;
generate
	for (gi = 0; gi < NP; gi = gi + 1) begin : g_port
		assign port_idle_flat[gi*8 +: 8] = port_idle[gi];
		assign port_sel_flat[gi*8 +: 8]  = port_dip[gi];
	end
	for (gi = 0; gi < 8; gi = gi + 1) begin : g_dip
		assign dip_bytes_flat[gi*8 +: 8] = dip_sw[gi];
	end
	for (gi = 0; gi < NP*8; gi = gi + 1) begin : g_map
		assign in_map_flat[gi*8 +: 8] = {1'b0, in_map[gi]};
	end
endgenerate
ctl_port_map #(.NP(NP), .IDW(7), .BASE_MODE(1)) port_map
(
	.clk(CLK_SYS), .idle(port_idle_flat), .in_map(in_map_flat), .dips(32'd0), .port_sel(port_sel_flat),
	.dip_bytes(dip_bytes_flat), .dip_bit({NP*24{1'b0}}), .ctl(ctl), .ovr_mask({NP*8{1'b0}}), .ovr_val({NP*8{1'b0}}),
	.ports(in_ports)
);

wire [23:0] rgb_out;
pause #(8,8,8,48) pause
(
	.*,
	.clk_sys(CLK_SYS),
	.user_button(m_pause),
	.pause_request(hs_pause | nv_pause),
	.options(~status[20:19])
);

wire hs, vs;
wire [7:0] r, g, b;
wire ce_pix;
wire        bd_hs, bd_vs, bd_hbl, bd_vbl;
wire  [7:0] bd_r, bd_g, bd_b;

wire        art_run, art_ddr;
wire [31:0] art_fb_base;
wire  [7:0] art_burstcnt, art_be;
wire [28:0] art_addr;
wire [63:0] art_din;
wire        art_rd, art_we, art_clk;
wire        art_busy, art_dout_ready;
wire [63:0] art_dout;
artwork #(.IDX(8'd5)) artwork
(
	.clk(CLK_SYS),
	.sel(status[52:49]), .layer_off({status[58], status[55:53]}), .side_off(status[56]), .zoom(status[57]),
	.crt_flip(status[22]), .hdmi_flip(1'b0), .turn(status[12]), .avail(art_avail),
	.hdmi_w(HDMI_WIDTH), .hdmi_h(HDMI_HEIGHT),
	.ioctl_download(ioctl_download), .ioctl_index(ioctl_index), .ioctl_wr(ioctl_wr),
	.ioctl_addr(ioctl_addr27), .ioctl_dout(ioctl_dout), .ioctl_wait(art_wait),
	.ce_pix(ce_pix),
	.hs_in(bd_hs), .vs_in(bd_vs), .hblank_in(bd_hbl), .vblank_in(bd_vbl), .rgb_in({bd_r, bd_g, bd_b}),
	.hs_out(hs), .vs_out(vs), .hblank_out(hblank), .vblank_out(vblank), .rgb_out({r, g, b}),
	.running(art_run), .ddr_owner(art_ddr), .canvas_w(art_cw), .canvas_h(art_ch),
	.fb_base(art_fb_base), .fb_vbl(FB_VBL),
	.DDRAM_CLK(art_clk), .DDRAM_BUSY(art_busy), .DDRAM_BURSTCNT(art_burstcnt), .DDRAM_ADDR(art_addr),
	.DDRAM_DOUT(art_dout), .DDRAM_DOUT_READY(art_dout_ready), .DDRAM_RD(art_rd),
	.DDRAM_DIN(art_din), .DDRAM_BE(art_be), .DDRAM_WE(art_we)
);
assign art_fb = art_run & ~direct_video;

wire rotate_ccw = ~game_flags[7];
wire no_rotate  = ~turned | direct_video;
wire flip       = 1'b0;
wire        sr_fb_en, sr_clk, sr_rd, sr_we;
wire  [4:0] sr_fb_format;
wire [11:0] sr_fb_w, sr_fb_h;
wire [31:0] sr_fb_base;
wire [13:0] sr_fb_stride;
wire  [7:0] sr_burstcnt, sr_be;
wire [28:0] sr_addr;
wire [63:0] sr_din;
screen_rotate screen_rotate
(
	.*,
	.FB_EN(sr_fb_en), .FB_FORMAT(sr_fb_format), .FB_WIDTH(sr_fb_w), .FB_HEIGHT(sr_fb_h),
	.FB_BASE(sr_fb_base), .FB_STRIDE(sr_fb_stride),
	.DDRAM_CLK(sr_clk), .DDRAM_BURSTCNT(sr_burstcnt), .DDRAM_ADDR(sr_addr), .DDRAM_DIN(sr_din),
	.DDRAM_BE(sr_be), .DDRAM_WE(sr_we), .DDRAM_RD(sr_rd)
);

assign FB_EN     = art_fb | sr_fb_en;
assign FB_FORMAT = art_fb ? 5'b00110  : sr_fb_format;
assign FB_WIDTH  = art_fb ? art_cw    : sr_fb_w;
assign FB_HEIGHT = art_fb ? art_ch    : sr_fb_h;
assign FB_BASE   = art_fb ? art_fb_base : sr_fb_base;
assign FB_STRIDE = art_fb ? 14'd8192  : sr_fb_stride;
// DDR3 port. ROM_DDR = 0: screen_rotate and the artwork share it (the artwork owns it while art_ddr).
// ROM_DDR = 1 (gen_mra ROM_OFFCHIP regions): ddr_rom mirrors every index-0 byte into DDR3 and the boards read it through
// the dispatcher's ddr_row_* (graphics rows, ROW_INFL reads in flight) / ddr_byte_* (samples) ports; ddr_arb shares
// the port between screen_rotate (S), ddr_rom (G) and the artwork (A). SAME_CLK: the port runs on CLK_SYS.
localparam bit ROM_DDR  = 1'b1;
localparam int ROW_INFL = 8;
wire        ddr_row_req, ddr_row_rdy, ddr_byte_en, ddr_byte_rdy;
wire [24:0] ddr_row_addr, ddr_byte_addr;
wire [63:0] ddr_row_q;
wire  [7:0] ddr_byte_q;
assign DDRAM_CLK = CLK_SYS;
generate if (ROM_DDR) begin : g_rom_ddr
	wire        g_rd, g_we, g_busy, g_dout_ready;
	wire [28:0] g_addr;
	wire [63:0] g_din, g_dout;
	wire  [7:0] g_be;
	ddr_rom #(.ROW_INFL(ROW_INFL)) ddr_rom
	(
		.clk(CLK_SYS),
		.ioctl_download(ioctl_download),
		.ioctl_wr0(ioctl_wr & (ioctl_index == 8'd0)),
		.ioctl_addr(ioctl_addr),
		.ioctl_dout(ioctl_dout),
		.ioctl_wait(rom_wait),
		.row_req(ddr_row_req), .row_addr(ddr_row_addr), .row_q(ddr_row_q), .row_rdy(ddr_row_rdy),
		.byte_en(ddr_byte_en), .byte_addr(ddr_byte_addr), .byte_q(ddr_byte_q), .byte_rdy(ddr_byte_rdy),
		.ram_we(1'b0), .ram_addr(25'd0), .ram_din(64'd0), .ram_be(8'd0), .ram_wbusy(),
		.sr_we(1'b0), .sr_addr(29'd0), .sr_din(64'd0), .sr_be(8'd0),
		.DDRAM_CLK(), .DDRAM_BUSY(g_busy), .DDRAM_BURSTCNT(), .DDRAM_ADDR(g_addr), .DDRAM_DOUT(g_dout),
		.DDRAM_DOUT_READY(g_dout_ready), .DDRAM_RD(g_rd), .DDRAM_DIN(g_din), .DDRAM_BE(g_be), .DDRAM_WE(g_we)
	);
	ddr_arb #(.SAME_CLK(1'b1), .G_INFL(ROW_INFL)) ddr_arb
	(
		.clk(CLK_SYS),
		.clk_sys(CLK_SYS),
		.sr_we(sr_we), .sr_addr(sr_addr), .sr_din(sr_din), .sr_be(sr_be),
		.g_rd(g_rd), .g_we(g_we), .g_addr(g_addr), .g_din(g_din), .g_be(g_be),
		.g_busy(g_busy), .g_dout(g_dout), .g_dout_ready(g_dout_ready),
		.a_rd(art_rd), .a_we(art_we), .a_burstcnt(art_burstcnt), .a_addr(art_addr), .a_din(art_din), .a_be(art_be),
		.a_busy(art_busy), .a_dout(art_dout), .a_dout_ready(art_dout_ready),
		.DDRAM_CLK(), .DDRAM_BUSY(DDRAM_BUSY), .DDRAM_BURSTCNT(DDRAM_BURSTCNT), .DDRAM_ADDR(DDRAM_ADDR),
		.DDRAM_DOUT(DDRAM_DOUT), .DDRAM_DOUT_READY(DDRAM_DOUT_READY), .DDRAM_RD(DDRAM_RD), .DDRAM_DIN(DDRAM_DIN),
		.DDRAM_BE(DDRAM_BE), .DDRAM_WE(DDRAM_WE)
	);
end else begin : g_no_rom_ddr
	assign rom_wait       = 1'b0;
	assign ddr_row_q      = 64'd0;
	assign ddr_row_rdy    = 1'b0;
	assign ddr_byte_q     = 8'd0;
	assign ddr_byte_rdy   = 1'b0;
	assign art_busy       = DDRAM_BUSY;
	assign art_dout       = DDRAM_DOUT;
	assign art_dout_ready = DDRAM_DOUT_READY;
	assign DDRAM_BURSTCNT = art_ddr ? art_burstcnt : sr_burstcnt;
	assign DDRAM_ADDR     = art_ddr ? art_addr : sr_addr;
	assign DDRAM_DIN      = art_ddr ? art_din : sr_din;
	assign DDRAM_BE       = art_ddr ? art_be : sr_be;
	assign DDRAM_WE       = art_ddr ? art_we : sr_we;
	assign DDRAM_RD       = art_ddr ? art_rd : sr_rd;
end endgenerate

arcade_video #(256,24) arcade_video
(
	.*,

	.clk_video(CLK_SYS),

	.RGB_in(rgb_out),
	.HBlank(hblank),
	.VBlank(vblank),
	.HSync(hs),
	.VSync(vs),

	.fx(status[18:16])
);

tehkanz80_dispatcher #(.CFG_AT(CFG_AT)) board
(
	.clk(CLK_SYS),
	.reset(reset),
	.pause(pause_cpu),
	.variant(game_var),
	.core_byte(core_byte),
	.game_flags2(game_flags2),
	.ce_pix(ce_pix),

	.in_ports(in_ports),
	.trk({tb2y, tb2x, tb1y, tb1x}),

	.ioctl_addr(ioctl_addr),
	.ioctl_dout(ioctl_dout),
	.ioctl_wr0(ioctl_wr & (ioctl_index == 8'd0)),
	.ioctl_wr1(ioctl_wr & (ioctl_index == 8'd1)),

	.ddr_row_req(ddr_row_req), .ddr_row_addr(ddr_row_addr), .ddr_row_q(ddr_row_q), .ddr_row_rdy(ddr_row_rdy),
	.ddr_byte_en(ddr_byte_en), .ddr_byte_addr(ddr_byte_addr), .ddr_byte_q(ddr_byte_q), .ddr_byte_rdy(ddr_byte_rdy),

	.crt_flip(status[22]),
	.h_adj(status[40:37]),
	.v_adj(status[44:41]),

	.video_r(bd_r),
	.video_g(bd_g),
	.video_b(bd_b),
	.video_hs(bd_hs),
	.video_vs(bd_vs),
	.video_hblank(bd_hbl),
	.video_vblank(bd_vbl),

	.audio_l(audio_l),
	.audio_r(audio_r),

	.hs_address(hs_address),
	.hs_data_in(hs_data_in),
	.hs_data_out(hs_data_out),
	.hs_write(hs_write_enable)
);

hiscore #(
	.HS_ADDRESSWIDTH(16),
	.CFG_ADDRESSWIDTH(4),
	.CFG_LENGTHWIDTH(2)
) hi (
	.*,
	.clk(CLK_SYS),
	.paused(pause_cpu),
	.autosave(status[21]),
	.ioctl_upload_req(hs_upreq),
	.ioctl_wr(ioctl_wr & ~nv_game),
	.ram_address(hs_addr_hi),
	.data_from_ram(hs_data_out),
	.data_to_ram(hs_din_hi),
	.data_from_hps(ioctl_dout),
	.data_to_hps(hs_din),
	.ram_write(hs_we_hi),
	.ram_intent_read(hs_access_read),
	.ram_intent_write(hs_access_write),
	.pause_cpu(hs_pause),
	.configured(hs_configured)
);

// Board NVRAM (Lovely Cards board, variant 11: 6000-67ff battery RAM = RAM block 0) saved as the MRA's index-4 .nvm
// instead of a hiscore: the index-4 download is written into the block through the hiscore RAM port, nvram.v reads it
// back when the OSD opens and uploads it if it changed (Autosave). With no saved file the block holds FF, filled
// during the ROM download. CONFIGINDEX 252 (never sent): index 3 is the hiscore config.
reg  [11:0] nv_fill = 12'd0;
always @(posedge CLK_SYS) begin
	if (!(ioctl_download && ioctl_index == 8'd0 && nv_game)) nv_fill <= 12'd0;
	else if (!nv_fill[11]) nv_fill <= nv_fill + 12'd1;
end
wire nv_filling = ioctl_download && ioctl_index == 8'd0 && nv_game && !nv_fill[11];
wire nv_load    = nv_game && ioctl_download && ioctl_index == 8'd4 && ioctl_wr;
assign hs_address      = nv_filling ? {5'd0, nv_fill[10:0]} : nv_load ? {5'd0, ioctl_addr[10:0]} :
                         nv_game ? {5'd0, nv_address} : hs_addr_hi;
assign hs_data_in      = nv_filling ? 8'hFF : nv_load ? ioctl_dout : hs_din_hi;
assign hs_write_enable = nv_filling | nv_load | (!nv_game & hs_we_hi);
assign ioctl_din        = nv_game ? nv_din : hs_din;
assign ioctl_upload_req = nv_game ? nv_upreq : hs_upreq;

nvram #(.DUMPWIDTH(11), .CONFIGINDEX(252), .DUMPINDEX(4), .PAUSEPAD(4)) nvram
(
	.clk(CLK_SYS),
	.paused(pause_cpu),
	.reset(reset),
	.autosave(status[21] & nv_game),
	.ioctl_upload(ioctl_upload),
	.ioctl_upload_req(nv_upreq),
	.ioctl_download(ioctl_download & nv_game),
	.ioctl_wr(ioctl_wr & nv_game),
	.ioctl_addr(ioctl_addr),
	.ioctl_index(ioctl_index),
	.ioctl_din(nv_din),
	.ioctl_dout(ioctl_dout),
	.OSD_STATUS(OSD_STATUS),
	.nvram_address(nv_address),
	.nvram_data_out(hs_data_out),
	.pause_cpu(nv_pause)
);

endmodule
