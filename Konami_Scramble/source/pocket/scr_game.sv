// BAZFRAME Pocket: Konami Scramble hardware, game side. The board and its per-game input tables are upstream
// (MiSTer-devel/Arcade-Scramble_MiSTer, commit 52b7b50); loader, controls, audio DC block and video are Pocket glue.
module scr_game
(
    input  wire        clk_74a,          // APF bridge domain
    input  wire        clk,              // 24.576 MHz
    input  wire        clk_vid,          // 6.144 MHz, same PLL

    input  wire        bridge_wr,
    input  wire [31:0] bridge_addr,
    input  wire [31:0] bridge_wr_data,
    input  wire        host_reset_n,
    input  wire        allcomplete,
    input  wire        inmenu,
    input  wire [15:0] cont1_key, cont2_key,

    output wire [23:0] video_rgb,
    output wire        video_de, video_hs, video_vs,
    output wire signed [15:0] audio_l, audio_r,
    output wire        paused
);

// ---- host -> clk ----
reg [2:0] s_reset_n = 0, s_done = 0, s_menu = 0;
reg [15:0] k1a = 0, k1 = 0, k2a = 0, k2 = 0;
always @(posedge clk) begin
    s_reset_n <= {s_reset_n[1:0], host_reset_n};
    s_done    <= {s_done[1:0], allcomplete};
    s_menu    <= {s_menu[1:0], inmenu};
    k1a <= cont1_key; k1 <= k1a; k2a <= cont2_key; k2 <= k2a;
end

