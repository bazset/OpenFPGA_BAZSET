// BAZFRAME Pocket: Seibu Dynamite Duke multicore. 48 MHz system clock.
// Game logic: TomSVR's jtdynduke on JTFRAME (GPL-3); SDRAM controller: jtframe_sdram64.
module dd_core(
    input             clk_sys,
    input             pll_locked,
    input             host_reset_n,
    input             host_done,
    input             in_menu,
    // ROM loader FIFO: {byte address[24:0], 32-bit word, first byte in [31:24]}
    input             lf_empty,
    input      [56:0] lf_q,
    output reg        lf_rd,
    input      [31:0] k1, k2,
    // SDRAM
`ifdef VERILATOR
    input      [15:0] dram_dq,
    output     [15:0] dram_din,
`else
    inout      [15:0] dram_dq,
`endif
    output     [12:0] dram_a,
    output     [ 1:0] dram_ba, dram_dqm,
    output            dram_cke, dram_ras_n, dram_cas_n, dram_we_n,
    // video / audio
    output            ce_pix,
    output            video_hs, video_vs, video_hblank, video_vblank,
    output     [23:0] video_rgb,
    output signed [15:0] AUDIO_L,
    output            pause_cpu
);
localparam AW = 22;

// ---- clock enables: 12 MHz and 6 MHz ----
reg [2:0] div = 0;
reg pxl2_cen = 0, pxl_cen = 0;
always @(posedge clk_sys) begin
    div      <= div + 3'd1;
    pxl2_cen <= div[1:0] == 2'd3;
    pxl_cen  <= div      == 3'd7;
end

reg por = 1;
reg [7:0] porcnt = 0;
always @(posedge clk_sys) begin
    if (!pll_locked) begin porcnt <= 0; por <= 1; end
    else if (porcnt != 8'hff) porcnt <= porcnt + 8'd1;
    else por <= 0;
end

// ---- loader ----
// Four header bytes go through the game's byte port; the image is written 16 bits at a time
// so it keeps up with the APF bridge, which cannot be paused.
wire        sdr_init, prog_ack, prog_rdy, prog_dst, prog_dok;
reg         loaded = 0;
reg  [ 3:0] st = 0;
reg  [26:0] l_addr = 0;
reg  [31:0] l_data = 0;
reg         ioctl_wr = 0;
reg  [25:0] ioctl_addr = 0;
reg  [ 7:0] ioctl_dout = 0;
reg         l_wr = 0, l_half = 0;
reg  [AW-1:0] l_paddr = 0;
reg  [15:0] l_din = 0;
reg  [ 1:0] l_ba = 0;
reg  [ 1:0] hcnt = 0;
reg  [ 7:0] idle = 0;

wire [26:0] img = l_addr - 27'd4 + (l_half ? 27'd2 : 27'd0);
wire [ 1:0] img_ba = img >= 27'h300000 ? 2'd3 : img >= 27'h100000 ? 2'd2 : img >= 27'h080000 ? 2'd1 : 2'd0;
wire [26:0] img_base = img_ba == 3 ? 27'h300000 : img_ba == 2 ? 27'h100000 : img_ba == 1 ? 27'h080000 : 27'd0;
wire [26:0] img_off = img - img_base;

wire ioctl_rom = !loaded;

always @(posedge clk_sys) begin
    lf_rd    <= 0;
    ioctl_wr <= 0;
    if (por) begin
        st <= 0; l_wr <= 0; loaded <= 0;
    end else case (st)
        0: if (!sdr_init) begin
            if (!lf_empty && !lf_rd) begin
                l_addr <= {2'd0, lf_q[56:32]};
                l_data <= lf_q[31:0];
                lf_rd  <= 1;
                l_half <= 0;
                loaded <= 0;
                idle   <= 0;
                hcnt   <= 0;
                st     <= lf_q[56:32] == 0 ? 4'd1 : 4'd4;
            end else if (host_done) begin
                if (idle == 8'hff) loaded <= 1; else idle <= idle + 8'd1;
            end
        end
        // header bytes
        1: begin
            ioctl_addr <= {24'd0, hcnt};
            ioctl_dout <= hcnt == 0 ? l_data[31:24] : hcnt == 1 ? l_data[23:16] : hcnt == 2 ? l_data[15:8] : l_data[7:0];
            ioctl_wr   <= 1;
            st <= 2;
        end
        2: st <= 3;
        3: begin hcnt <= hcnt + 2'd1; st <= hcnt == 3 ? 4'd0 : 4'd1; end
        // image word
        4: begin
            l_paddr <= img_off[AW:1];
            l_ba    <= img_ba;
            l_din   <= l_half ? {l_data[7:0], l_data[15:8]} : {l_data[23:16], l_data[31:24]};
            l_wr    <= 1;
            st      <= 5;
        end
        5: if (prog_ack) begin l_wr <= 0; st <= 6; end
        6: if (prog_rdy) begin
            l_half <= 1;
            st     <= l_half ? 4'd0 : 4'd4;
        end
        default: st <= 0;
    endcase
end

// ---- game ----
reg rst = 1;
reg [15:0] rcnt = 0;
always @(posedge clk_sys) begin
    if (por || !loaded || !host_reset_n) begin rcnt <= 0; rst <= 1; end
    else if (rcnt != 16'hffff) rcnt <= rcnt + 16'd1;
    else rst <= 0;
end

// Pocket keys: 0 up, 1 down, 2 left, 3 right, 4 A, 5 B, 6 X, 14 select, 15 start. Game inputs are active low.
function automatic [6:0] joy(input [31:0] k);
    joy = ~{k[6], k[5], k[4], k[0], k[1], k[2], k[3]};
endfunction
wire [3:0] coin   = {2'b11, ~k2[14], ~k1[14]};
wire [3:0] cab_1p = {2'b11, ~k2[15], ~k1[15]};
assign pause_cpu = in_menu;

wire [AW-1:0] ba0_addr, ba1_addr, ba2_addr, ba3_addr, g_paddr;
wire [ 3:0] ba_rd, ba_wr, ba_ack, ba_dst, ba_dok, ba_rdy;
wire [15:0] ba0_din, ba1_din, ba2_din, ba3_din, data_read;
wire [ 1:0] ba0_dsn, ba1_dsn, ba2_dsn, ba3_dsn;
wire [ 3:0] red, green, blue;
wire LHBL, LVBL, HS, VS;
wire signed [15:0] snd;

jtdynduke_game_sdram u_game(
    .rst(rst), .clk(clk_sys), .rst24(rst), .clk24(clk_sys), .rst96(rst), .clk96(clk_sys),
    .pxl2_cen(pxl2_cen), .pxl_cen(pxl_cen),
    .red(red), .green(green), .blue(blue), .LHBL(LHBL), .LVBL(LVBL), .HS(HS), .VS(VS),
    .cab_1p(cab_1p), .coin(coin),
    .joystick1(joy(k1)), .joystick2(joy(k2)), .joystick3(7'h7f), .joystick4(7'h7f),
    .dial_x(2'd0), .dial_y(2'd0),
    .joyana_l1(16'd0), .joyana_l2(16'd0), .joyana_l3(16'd0), .joyana_l4(16'd0),
    .joyana_r1(16'd0), .joyana_r2(16'd0), .joyana_r3(16'd0), .joyana_r4(16'd0),
    .snd_en(6'h3f), .snd_vol(8'h80), .snd(snd), .sample(), .snd_vu(), .snd_peak(),
    .status(32'd0), .dipsw(32'hfffff7ff), .dip_pause(!pause_cpu), .dip_test(1'b1),
    .service(1'b1), .tilt(1'b1), .dip_flip(), .dip_fxlevel(2'd0),
    .gfx_en(4'hf), .debug_bus(8'd0), .debug_view(),
    .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr(ioctl_wr),
    .ioctl_rom(ioctl_rom), .ioctl_ram(1'b0), .ioctl_cart(1'b0), .dwnld_busy(),
    .data_read(data_read),
    .ba0_addr(ba0_addr), .ba1_addr(ba1_addr), .ba2_addr(ba2_addr), .ba3_addr(ba3_addr),
    .ba_rd(ba_rd), .ba_wr(ba_wr), .ba_dst(ba_dst), .ba_dok(ba_dok), .ba_rdy(ba_rdy), .ba_ack(ba_ack),
    .ba0_din(ba0_din), .ba1_din(ba1_din), .ba2_din(ba2_din), .ba3_din(ba3_din),
    .ba0_dsn(ba0_dsn), .ba1_dsn(ba1_dsn), .ba2_dsn(ba2_dsn), .ba3_dsn(ba3_dsn),
    .prog_data(), .prog_rdy(1'b0), .prog_ack(1'b0), .prog_dst(1'b0), .prog_dok(1'b0),
    .prog_ba(), .prog_we(), .prog_rd(), .prog_mask(), .prog_addr()
);

// ---- SDRAM ----
wire rfsh, nc_rfsh;
wire c_cs, c_ras, c_cas, c_we;
jtframe_frac_cen #(.WC(11)) u_rfsh(.clk(clk_sys), .n(11'd1), .m(11'd1536), .cen({nc_rfsh, rfsh}), .cenb());

jtframe_sdram64 #(
    .AW(AW), .BA0_LEN(32), .BA1_LEN(32), .BA2_LEN(32), .BA3_LEN(32), .PROG_LEN(32),
    .BA0_AUTOPRECH(0), .BA1_AUTOPRECH(0), .BA2_AUTOPRECH(0), .BA3_AUTOPRECH(0),
    .MISTER(0), .HF(0), .SHIFTED(0)
) u_sdram(
    .rst(por), .clk(clk_sys), .init(sdr_init),
    .ba0_addr(ba0_addr), .ba1_addr(ba1_addr), .ba2_addr(ba2_addr), .ba3_addr(ba3_addr),
    .rd(loaded ? ba_rd : 4'd0), .wr(loaded ? ba_wr : 4'd0),
    .ba0_din(ba0_din), .ba0_dsn(ba0_dsn), .ba1_din(ba1_din), .ba1_dsn(ba1_dsn),
    .ba2_din(ba2_din), .ba2_dsn(ba2_dsn), .ba3_din(ba3_din), .ba3_dsn(ba3_dsn),
    .rdy(ba_rdy), .ack(ba_ack), .dok(ba_dok), .dst(ba_dst), .dout(data_read),
    .prog_en(!loaded), .prog_addr(l_paddr), .prog_ba(l_ba), .prog_rd(1'b0), .prog_wr(l_wr),
    .prog_din(l_din), .prog_dsn(2'b00),
    .prog_rdy(prog_rdy), .prog_dst(prog_dst), .prog_dok(prog_dok), .prog_ack(prog_ack),
    .rfsh(rfsh),
    .sdram_dq(dram_dq),
`ifdef VERILATOR
    .sdram_din(dram_din),
`endif
    .sdram_a(dram_a), .sdram_dqml(dram_dqm[0]), .sdram_dqmh(dram_dqm[1]),
    .sdram_ba(dram_ba), .sdram_nwe(c_we), .sdram_ncas(c_cas), .sdram_nras(c_ras),
    .sdram_ncs(c_cs), .sdram_cke(dram_cke)
);

// the Pocket has no SDRAM chip select: turn deselected cycles into NOPs
assign dram_ras_n = c_cs | c_ras;
assign dram_cas_n = c_cs | c_cas;
assign dram_we_n  = c_cs | c_we;

assign ce_pix       = pxl_cen;
assign video_hs     = HS;
assign video_vs     = VS;
assign video_hblank = !LHBL;
assign video_vblank = !LVBL;
assign video_rgb    = {{2{red}}, {2{green}}, {2{blue}}};
assign AUDIO_L      = snd;
endmodule
