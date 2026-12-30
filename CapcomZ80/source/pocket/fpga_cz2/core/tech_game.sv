// BAZFRAME Pocket: Capcom Z80 game side (everything except APF commands, PLLs and the audio serialiser).
// Kept separate from core_top so the loader, SDRAM, board and video path can be simulated as built.
module tech_game
(
    input  wire        clk_74a,          // APF bridge domain
    input  wire        clk,              // 48 MHz
    input  wire        clk_vid,          // 6 MHz (8 MHz in the Side Arms bitstream), same PLL
    input  wire        pll_locked,

    // APF bridge (clk_74a)
    input  wire        bridge_wr,
    input  wire [31:0] bridge_addr,
    input  wire [31:0] bridge_wr_data,
    input  wire        host_reset_n,
    input  wire        allcomplete,
    input  wire        inmenu,
    input  wire [15:0] cont1_key, cont2_key, cont3_key, cont4_key,

    // video (clk_vid)
    output wire [23:0] video_rgb,
    output wire        video_de, video_hs, video_vs,

    output wire signed [15:0] audio_l, audio_r,
    output wire        paused,

    // SDRAM (dram_clk = inverted clk, made in core_top)
    output wire [12:0] dram_a,
    output wire  [1:0] dram_ba,
    inout  wire [15:0] dram_dq,
    output wire  [1:0] dram_dqm,
    output wire        dram_cke, dram_ras_n, dram_cas_n, dram_we_n
);

// ---- host -> clk ----
reg [2:0] s_reset_n = 0, s_done = 0, s_menu = 0;
reg [15:0] k1a = 0, k1 = 0, k2a = 0, k2 = 0, k3a = 0, k3 = 0, k4a = 0, k4 = 0;
always @(posedge clk) begin
    s_reset_n <= {s_reset_n[1:0], host_reset_n};
    s_done    <= {s_done[1:0], allcomplete};
    s_menu    <= {s_menu[1:0], inmenu};
    k1a <= cont1_key; k1 <= k1a; k2a <= cont2_key; k2 <= k2a;
    k3a <= cont3_key; k3 <= k3a; k4a <= cont4_key; k4 <= k4a;
end