// ---- loader: bridge words -> byte stream into block RAM ----
// ROM file = 128-byte header (0 = MRA index 1 board number, 96..103 = DIP bytes), then the MRA index 0 image.
wire        lf_empty;
wire [55:0] lf_q;
reg         lf_rd = 0;
wire        lf_wr = bridge_wr && bridge_addr[31:28] == 4'h0;
dcfifo #(.lpm_width(56), .lpm_numwords(512), .lpm_widthu(9), .lpm_showahead("ON"), .lpm_type("dcfifo"),
         .overflow_checking("ON"), .underflow_checking("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
         .use_eab("ON"), .intended_device_family("Cyclone V")) loadfifo (
    .wrclk(clk_74a), .wrreq(lf_wr), .data({bridge_addr[23:0], bridge_wr_data}),
    .rdclk(clk), .rdreq(lf_rd), .q(lf_q), .rdempty(lf_empty), .aclr(1'b0));

reg         dl_wr = 0;
reg  [15:0] dl_addr = 0;
reg   [7:0] dl_data = 0;
reg   [1:0] bn = 0;
reg         gap = 0;
reg   [7:0] mod = 0;
reg   [7:0] sw[8] = '{default: 8'h00};                 // upstream: bytes the MRA does not give stay 0
wire [23:0] lf_a = lf_q[55:32] + {22'd0, bn};
wire  [7:0] lf_b = lf_q[31 - 8*bn -: 8];
wire [23:0] img_a = lf_a - 24'd128;
always @(posedge clk) begin
    dl_wr <= 0;
    lf_rd <= 0;
    gap   <= 0;
    if (!gap && !lf_empty) begin
        if (lf_a >= 24'd128) begin
            dl_wr   <= img_a[23:16] == 8'd0;
            dl_addr <= img_a[15:0];
            dl_data <= lf_b;
        end
        else if (lf_a == 24'd0) mod <= lf_b;
        else if (lf_a >= 24'd96 && lf_a < 24'd104) sw[lf_a[2:0]] <= lf_b;
        bn  <= bn + 2'd1;
        gap <= 1;
        if (bn == 2'd3) lf_rd <= 1;
    end
end

wire downloading = !s_done[2] || !lf_empty;
reg [15:0] boot_cnt = 0;
always @(posedge clk) begin
    if (downloading) boot_cnt <= 0; else if (!(&boot_cnt)) boot_cnt <= boot_cnt + 16'd1;
end
reg reset = 1;
always @(posedge clk) reset <= !s_reset_n[2] || downloading || !(&boot_cnt);

// ---- clock enables (upstream) ----
reg ce_6p = 0, ce_6n = 0, ce_12 = 0, ce_1p79 = 0;
reg [1:0] div = 0;
reg [3:0] div179 = 0;
always @(posedge clk) begin
    div <= div + 1'd1;
    ce_12 <= div[0];
    ce_6p <= div[0] & ~div[1];
    ce_6n <= div[0] &  div[1];
    ce_1p79 <= 0;
    div179 <= div179 - 1'd1;
    if (!div179) begin div179 <= 13; ce_1p79 <= 1; end
end

// ---- Pocket keys -> MiSTer joystick bit order (R L D U, fire 1-4, 1P, 2P, coin) ----
function automatic [15:0] joy(input [15:0] k);
    joy = 16'd0;
    joy[0] = k[3]; joy[1] = k[2]; joy[2] = k[1]; joy[3] = k[0];
    joy[4] = k[4]; joy[5] = k[5]; joy[6] = k[6]; joy[7] = k[7];
    joy[8] = k[15]; joy[10] = k[14];
endfunction
// 2P start: R1 on pad 1, or Start on a second pad
wire [15:0] joy1 = joy(k1) | {6'd0, k1[9] | k2[15], 9'd0};
wire [15:0] joy2 = joy(k2) & 16'hFEFF;
wire [15:0] joyb = joy1 | joy2;

wire m_up1 = joy1[3], m_down1 = joy1[2], m_left1 = joy1[1], m_right1 = joy1[0];
wire m_up2 = joy2[3], m_down2 = joy2[2], m_left2 = joy2[1], m_right2 = joy2[0];
wire m_up = m_up1 | m_up2, m_down = m_down1 | m_down2, m_left = m_left1 | m_left2, m_right = m_right1 | m_right2;
wire m_fire_a = joyb[4], m_fire_b = joyb[5], m_fire_c = joyb[6], m_fire_d = joyb[7], m_fire_e = joyb[8];
wire m_start1 = joyb[8], m_start2 = joyb[9], m_coin = joyb[10];
wire m_spccw = 1'b0, m_spcw = 1'b0;
wire  [8:0] sp = 9'd0;                                 // no spinner: d-pad drives the dial games
wire [31:0] status = 32'd0;                            // upstream OSD defaults
wire        vs;

localparam mod_scramble = 0;
localparam mod_amidar   = 1;
localparam mod_frogger  = 2;
localparam mod_scobra   = 3;
localparam mod_tazman   = 4;
localparam mod_armorcar = 5;
localparam mod_moonwar  = 6;
localparam mod_spdcoin  = 7;
localparam mod_calipso  = 8;
localparam mod_darkplnt = 9;
localparam mod_anteater = 10;
localparam mod_losttomb = 11;
localparam mod_theend   = 12;
localparam mod_mars     = 13;
localparam mod_stratgyx = 14;
localparam mod_turtles  = 15;
localparam mod_minefld  = 16;
localparam mod_rescue   = 17;
localparam mod_mimonkey = 18;
localparam mod_cavelon  = 19;
localparam mod_superbon = 20;

reg       landscape;
reg       has_spinner;
reg       fourfire;
reg       galaxian_video;
reg [7:0] hwsel;
reg [7:0] input0;
reg [7:0] input1;
reg [7:0] input2;
reg [7:0] input3;

always @(*) begin
	has_spinner = 0;
	fourfire = 0;
	landscape = 0;
	galaxian_video = 0;
	hwsel  = 0;
	input0 = ~{ m_coin, 1'b0, m_left, m_right, m_fire_a, 1'b0, m_fire_b, m_up };
	input1 = ~{ m_start1, m_start2, m_left, m_right, m_fire_a, m_fire_b, 2'b00 };
	input2 = ~{ 1'b0, m_down, 1'b0, m_up, 3'b000, m_down };
	input3 = 8'hFF;

	case (mod)
		mod_frogger:
			begin
				hwsel = 1;
			end
		mod_scobra:
			begin
				hwsel = 2;
			end
		mod_superbon:
			begin
				hwsel = 2;
				input0 = ~{ m_coin, 1'b0, m_left, m_right, m_down, m_up, m_start1, m_start2 };
				input1 = ~{ 1'b0, m_fire_a, 2'b00, m_fire_b, 3'b000 };
				input2 = 8'hFF;
			end
		mod_tazman:
			begin
				hwsel = 2;
				input0 = ~{ m_coin, 1'b0, m_left, m_right, m_down, m_up, m_fire_a, m_fire_b };
				input1 = 8'hFF;
				input2 = ~{ 1'b0, m_start2, 2'b00, 3'b000, m_start1 };
			end
		mod_armorcar:
			begin
				hwsel = 2;
			end
		mod_moonwar:
			begin
				hwsel = 2;
				has_spinner = 1;
				input0 = ~{ m_coin, 1'b0, 1'b0, moon_dial_dir, moon_dial[4:1] };
				input1 = ~{ m_fire_a, m_fire_b, m_fire_c, m_fire_d, m_start2, m_start1, 2'b00 };
				input2 = 8'hFF;
			end
		mod_spdcoin:
			begin
				hwsel = 2;
				input0 = ~{ m_coin, 1'b0, m_left, m_right, m_start2, 1'b0, m_start1, 1'b0 };
				input1 = 8'hFF;
				input2 = 8'hFF;
			end
		mod_calipso:
			begin
				hwsel = 3;
				input0 = ~{ m_coin, 1'b0, m_left, m_right, m_down, m_up, 1'b0, m_start2 | m_fire_a };
				input1 = ~{ 1'b0, 1'b0, m_left, m_right, m_down, m_up, 1'b0, 1'b0 };
				input2 = ~{ 5'b00000, 2'b00, m_fire_a | m_start1 };
			end
		mod_darkplnt:
			begin
				hwsel = 4;
				landscape = 1;
				has_spinner = 1;
				input0 = ~{ m_coin, 1'b0, 3'b000, m_start2 | m_fire_b, m_start1 | m_fire_a, m_fire_c };
				input1 = { darkplnt_dial, 2'b11 };
				input2 = 8'hFF;
			end
		mod_anteater:
			begin
				hwsel = 6;
				input0 = ~{ m_coin, 1'b0, m_left, m_right, m_down, m_up, 1'b0, m_fire_a };
				input1 = ~{ 1'b0, m_fire_a, m_left, m_right, m_up, m_down, 2'b00 };
				input2 = ~{ 1'b0, m_start2, 2'b00, 3'b000, m_start1 };
			end
		mod_losttomb:
			begin
				hwsel = 7;
				fourfire = 1;
				input0 = status[7] ?
						 ~{ m_coin, 1'b0, m_left1, m_right1, m_down1, m_up1, m_start1, m_start2 }:
						 ~{ m_coin, 1'b0, m_left, m_right, m_down, m_up, m_start1, m_start2 };
				input1 = status[7] ?
				         ~{ 1'b0, m_fire_e,          m_left2, m_right2, m_down2, m_up2, 2'b00 }:
						 status[6] ?
				         ~{ 1'b0, m_fire_e|m_fire_a, m_left,   m_right,  m_down,   m_up,     2'b00 }:
				         ~{ 1'b0, m_fire_e,          m_fire_d, m_fire_a, m_fire_b, m_fire_c, 2'b00 };
				input2 = 8'hFF;
			end
		mod_theend:
			begin
				galaxian_video = 1;
			end
		mod_mars:
			begin
				hwsel = 10;
				fourfire = 1;
				if(status[6]) begin
					input0 = ~{ m_coin, 1'b0, m_left, m_right, m_left, m_right, 1'b0, m_up };
					input1 = ~{ m_start1, m_start2, m_left, m_right, m_left, m_right, 2'b00 };
					input2 = ~{ m_up, m_down, m_down, m_up, 3'b000, m_down };
					input3 = ~{ m_up, 1'b0, m_down, 5'b00000 };
				end
				else if (status[7]) begin
					input0 = ~{ m_coin, 1'b0, m_left1, m_right1, m_left2, m_right2, 1'b0, m_up1 };
					input1 = ~{ m_start1, m_start2, m_left1, m_right1, m_left2, m_right2, 2'b00 };
					input2 = ~{ m_up2, m_down1, m_down2, m_up1, 3'b000, m_down1 };
					input3 = ~{ m_up2, 1'b0, m_down2, 5'b00000 };
				end
				else begin
					input0 = ~{ m_coin, 1'b0, m_left, m_right, m_fire_d, m_fire_a, 1'b0, m_up };
					input1 = ~{ m_start1, m_start2, m_left, m_right, m_fire_d, m_fire_a, 2'b00 };
					input2 = ~{ m_fire_c, m_down, m_fire_b, m_up, 3'b000, m_down };
					input3 = ~{ m_fire_c, 1'b0, m_fire_b, 5'b00000 };
				end
			end
		mod_stratgyx:
			begin
				hwsel = 5;
				landscape = 1;
				input0 = ~{ m_coin, 1'b0, m_left, m_right, m_fire_a, 1'b0, m_fire_b, m_up };
				input1 = ~{ m_start1, m_start2, m_left, m_right, m_fire_a, m_fire_b, 2'b00 };
				input2 = ~{ m_fire_c, m_down, m_fire_c, m_up, 3'b000, m_down };
			end
		mod_turtles:
			begin
				hwsel = 11;
				input0 = ~{ m_coin, 1'b0, m_left, m_right, m_fire_a, 2'b00, m_up };
				input1 = ~{ m_start1, m_start2, m_left, m_right, m_fire_a, 3'b000 };
				input2 = ~{ 1'b0, m_down, 1'b0, m_up, 3'b000, m_down };
			end
		mod_minefld:
			begin
				hwsel = 8;
				fourfire = 1;
				input0 = status[7] ? ~{ m_coin, 1'b0, m_left1, m_right1, m_down1, m_up1, 1'b0, m_start1 } :
						~{ m_coin, 1'b0, m_left, m_right, m_down, m_up, 1'b0, m_start1 };
				input1 = status[7] ? ~{ 2'b00, m_left2, m_right2, m_down2, m_up2, 2'b00 } :
						status[6] ? ~{ 2'b00, m_left, m_right, m_down, m_up, 2'b00 } : 
						~{ 2'b00, m_fire_d, m_fire_a, m_fire_b, m_fire_c, 2'b00 };
				input2 = ~{ 1'b0, m_start2, 2'b00, 3'b000, m_start1 };
			end
		mod_rescue:
			begin
				hwsel = 9;
				fourfire = 1;
				input0 = status[7] ? ~{ m_coin, 1'b0, m_left1, m_right1, m_down1, m_up1, 1'b0, m_start1 } :
						~{ m_coin, 1'b0, m_left, m_right, m_down, m_up, 1'b0, m_start1 };
				input1 = status[7] ? ~{ 2'b00, m_left2, m_right2, m_down2, m_up2, 2'b00 } :
						status[6] ? ~{ 2'b00, m_left, m_right, m_down, m_up, 2'b00 } : 
						~{ 2'b00, m_fire_d, m_fire_a, m_fire_b, m_fire_c, 2'b00 };
				input2 = ~{ 1'b0, m_start2, 2'b00, 3'b000, m_start1 };
			end
		mod_mimonkey:
			begin
				hwsel = 12;
			end
		mod_cavelon:
			begin
				hwsel = 13;
			end
		default:;
	endcase
end

wire [4:0] moon_dial;
spinner #(1,2,1) moon_sp (
	.clk(clk_sys),
	.fast(m_spccw | m_spcw),
	.plus(m_left|m_up|m_right|m_down|m_spccw|m_spcw),
	.strobe(vs),
	.spin_in({sp[8], sp[7] ? 8'd0 - sp[7:0] : sp[7:0]}),
	.spin_out(moon_dial)
);

reg moon_dial_dir;
always @(posedge clk_sys) begin
	reg old_sp;

	old_sp <= sp[8];
	if(old_sp ^ sp[8]) moon_dial_dir <= sp[7];

	if(m_left|m_up|m_spccw)   moon_dial_dir <= 1;
	if(m_right|m_down|m_spcw) moon_dial_dir <= 0;
end

wire [5:0] dp_remap[64] = 
'{
	6'h03, 6'h02, 6'h00, 6'h01, 6'h21, 6'h20, 6'h22, 6'h23,
	6'h33, 6'h32, 6'h30, 6'h31, 6'h11, 6'h10, 6'h12, 6'h13,
	6'h17, 6'h16, 6'h14, 6'h15, 6'h35, 6'h34, 6'h36, 6'h37,
	6'h3f, 6'h3e, 6'h3c, 6'h3d, 6'h1d, 6'h1c, 6'h1e, 6'h1f,
	6'h1b, 6'h1a, 6'h18, 6'h19, 6'h39, 6'h38, 6'h3a, 6'h3b,
	6'h2b, 6'h2a, 6'h28, 6'h29, 6'h09, 6'h08, 6'h0a, 6'h0b,
	6'h0f, 6'h0e, 6'h0c, 6'h0d, 6'h2d, 6'h2c, 6'h2e, 6'h2f,
	6'h27, 6'h26, 6'h24, 6'h25, 6'h05, 6'h04, 6'h06, 6'h07 
};

wire [5:0] darkplnt_dial = dp_remap[dp_remap_addr];

reg [5:0] dp_remap_addr;
always @(posedge clk_sys) dp_remap_addr <= dp_dial;

wire [5:0] dp_dial;
spinner #(2,4,2) dp_sp (
	.clk(clk_sys),
	.fast(m_spccw | m_spcw),
	.minus(m_left | m_up | m_spccw),
	.plus(m_right | m_down | m_spcw),
	.strobe(vs),
	.spin_in(sp),
	.spin_out(dp_dial)
);


// ---- board ----
wire hblank, vblank, hs;
wire [7:0] r, g, b;
wire [9:0] audio;
wire pause_cpu = s_menu[2];
assign paused = pause_cpu;

scramble_top scramble
(
    .O_VIDEO_R(r), .O_VIDEO_G(g), .O_VIDEO_B(b), .O_HSYNC(hs), .O_VSYNC(vs), .O_HBLANK(hblank), .O_VBLANK(vblank),
    .dl_addr(dl_addr), .dl_data(dl_data), .dl_wr(dl_wr),
    .pause(pause_cpu),
    .hs_address(11'd0), .hs_data_out(), .hs_data_in(8'd0), .hs_write(1'b0),
    .O_AUDIO(audio),
    .I_HWSEL(hwsel), .I_GALAXIAN_VIDEO(galaxian_video),
    .I_PA(sw[0] & input0), .I_PB(sw[1] & input1), .I_PC(sw[2] & input2), .I_PD(sw[3] & input3),
    .RESET(reset), .clk(clk), .ena_12(ce_12), .ena_6(ce_6p), .ena_6b(ce_6n), .ena_1_79(ce_1p79),
    .FlipVertical(1'b0)
);

// ---- audio: unsigned 10 bit -> signed, DC removed as MiSTer's sys/audio_out.sv does. ~7.5 Hz at 48 kHz ----
reg [8:0] adiv = 0;
always @(posedge clk) adiv <= adiv + 9'd1;
reg signed [15:0] mix = 0;
always @(posedge clk) mix <= {~audio[9], audio[8:0], 6'd0};
scr_dcblock dc (.clk(clk), .tick(&adiv), .x(mix), .y(audio_l));
assign audio_r = audio_l;

// ---- video ----
// end-of-line word selects the scaler mode: 0 horizontal (Dark Planet, Strategy X), 1 vertical (MiSTer "cw")
wire [23:0] slotw = landscape ? 24'd0 : (24'd1 << 13);
pocket_vout vout (.clk(clk), .clk_vid(clk_vid), .ce_pix(ce_6p), .hblank(hblank), .vblank(vblank), .vs(vs),
    .rgb({r, g, b}), .slotw(slotw), .o_rgb(video_rgb), .o_de(video_de), .o_hs(video_hs), .o_vs(video_vs));

endmodule

module scr_dcblock (input wire clk, tick, input wire signed [15:0] x, output reg signed [15:0] y = 0);
    reg signed [15:0] x1 = 0;
    reg signed [27:0] acc = 0;
    always @(posedge clk) if (tick) begin
        x1  <= x;
        acc <= acc - (acc >>> 10) + ((28'(x) - 28'(x1)) <<< 10);
    end
    wire signed [17:0] v = 18'(acc >>> 10);
    always @(posedge clk) y <= v > 18'sd32767 ? 16'sh7FFF : v < -18'sd32768 ? 16'sh8000 : v[15:0];
endmodule
