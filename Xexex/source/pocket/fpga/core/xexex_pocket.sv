// Xexex on BAZFRAME Pocket: JTFRAME game + SDRAM controller, BAZFRAME loader, video and controls.
// clk = 48 MHz (game and SDRAM). clk_vid = 8 MHz, the native pixel rate.
`default_nettype none
module xexex_pocket (
    input  wire        tgt_done,
    input  wire [2:0]  tgt_err,
    output wire        tgt_read,
    output wire [31:0] tgt_off, tgt_addr, tgt_len,
    input  wire        clk_74a, clk, clk_vid, pll_locked,
    input  wire        bridge_wr, input wire [31:0] bridge_addr, bridge_wr_data,
    input  wire        host_reset_n, allcomplete, inmenu,
    input  wire [15:0] cont1_key, cont2_key,
    output wire [23:0] video_rgb, output wire video_de, video_hs, video_vs,
    output wire signed [15:0] audio_l, audio_r,
    output wire [12:0] dram_a, output wire [1:0] dram_ba, inout wire [15:0] dram_dq,
    output wire [1:0]  dram_dqm, output wire dram_cke, dram_ras_n, dram_cas_n, dram_we_n
);
    // pixel enables: 8 and 16 MHz from 48
    reg [2:0] div = 0;
    reg pxl_cen = 0, pxl2_cen = 0;
    always @(posedge clk) begin
        div      <= div == 3'd5 ? 3'd0 : div + 3'd1;
        pxl_cen  <= div == 3'd5;
        pxl2_cen <= div == 3'd5 || div == 3'd2;
    end

    // resets
    reg [2:0] pr = 3'b111;
    always @(posedge clk) pr <= {pr[1:0], ~pll_locked};
    wire por = pr[2];
    wire downloading, sd_init;
    reg [1:0] hr = 0;
    always @(posedge clk) hr <= {hr[0], host_reset_n};
    reg [7:0] rcnt = 8'hff;
    always @(posedge clk)
        if (por || sd_init || downloading || !hr[1]) rcnt <= 8'hff;
        else if (rcnt != 0) rcnt <= rcnt - 8'd1;
    wire game_rst = rcnt != 0;

    // half-rate clock port (unused by this game, but the generated wrapper wants one)
    reg clk24 = 0;
    always @(posedge clk) clk24 <= ~clk24;

    // loader
    wire [21:0] ld_addr; wire [15:0] ld_data; wire [1:0] ld_ba; wire ld_we, prog_ack, prog_rdy;
    wire [25:0] ioctl_addr; wire [7:0] ioctl_dout; wire ioctl_wr, ioctl_ram;
    xexex_loader u_loader (
        .clk_74a(clk_74a), .clk(clk), .bridge_wr(bridge_wr), .bridge_addr(bridge_addr),
        .bridge_wr_data(bridge_wr_data), .allcomplete(allcomplete), .downloading(downloading),
        .prog_addr(ld_addr), .prog_data(ld_data), .prog_ba(ld_ba), .prog_we(ld_we),
        .prog_ack(prog_ack), .prog_rdy(prog_rdy),
        .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr(ioctl_wr), .ioctl_ram(ioctl_ram),
        .host_reset_n(host_reset_n), .tgt_done(tgt_done), .tgt_err(tgt_err), .tgt_read(tgt_read),
        .tgt_off(tgt_off), .tgt_addr(tgt_addr), .tgt_len(tgt_len), .overflow()
    );

    // controls: JTFRAME order {b2, b1, down, up, right, left}, active low
    function [5:0] joy(input [15:0] k);
        joy = ~{k[5], k[4], k[1], k[0], k[3], k[2]};
    endfunction
    wire [3:0] coin   = ~{2'b00, cont2_key[14], cont1_key[14]};
    wire [3:0] cab_1p = ~{2'b00, cont2_key[15], cont1_key[15]};

    wire [21:0] ba0_addr, ba1_addr, ba2_addr, ba3_addr;
    wire [3:0]  ba_rd, ba_wr, ba_ack, ba_dst, ba_dok, ba_rdy;
    wire [15:0] ba0_din, ba1_din, ba2_din, ba3_din, data_read;
    wire [1:0]  ba0_dsn, ba1_dsn, ba2_dsn, ba3_dsn;
    wire [7:0]  r, g, b;
    wire        lhbl, lvbl, hs, vs, dip_flip;

    jtxexex_game_sdram u_game (
        .rst(game_rst), .clk(clk), .rst24(game_rst), .clk24(clk24), 
        .rst96(game_rst), .clk96(clk),
        .pxl2_cen(pxl2_cen), .pxl_cen(pxl_cen),
        .red(r), .green(g), .blue(b), .LHBL(lhbl), .LVBL(lvbl), .HS(hs), .VS(vs),
        .cab_1p(cab_1p), .coin(coin),
        .joystick1(joy(cont1_key)), .joystick2(joy(cont2_key)), .joystick3(6'h3f), .joystick4(6'h3f),
        .dial_x(2'd0), .dial_y(2'd0),
        .joyana_l1(16'd0), .joyana_l2(16'd0), .joyana_l3(16'd0), .joyana_l4(16'd0),
        .joyana_r1(16'd0), .joyana_r2(16'd0), .joyana_r3(16'd0), .joyana_r4(16'd0),
        .snd_en(6'h3f), .snd_vol(8'h80), .status(32'd0), .dipsw(32'hffffffff),
        .dip_pause(~inmenu), .dip_test(1'b1), .service(1'b1), .tilt(1'b1), .dip_flip(dip_flip),
        .dip_fxlevel(2'b10), .gfx_en(4'hf), .debug_bus(8'd0), .debug_view(),
        .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr(ioctl_wr), .ioctl_rom(1'b0),
        .ioctl_ram(ioctl_ram), .ioctl_din(), .dwnld_busy(), .ioctl_cart(1'b0),
        .data_read(data_read),
        .ba0_addr(ba0_addr), .ba1_addr(ba1_addr), .ba2_addr(ba2_addr), .ba3_addr(ba3_addr),
        .ba_rd(ba_rd), .ba_wr(ba_wr), .ba_dst(ba_dst), .ba_dok(ba_dok), .ba_rdy(ba_rdy), .ba_ack(ba_ack),
        .ba0_din(ba0_din), .ba1_din(ba1_din), .ba2_din(ba2_din), .ba3_din(ba3_din),
        .ba0_dsn(ba0_dsn), .ba1_dsn(ba1_dsn), .ba2_dsn(ba2_dsn), .ba3_dsn(ba3_dsn),
        .prog_data(), .prog_rdy(1'b0), .prog_ack(1'b0), .prog_dst(1'b0), .prog_dok(1'b0),
        .prog_ba(), .prog_we(), .prog_rd(), .prog_mask(), .prog_addr(),
        .snd_left(audio_l), .snd_right(audio_r), .snd_vu(), .snd_peak(), .sample()
    );

    jtframe_board_sdram #(.SDRAMW(22), .MISTER(0)) u_sdram (
        .rst(por), .clk(clk), .init(sd_init), .prog_en(downloading),
        .ba0_addr(ba0_addr), .ba1_addr(ba1_addr), .ba2_addr(ba2_addr), .ba3_addr(ba3_addr),
        .burst_addr(22'd0), .burst_ba(2'd0), .burst_rd(1'b0), .burst_wr(1'b0), .burst_din(16'd0),
        .burst_ack(), .burst_rdy(), .burst_dst(), .burst_dok(),
        .ba_rd(ba_rd), .ba_wr(ba_wr),
        .ba0_din(ba0_din), .ba0_dsn(ba0_dsn), .ba1_din(ba1_din), .ba1_dsn(ba1_dsn),
        .ba2_din(ba2_din), .ba2_dsn(ba2_dsn), .ba3_din(ba3_din), .ba3_dsn(ba3_dsn),
        .ba_ack(ba_ack), .ba_rdy(ba_rdy), .ba_dst(ba_dst), .ba_dok(ba_dok), .dout(data_read),
        .prog_addr(ld_addr), .prog_data(ld_data), .prog_dsn(2'b00), .prog_ba(ld_ba),
        .prog_we(ld_we), .prog_rd(1'b0), .prog_dok(), .prog_rdy(prog_rdy), .prog_dst(), .prog_ack(prog_ack),
        .sdram_dq(dram_dq), .sdram_a(dram_a), .sdram_dqml(dram_dqm[0]), .sdram_dqmh(dram_dqm[1]),
        .sdram_nwe(dram_we_n), .sdram_ncas(dram_cas_n), .sdram_nras(dram_ras_n), .sdram_ncs(),
        .sdram_ba(dram_ba), .sdram_cke(dram_cke)
    );

    wire [23:0] o_rgb; wire o_de, o_hs, o_vs;
    pocket_vout u_vout (
        .clk(clk), .clk_vid(clk_vid), .ce_pix(pxl_cen), .hblank(~lhbl), .vblank(~lvbl), .vs(vs),
        .rgb({r, g, b}), .slotw(24'd0), .o_rgb(o_rgb), .o_de(o_de), .o_hs(o_hs), .o_vs(o_vs)
    );
    assign video_rgb = o_rgb, video_de = o_de, video_hs = o_hs, video_vs = o_vs;
endmodule
`default_nettype wire