// ---- loader: bridge words -> byte stream ----
wire        lf_empty;
wire [55:0] lf_q;
reg         lf_rd = 0;
wire        lf_wr = bridge_wr && bridge_addr[31:28] == 4'h0;
dcfifo #(.lpm_width(56), .lpm_numwords(512), .lpm_widthu(9), .lpm_showahead("ON"), .lpm_type("dcfifo"),
         .overflow_checking("ON"), .underflow_checking("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
         .use_eab("ON"), .intended_device_family("Cyclone V")) loadfifo (
    .wrclk(clk_74a), .wrreq(lf_wr), .data({bridge_addr[23:0], bridge_wr_data}),
    .rdclk(clk), .rdreq(lf_rd), .q(lf_q), .rdempty(lf_empty), .aclr(1'b0));

// ROM file = 160-byte header, then the MiSTer index-0 image.
//   header 0..131   = MRA index 1 (variant, flags, core byte, flags2, idle[8], port_dip[8], input map[64], rom_base[16 x 3])
//   header 136..143 = DIP bytes 0..7
reg         ioctl_wr = 0;
reg  [24:0] ioctl_addr = 0;
reg   [7:0] ioctl_dout = 0;
reg   [1:0] bn = 0;
reg   [2:0] gap = 0;
wire        sdram_ready;
reg   [7:0] game_var = 0, game_flags = 8'h90, core_byte = 0, game_flags2 = 0;
reg  [63:0] port_idle = 64'hFFFF_00FF_FFFF_FFFF, port_dip = {8{8'h80}};
reg [511:0] in_map = 0;
reg [383:0] rom_cfg = {48{8'hFF}};
reg  [63:0] dip_sw = 64'h00000000_FFFFFFFF;
wire [23:0] lf_a = lf_q[55:32] + {22'd0, bn};
wire  [7:0] lf_b = lf_q[31 - 8*bn -: 8];
wire [23:0] img_a = lf_a - 24'd160;
// Download packer. The APF bridge cannot be paused (up to one 32-bit word every ~431 ns), so one SDRAM write per
// byte is too slow and overflows the FIFO. Bytes still go to the board one by one (block RAM), but SDRAM gets one
// 64-bit write per 8 bytes through ddr_rom's RAM write port.
reg  [63:0] pk_d = 0;
reg   [7:0] pk_be = 0;
reg  [24:0] pk_a = 0;
reg         pk_v = 0, ram_we = 0;
wire        ram_wbusy;
always @(posedge clk) begin
    ioctl_wr <= 0;
    lf_rd    <= 0;
    ram_we   <= 0;
    if (gap != 0) gap <= gap - 3'd1;
    if (ram_we) begin pk_v <= 0; pk_be <= 0; end                 // ddr_rom takes the word on this edge
    else if (pk_v) ram_we <= !ram_wbusy && sdram_ready;
    else if (s_done[2] && lf_empty && pk_be != 0) pk_v <= 1;     // last, partial word
    else if (gap == 0 && !lf_empty && sdram_ready) begin
        if (lf_a >= 24'd160) begin
            ioctl_wr   <= 1;
            ioctl_addr <= {1'b0, img_a};
            ioctl_dout <= lf_b;
            pk_d[img_a[2:0] * 8 +: 8] <= lf_b;
            pk_be[img_a[2:0]] <= 1'b1;
            pk_a <= {1'b0, img_a[23:3], 3'd0};
            if (img_a[2:0] == 3'd7) pk_v <= 1;
        end
        else if (lf_a == 24'd0)  game_var    <= lf_b;
        else if (lf_a == 24'd1)  game_flags  <= lf_b;
        else if (lf_a == 24'd2)  core_byte   <= lf_b;
        else if (lf_a == 24'd3)  game_flags2 <= lf_b;
        else if (lf_a < 24'd12)  port_idle[(lf_a - 24'd4)  * 8 +: 8] <= lf_b;
        else if (lf_a < 24'd20)  port_dip [(lf_a - 24'd12) * 8 +: 8] <= lf_b;
        else if (lf_a < 24'd84)  in_map   [(lf_a - 24'd20) * 8 +: 8] <= {1'b0, lf_b[6:0]};
        else if (lf_a < 24'd132) rom_cfg  [(lf_a - 24'd84) * 8 +: 8] <= lf_b;
        else if (lf_a >= 24'd136 && lf_a < 24'd144) dip_sw[(lf_a - 24'd136) * 8 +: 8] <= lf_b;
        bn  <= bn + 2'd1;
        gap <= 3'd1;
        if (bn == 2'd3) lf_rd <= 1;
    end
end

wire downloading = !s_done[2] || !lf_empty || pk_be != 0 || ram_wbusy;
reg [15:0] boot_cnt = 0;
always @(posedge clk) begin
    if (downloading) boot_cnt <= 0; else if (!(&boot_cnt)) boot_cnt <= boot_cnt + 16'd1;
end
reg reset = 1;
always @(posedge clk) reset <= !s_reset_n[2] || downloading || !(&boot_cnt);

// ---- controls (MiSTer joystick bit order; the input map comes from the game's MRA) ----
function automatic [15:0] joy(input [15:0] k);
    joy = 16'd0;
    joy[0] = k[3]; joy[1] = k[2]; joy[2] = k[1]; joy[3] = k[0];      // R L D U
    joy[4] = k[4]; joy[5] = k[5]; joy[6] = k[6]; joy[7] = k[7];      // A B X Y = Button 1-4
    joy[8] = k[14]; joy[9] = k[15]; joy[10] = k[9];                  // Coin = Select, 1P = Start, 2P = R1
endfunction
wire [15:0] joy0 = joy(k1), joy1 = joy(k2), joy2 = joy(k3), joy3 = joy(k4);

wire pause_cpu = s_menu[2];
assign paused = pause_cpu;
wire vblank;
wire [3:0] dir1, dir2, dir3, dir4;
ctl_joy4way jw1 (.clk(clk), .en(game_flags[0]), .in(joy0[3:0]), .out(dir1));
ctl_joy4way jw2 (.clk(clk), .en(game_flags[0]), .in(joy1[3:0]), .out(dir2));
ctl_joy4way jw3 (.clk(clk), .en(game_flags[0]), .in(joy2[3:0]), .out(dir3));
ctl_joy4way jw4 (.clk(clk), .en(game_flags[0]), .in(joy3[3:0]), .out(dir4));
wire coin1, coin2, coin3, coin4;
ctl_coin_impulse #(.PAUSE_MODE(1)) ci1 (.clk(clk), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]), .coin_raw(joy0[8]), .coin(coin1));
ctl_coin_impulse #(.PAUSE_MODE(1)) ci2 (.clk(clk), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]), .coin_raw(joy1[8]), .coin(coin2));
ctl_coin_impulse #(.PAUSE_MODE(1)) ci3 (.clk(clk), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]), .coin_raw(joy2[8]), .coin(coin3));
ctl_coin_impulse #(.PAUSE_MODE(1)) ci4 (.clk(clk), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]), .coin_raw(joy3[8]), .coin(coin4));

// Gun.Smoke: pad Y / X / A = shoot left / up / right (buttons 1-3), B unused  (upstream gs_joy)
wire        gs_pad = game_var == 8'd7;
wire [15:0] joy0_b = gs_pad ? {joy0[15:8], 1'b0, joy0[4], joy0[6], joy0[7], joy0[3:0]} : joy0;
wire [15:0] joy1_b = gs_pad ? {joy1[15:8], 1'b0, joy1[4], joy1[6], joy1[7], joy1[3:0]} : joy1;
wire [35:0] ctl36;
ctl_ids ids (.joy0(joy0_b), .joy1(joy1_b), .kb(13'd0), .dir1(dir1), .dir2(dir2), .coin1(coin1), .coin2(coin2), .coin3(coin3), .ctl(ctl36));
wire [22:0] ctl34;
ctl_ids34 ids34 (.joy2(joy2), .joy3(joy3), .dir3(dir3), .dir4(dir4), .coin4(coin4), .ctl(ctl34));
wire  [7:0] ctlrs34;
ctl_rstick34 rstick34 (.joy2(joy2), .joy3(joy3), .rdir3(4'd0), .rdir4(4'd0), .ctl(ctlrs34));
wire [127:0] ctl = {
    33'd0, ctlrs34, ctl34, 14'd0,
    joy1[5], joy1[4], joy0[5], joy0[4],
    joy1[13], joy1[12], joy1[7], joy1[6], joy0[13], joy0[12], joy0[7], joy0[6],
    1'b0, 1'b0,                                  // rack test (no game here uses it)
    ctl36 };

wire [63:0] in_ports;
ctl_port_map #(.NP(8), .IDW(7), .BASE_MODE(1)) port_map (
    .clk(clk), .idle(port_idle), .in_map(in_map), .dips(32'd0), .port_sel(port_dip),
    .dip_bytes(dip_sw), .dip_bit(192'd0), .ctl(ctl), .ovr_mask(64'd0), .ovr_val(64'd0), .ports(in_ports));

// ---- ROM in SDRAM (upstream ddr_rom unchanged, DDR3 replaced by sdram_bank) ----
wire        row_req, row_rdy, byte_en, byte_rdy;
wire [24:0] row_addr, byte_addr;
wire [63:0] row_q;
wire  [7:0] byte_q;
wire        g_rd, g_we, g_busy, g_dout_ready;
wire [28:0] g_addr;
wire [63:0] g_din, g_dout;
wire  [7:0] g_be;
ddr_rom #(.ROW_INFL(4), .RAM_WR(1)) rom (
    .clk(clk), .ioctl_download(downloading), .ioctl_wr0(1'b0), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
    .ioctl_wait(),
    .row_req(row_req), .row_addr(row_addr), .row_q(row_q), .row_rdy(row_rdy),
    .byte_en(byte_en), .byte_addr(byte_addr), .byte_q(byte_q), .byte_rdy(byte_rdy),
    .ram_we(ram_we), .ram_addr(pk_a), .ram_din(pk_d), .ram_be(pk_be), .ram_wbusy(ram_wbusy),
    .sr_we(1'b0), .sr_addr(29'd0), .sr_din(64'd0), .sr_be(8'd0),
    .DDRAM_CLK(), .DDRAM_BUSY(g_busy), .DDRAM_BURSTCNT(), .DDRAM_ADDR(g_addr), .DDRAM_DOUT(g_dout),
    .DDRAM_DOUT_READY(g_dout_ready), .DDRAM_RD(g_rd), .DDRAM_DIN(g_din), .DDRAM_BE(g_be), .DDRAM_WE(g_we)
);
sdram_bank sdram (
    .clk(clk), .init(!pll_locked), .busy(g_busy), .rd(g_rd), .we(g_we), .addr(g_addr), .din(g_din), .be(g_be),
    .dout(g_dout), .dout_ready(g_dout_ready), .ready(sdram_ready),
    .dram_a(dram_a), .dram_ba(dram_ba), .dram_dq(dram_dq), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n)
);

wire signed [15:0] raw_audio;
// ---- board ----
wire ce_pix, hs, vs, hblank;
wire [7:0] r, g, b;
wire [15:0][23:0] rom_base;
genvar gi;
generate for (gi = 0; gi < 16; gi = gi + 1) begin : g_rom_base
    assign rom_base[gi] = {rom_cfg[gi*24 +: 8], rom_cfg[gi*24+8 +: 8], rom_cfg[gi*24+16 +: 8]};
end endgenerate
capcomz80_dispatcher board (
    .clk(clk), .reset(reset), .pause(pause_cpu), .variant(game_var), .core_byte(core_byte), .game_flags2(game_flags2),
    .rom_base(rom_base), .ce_pix(ce_pix), .in_ports(in_ports),
    .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr0(ioctl_wr),
    .crt_flip(1'b0), .h_adj(4'd0), .v_adj(4'd0),
    .video_r(r), .video_g(g), .video_b(b), .video_hs(hs), .video_vs(vs), .video_hblank(hblank), .video_vblank(vblank),
    .audio_l(raw_audio), .audio_r(),
    .hs_address(16'd0), .hs_data_in(8'd0), .hs_data_out(), .hs_write(1'b0), .hs_access(1'b0),
    .ddr_row_req(row_req), .ddr_row_addr(row_addr), .ddr_row_q(row_q), .ddr_row_rdy(row_rdy),
    .ddr_byte_en(byte_en), .ddr_byte_addr(byte_addr), .ddr_byte_q(byte_q), .ddr_byte_rdy(byte_rdy)
);

// ---- audio: remove DC, as MiSTer's sys/audio_out.sv does before the DAC. One-pole high-pass, ~7.5 Hz at 48 kHz ----
reg  [9:0] adiv = 0;
reg signed [15:0] mix = 0;                               // register the board mix before the filter (timing)
always @(posedge clk) mix <= raw_audio;
reg signed [15:0] ax1 = 0;
reg signed [27:0] aacc = 0;                              // filter output with 10 fraction bits
always @(posedge clk) begin
    adiv <= adiv == 10'd999 ? 10'd0 : adiv + 10'd1;
    if (adiv == 10'd999) begin
        ax1  <= mix;
        aacc <= aacc - (aacc >>> 10) + ((28'(mix) - 28'(ax1)) <<< 10);
    end
end
wire signed [17:0] ay = 18'(aacc >>> 10);
reg signed [15:0] aout = 0;                              // registered: the I2S side samples it from another clock
always @(posedge clk) aout <= ay > 18'sd32767 ? 16'sh7FFF : ay < -18'sd32768 ? 16'sh8000 : ay[15:0];
assign audio_l = aout;
assign audio_r = aout;                                   // the boards are mono

// ---- video ----
// end-of-line word selects the scaler mode (video.json order): 256x224 horizontal / ccw / cw, 256x240 horizontal / cw,
// 384x224 horizontal / ccw
reg [2:0] vmode = 0;
always @(posedge clk)
    if (game_var >= 8'd19)     vmode <= game_flags[4] ? 3'd6 : 3'd5;
    else if (game_var >= 8'd9 && game_var <= 8'd14) vmode <= game_flags[4] ? 3'd4 : 3'd3;
    else                       vmode <= !game_flags[4] ? 3'd0 : game_flags[7] ? 3'd2 : 3'd1;
wire [23:0] slotw = {8'd0, vmode, 13'd0};
pocket_vout vout (.clk(clk), .clk_vid(clk_vid), .ce_pix(ce_pix), .hblank(hblank), .vblank(vblank), .vs(vs),
    .rgb({r, g, b}), .slotw(slotw), .o_rgb(video_rgb), .o_de(video_de), .o_hs(video_hs), .o_vs(video_vs));

endmodule
