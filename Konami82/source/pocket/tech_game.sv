// BAZFRAME Pocket: Konami 82 game side (everything except APF commands, PLLs and the audio serialiser).
// Kept separate from core_top so the loader, SDRAM, board and video path can be simulated as built.
module tech_game
(
    input  wire        clk_74a,          // APF bridge domain
    input  wire        clk,              // 49.152 MHz
    input  wire        clk_vid,          // 6.144 MHz, same PLL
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

// ROM file = 128-byte header, then the MiSTer index-0 image (Chance Kun: its index-2 voice ROM at image 0x80000).
//   header 0..95  = MRA index 1 (variant, flags, rom_dec, flags2, idle[6], port_dip[6], input map[48], rom_map[32])
//   header 96..103 = DIP bytes 0..7
reg         ioctl_wr = 0;
reg  [24:0] ioctl_addr = 0;
reg   [7:0] ioctl_dout = 0;
reg   [1:0] bn = 0;
reg   [2:0] gap = 0;
wire        sdram_ready;
reg   [7:0] game_var = 0, game_flags = 8'h90, game_flags2 = 0;
reg   [3:0] rom_dec = 0;
reg  [47:0] port_idle = 48'h00FF_FFFF_FFFF, port_dip = {6{8'h80}};
reg [383:0] in_map = 0;
reg [255:0] rom_map = {32{8'hFF}};
reg  [63:0] dip_sw = 64'h00000000_FFFFFFFF;
wire [23:0] lf_a = lf_q[55:32] + {22'd0, bn};
wire  [7:0] lf_b = lf_q[31 - 8*bn -: 8];
wire [23:0] img_a = lf_a - 24'd128;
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
        if (lf_a >= 24'd128) begin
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
        else if (lf_a == 24'd2)  rom_dec     <= lf_b[3:0];
        else if (lf_a == 24'd3)  game_flags2 <= lf_b;
        else if (lf_a < 24'd10)  port_idle[(lf_a - 24'd4)  * 8 +: 8] <= lf_b;
        else if (lf_a < 24'd16)  port_dip [(lf_a - 24'd10) * 8 +: 8] <= lf_b;
        else if (lf_a < 24'd64)  in_map   [(lf_a - 24'd16) * 8 +: 8] <= {2'b00, lf_b[5:0]};
        else if (lf_a < 24'd96)  rom_map  [(lf_a - 24'd64) * 8 +: 8] <= lf_b;
        else if (lf_a < 24'd104) dip_sw   [(lf_a - 24'd96) * 8 +: 8] <= lf_b;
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
    joy[12] = k[8]; joy[13] = k[10];                                 // L1 = Button 5, L2 = Button 6
endfunction
wire [15:0] joy0 = joy(k1), joy1 = joy(k2);
wire pause_cpu = s_menu[2];
assign paused = pause_cpu;
wire vblank;
wire [3:0] dir1, dir2;
ctl_joy4way jw1 (.clk(clk), .en(game_flags[0]), .in(joy0[3:0]), .out(dir1));
ctl_joy4way jw2 (.clk(clk), .en(game_flags[0]), .in(joy1[3:0]), .out(dir2));
wire coin1, coin2;
ctl_coin_impulse #(.PAUSE_MODE(1)) ci1 (.clk(clk), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]), .coin_raw(joy0[8]), .coin(coin1));
ctl_coin_impulse #(.PAUSE_MODE(1)) ci2 (.clk(clk), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]), .coin_raw(joy1[8]), .coin(coin2));
wire [35:0] ctl36;
ctl_ids ids (.joy0(joy0), .joy1(joy1), .kb(13'd0), .dir1(dir1), .dir2(dir2), .coin1(coin1), .coin2(coin2), .coin3(1'b0), .ctl(ctl36));
wire [63:0] ctl = {14'd0, joy1[5], joy1[4], joy0[5], joy0[4], joy1[13], joy1[12], joy1[7], joy1[6],
                   joy0[13], joy0[12], joy0[7], joy0[6], 1'b0, 1'b0, ctl36};
wire [47:0] in_ports;
ctl_port_map #(.NP(6), .IDW(6), .BASE_MODE(1)) port_map (
    .clk(clk), .idle(port_idle), .in_map(in_map), .dips(32'd0), .port_sel(port_dip),
    .dip_bytes(dip_sw), .dip_bit(144'd0), .ctl(ctl), .ovr_mask(48'd0), .ovr_val(48'd0), .ports(in_ports));

// ---- ROM in SDRAM (upstream ddr_rom unchanged, DDR3 replaced by sdram_bank) ----
wire        byte_en, byte_rdy, row_rdy;
reg         row_req = 0;
reg  [24:0] row_addr = 0;
wire [24:0] byte_addr;
wire [63:0] row_q;
wire  [7:0] byte_q;
wire        g_rd, g_we, g_busy, g_dout_ready;
wire [28:0] g_addr;
wire [63:0] g_din, g_dout;
wire  [7:0] g_be;
ddr_rom #(.ROW_INFL(1), .RAM_WR(1)) rom (
    .clk(clk), .ioctl_download(downloading), .ioctl_wr0(1'b0), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
    .ioctl_wait(),
    .row_req(row_req), .row_addr(row_addr), .row_q(row_q), .row_rdy(row_rdy),
    .byte_en(byte_en && !reset), .byte_addr(byte_addr), .byte_q(byte_q), .byte_rdy(byte_rdy),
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

// Chance Kun's voice ROM: the upstream byte port (req held until !busy), served from one cached SDRAM row
wire        sdr_req;
wire [19:0] sdr_addr;
reg  [16:0] have_row = 0;
reg         have_v = 0, row_wait = 0;
wire        sdr_hit = have_v && have_row == sdr_addr[19:3];
wire        sdr_busy = sdr_req && !sdr_hit;
wire  [7:0] sdr_data = row_q[sdr_addr[2:0] * 8 +: 8];
always @(posedge clk) begin
    row_req <= 0;
    if (reset) begin have_v <= 0; row_wait <= 0; end
    else if (row_wait) begin if (row_rdy) begin row_wait <= 0; have_v <= 1; end end
    else if (sdr_busy) begin
        row_req <= 1; row_wait <= 1; have_v <= 0; have_row <= sdr_addr[19:3];
        row_addr <= 25'h80000 + {5'd0, sdr_addr[19:3], 3'd0};
    end
end

// ---- board ----
wire ce_pix, hs, vs, hblank;
wire [7:0] r, g, b;
wire signed [15:0] raw_l, raw_r;
konami82_dispatcher board (
    .clk(clk), .reset(reset), .pause(pause_cpu), .variant(game_var), .rom_dec(rom_dec), .game_flags2(game_flags2),
    .rom_map(rom_map), .ce_pix(ce_pix),
    .in0(in_ports[0+:8]), .in1(in_ports[8+:8]), .in2(in_ports[16+:8]), .dsw0(in_ports[24+:8]), .dsw1(in_ports[32+:8]), .coin(in_ports[40+:8]),
    .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr0(ioctl_wr),
    .crt_flip(1'b0), .h_adj(4'd0), .v_adj(4'd0),
    .video_r(r), .video_g(g), .video_b(b), .video_hs(hs), .video_vs(vs), .video_hblank(hblank), .video_vblank(vblank),
    .audio_l(raw_l), .audio_r(raw_r),
    .sdr_req(sdr_req), .sdr_addr(sdr_addr), .sdr_data(sdr_data), .sdr_busy(sdr_busy),
    .hs_address(16'd0), .hs_data_in(8'd0), .hs_data_out(), .hs_write(1'b0),
    .nv_dl(1'b0), .nv_a(11'd0), .nv_q(),
    .ddr_en(byte_en), .ddr_a(byte_addr), .ddr_q(byte_q), .ddr_rdy(byte_rdy)
);

// ---- audio: remove DC, as MiSTer's sys/audio_out.sv does before the DAC. One-pole high-pass, ~7.5 Hz at 48 kHz ----
reg [9:0] adiv = 0;
always @(posedge clk) adiv <= adiv + 10'd1;
reg signed [15:0] mix_l = 0, mix_r = 0;                 // register the board mix before the filter (timing)
always @(posedge clk) begin mix_l <= raw_l; mix_r <= raw_r; end
k82_dcblock dcl (.clk(clk), .tick(&adiv), .x(mix_l), .y(audio_l));
k82_dcblock dcr (.clk(clk), .tick(&adiv), .x(mix_r), .y(audio_r));

// ---- video ----
// end-of-line word selects the scaler mode: 0 horizontal, 1 vertical (rotate ccw), 2 vertical (cw)
wire [23:0] slotw = !game_flags[4] ? 24'd0 : game_flags[7] ? (24'd2 << 13) : (24'd1 << 13);
pocket_vout vout (.clk(clk), .clk_vid(clk_vid), .ce_pix(ce_pix), .hblank(hblank), .vblank(vblank), .vs(vs),
    .rgb({r, g, b}), .slotw(slotw), .o_rgb(video_rgb), .o_de(video_de), .o_hs(video_hs), .o_vs(video_vs));

endmodule

module k82_dcblock (input wire clk, tick, input wire signed [15:0] x, output reg signed [15:0] y = 0);
    reg signed [15:0] x1 = 0;
    reg signed [27:0] acc = 0;                               // filter output with 10 fraction bits
    always @(posedge clk) if (tick) begin
        x1  <= x;
        acc <= acc - (acc >>> 10) + ((28'(x) - 28'(x1)) <<< 10);
    end
    wire signed [17:0] v = 18'(acc >>> 10);
    always @(posedge clk) y <= v > 18'sd32767 ? 16'sh7FFF : v < -18'sd32768 ? 16'sh8000 : v[15:0];
endmodule
