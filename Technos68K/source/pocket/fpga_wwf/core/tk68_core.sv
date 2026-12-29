// BAZFRAME Pocket: Technos 68000 core, clk_sys side (everything except the APF shell, so it can be simulated whole).
// The config and control-map blocks are cut unchanged from Arcade-Technos68K.sv (C) 2026 Rodimus, MIT licence.
module tk68_core (
    input  logic        clk_sys,
    input  logic        pll_locked,
    input  logic        host_reset_n,    // synchronised to clk_sys
    input  logic        host_done,       // synchronised: all data slots loaded
    input  logic        in_menu,         // synchronised
    // loader FIFO (show-ahead): {bridge byte address[24:0], 32-bit big-endian word}. Images reach 18.8 MB.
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
    output logic        core_reset
);
wire CLK_SYS = clk_sys;

// ---- ROM loader: .rom = 84 config bytes (MRA index 1), DIP defaults at 96 (index 254), index-0 image at 128 ----
// The image goes to SDRAM 8 bytes per write. Upstream writes one byte per DDR3 command; on SDRAM that is one bank
// cycle per byte and too slow for an 18 MB image (the APF bridge cannot be stalled).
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
        end else if (lf_a >= 25'd96) begin
            ioctl_wr <= lf_a < 25'd104; ioctl_index <= 8'd254; ioctl_addr <= lf_a - 25'd96;
        end else begin
            ioctl_wr <= lf_a < 25'd84; ioctl_index <= 8'd1; ioctl_addr <= lf_a;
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

// ---- controls in MiSTer joystick bit order ----
function automatic [15:0] joy(input [31:0] k);
    joy = 16'd0;
    joy[0] = k[3]; joy[1] = k[2]; joy[2] = k[1]; joy[3] = k[0];
    joy[4] = k[4]; joy[5] = k[5]; joy[6] = k[6]; joy[7] = k[7];    // A B X Y
    joy[8] = k[14]; joy[9] = k[15]; joy[10] = k[9];                // Coin = Select, Start, 2P start = R
    joy[12] = k[10]; joy[13] = k[11];                              // L2 / R2 (dock pads)
endfunction
wire [15:0] joystick_0 = joy(k1), joystick_1 = joy(k2), joystick_2 = joy(k3), joystick_3 = joy(k4);
wire [15:0] joystick_r_analog_0 = 16'd0, joystick_r_analog_1 = 16'd0, joystick_r_analog_2 = 16'd0, joystick_r_analog_3 = 16'd0;
wire [12:0] kb = 13'd0;

// Pause: L toggles, cleared by reset; the Pocket menu also pauses
reg pause_t = 0, l_q = 0;
always @(posedge clk_sys) begin
    l_q <= k1[8];
    if (reset) pause_t <= 0;
    else if (k1[8] && !l_q) pause_t <= !pause_t;
end
assign pause_cpu = in_menu || pause_t;
wire bhbl, bvbl;

// ---- from Arcade-Technos68K.sv, unchanged: game config ----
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


// ---- from Arcade-Technos68K.sv: controls and port map ----
wire [3:0] dir1_raw = {joystick_0[3] | kb[0], joystick_0[2] | kb[1], joystick_0[1] | kb[2], joystick_0[0] | kb[3]};
wire [3:0] dir2_raw = joystick_1[3:0];
wire [3:0] dir1, dir2, dir3, dir4;

ctl_joy4way joy4way_1(.clk(CLK_SYS), .en(game_flags[0]), .in(dir1_raw), .out(dir1));
ctl_joy4way joy4way_2(.clk(CLK_SYS), .en(game_flags[0]), .in(dir2_raw), .out(dir2));
ctl_joy4way joy4way_3(.clk(CLK_SYS), .en(game_flags[0]), .in(joystick_2[3:0]), .out(dir3));
ctl_joy4way joy4way_4(.clk(CLK_SYS), .en(game_flags[0]), .in(joystick_3[3:0]), .out(dir4));

wire m_pause = joystick_0[11] | kb[12];

wire coin1, coin2, coin3, coin4;
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp1(.clk(CLK_SYS), .pause(pause_cpu), .vblank(bvbl), .en(game_flags[2]),
                           .coin_raw(joystick_0[8] | kb[8]), .coin(coin1));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp2(.clk(CLK_SYS), .pause(pause_cpu), .vblank(bvbl), .en(game_flags[2]),
                           .coin_raw(joystick_1[8] | kb[9]), .coin(coin2));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp3(.clk(CLK_SYS), .pause(pause_cpu), .vblank(bvbl), .en(game_flags[2]),
                           .coin_raw(joystick_2[8]), .coin(coin3));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp4(.clk(CLK_SYS), .pause(pause_cpu), .vblank(bvbl), .en(game_flags[2]),
                           .coin_raw(joystick_3[8]), .coin(coin4));

wire rack_btn = joystick_0[14] | joystick_1[14];
wire rack_tog;
ctl_toggle rack_toggle(.clk(CLK_SYS), .clear(ioctl_download), .btn(rack_btn), .pause(pause_cpu), .q(rack_tog));

wire [3:0] rstick0, rstick1, rstick2, rstick3;
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_0(.stick(joystick_r_analog_0), .dir(rstick0));
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_1(.stick(joystick_r_analog_1), .dir(rstick1));
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_2(.stick(joystick_r_analog_2), .dir(rstick2));
ctl_stick_dirs #(.MODE(0), .THRESH(7'd48)) rstick_3(.stick(joystick_r_analog_3), .dir(rstick3));

wire [35:0] ctl36;
ctl_ids ids(.joy0(joystick_0), .joy1(joystick_1), .kb(kb), .dir1(dir1), .dir2(dir2),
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



// ---- ROM and Block Out video RAM in SDRAM (upstream ddr_rom unchanged, DDR3 replaced by ddram_sdram) ----
wire        row_req, row_rdy, byte_en, byte_rdy, ram_we, ram_wbusy;
wire [24:0] row_addr, byte_addr, ram_addr;
wire [63:0] row_q, ram_din;
wire  [7:0] byte_q, ram_be;
wire        r_rd, r_we, g_dout_ready;
wire [28:0] r_addr;
wire [63:0] r_din, g_dout;
wire  [7:0] r_be;
ddr_rom #(.ROW_INFL(8), .RAM_WR(1'b1)) rom (
    .clk(clk_sys), .ioctl_download(ioctl_download), .ioctl_wr0(1'b0), .ioctl_addr(25'd0), .ioctl_dout(8'd0), .ioctl_wait(),
    .row_req(row_req), .row_addr(row_addr), .row_q(row_q), .row_rdy(row_rdy),
    .byte_en(byte_en), .byte_addr(byte_addr), .byte_q(byte_q), .byte_rdy(byte_rdy),
    .ram_we(ram_we), .ram_addr(ram_addr), .ram_din(ram_din), .ram_be(ram_be), .ram_wbusy(ram_wbusy),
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

// ---- board ----
technos68k_dispatcher board (
    .clk(clk_sys), .reset(reset), .pause(pause_cpu), .variant(game_var), .core_byte(core_byte), .game_flags2(game_flags2),
    .ce_pix(ce_pix), .in_ports(in_ports),
    .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr0(ioctl_wr & (ioctl_index == 8'd0)),
    .ddr_row_req(row_req), .ddr_row_addr(row_addr), .ddr_row_q(row_q), .ddr_row_rdy(row_rdy),
    .ddr_byte_en(byte_en), .ddr_byte_addr(byte_addr), .ddr_byte_q(byte_q), .ddr_byte_rdy(byte_rdy),
    .ddr_ram_we(ram_we), .ddr_ram_addr(ram_addr), .ddr_ram_din(ram_din), .ddr_ram_be(ram_be), .ddr_ram_wbusy(ram_wbusy),
    .crt_flip(1'b0), .h_adj(4'd0), .v_adj(4'd0),
    .video_r(video_r), .video_g(video_g), .video_b(video_b), .video_hs(video_hs), .video_vs(video_vs),
    .video_hblank(video_hblank), .video_vblank(video_vblank),
    .audio_l(audio_l), .audio_r(audio_r),
    .hs_address(16'd0), .hs_data_in(8'd0), .hs_data_out(), .hs_write(1'b0)
);
assign bhbl = video_hblank;
assign bvbl = video_vblank;
endmodule
