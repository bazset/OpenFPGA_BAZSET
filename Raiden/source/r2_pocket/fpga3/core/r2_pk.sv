`default_nettype wire
// SPDX-License-Identifier: GPL-3.0-or-later
// BAZFRAME Pocket: Raiden II / Raiden DX. 80 MHz. Game logic: Arcade-Raiden2_MiSTer by Umberto Parisi (rmonic79).
module r2_pk(
    input             clk_sys, pll_locked, host_reset_n, host_done, in_menu,
    input             lf_empty,
    input      [56:0] lf_q,          // {byte address, 32-bit word, first byte in [31:24]}
    output reg        lf_rd = 0,
    input      [31:0] k1, k2,
    inout      [15:0] dram_dq,
    output     [12:0] dram_a,
    output     [ 1:0] dram_ba, dram_dqm,
    output            dram_cke, dram_ras_n, dram_cas_n, dram_we_n, dram_clk,
    output     [21:16] cram_a,
    inout      [15:0] cram_dq,
    output            cram_adv_n, cram_ce_n, cram_oe_n, cram_we_n,
    output            ce_pix, video_hs, video_vs, video_hblank, video_vblank,
    output     [23:0] video_rgb,
    output signed [15:0] audio,
    output            pause_cpu
);
// loader: 4 header bytes {board, 0, 0, 0}, then the MRA index-0 image
reg        board_dx = 0, ioctl_download = 1, ioctl_wr = 0;
reg [26:0] ioctl_addr = 0, l_base = 0;
reg [15:0] ioctl_dout = 0;
wire       ioctl_wait, sdram_ready;
reg  [ 2:0] st = 0;
reg  [31:0] l_data = 0;
reg         l_half = 0;
reg  [15:0] idle = 0;
always @(posedge clk_sys) begin
    lf_rd <= 0; ioctl_wr <= 0;
    if (!pll_locked) begin st <= 0; ioctl_download <= 1; end
    else case (st)
        0: if (!lf_empty && !lf_rd && sdram_ready) begin
                lf_rd <= 1; l_data <= lf_q[31:0]; l_base <= {2'd0, lf_q[56:32]}; l_half <= 0; ioctl_download <= 1; idle <= 0;
                if (lf_q[56:32] == 0) board_dx <= lf_q[24]; else st <= 1;
           end else if (lf_empty && host_done && !ioctl_wait) begin
                if (&idle) ioctl_download <= 0; else idle <= idle + 1'd1;
           end
        1: if (!ioctl_wait && !ioctl_wr) begin
                ioctl_wr   <= 1;
                ioctl_addr <= l_base - 27'd4 + (l_half ? 27'd2 : 27'd0);
                ioctl_dout <= l_half ? {l_data[7:0], l_data[15:8]} : {l_data[23:16], l_data[31:24]};
                st <= 2;
           end
        2: st <= 3;
        3: if (l_half) st <= 0; else begin l_half <= 1; st <= 1; end
        default: st <= 0;
    endcase
end

reg [21:0] hold = 22'h3FFFFF;
reg reset = 1;
always @(posedge clk_sys) begin
    if (!pll_locked || !host_reset_n || ioctl_download) hold <= 22'h3FFFFF;
    else if (hold != 0) hold <= hold - 1'd1;
    reset <= hold != 0;
end

reg paused = 0, vb_q = 0;
always @(posedge clk_sys) begin vb_q <= video_vblank; if (video_vblank && !vb_q) paused <= in_menu; end
assign pause_cpu = paused;

// joystick bits used by the upstream mapping: 0 R, 1 L, 2 D, 3 U, 4 fire, 5 bomb, 10 start, 11 coin
function [15:0] joy(input [31:0] k);
    joy = {4'd0, k[14], k[15], 4'd0, k[5], k[4], k[0], k[1], k[2], k[3]};
endfunction

wire [23:0] ma, sa, ta, spa;
wire        mr, sr, tr, spr, mrdy, srdy, tv, spv, ook, ook2;
wire [15:0] md, sd;
wire [31:0] td, spd;
wire [ 2:0] tk;
wire [18:0] oa, oa2;
wire [ 7:0] od, od2;
wire signed [15:0] al, ar;
assign audio = 16'(($signed({al[15], al}) + $signed({ar[15], ar})) >>> 1);

r2_core core (
    .clk_sys(clk_sys), .reset(reset), .video_reset(!pll_locked), .board_dx(board_dx), .pause_in(paused),
    .ioctl_download(ioctl_download), .ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
    .joy0(joy(k1)), .joy1(joy(k2)),
    .game_main_addr(ma), .game_main_req(mr), .game_main_data(md), .game_main_ready(mrdy),
    .game_sub_addr(sa), .game_sub_req(sr), .game_sub_data(sd), .game_sub_ready(srdy),
    .game_tile_addr(ta), .game_tile_req(tr), .game_tile_kind(tk), .game_tile_data(td), .game_tile_valid(tv),
    .arb_spr_addr(spa), .arb_spr_req(spr), .arb_spr_data(spd), .arb_spr_valid(spv),
    .oki_rom_addr(oa), .oki_rom_data(od), .oki_rom_ok(ook), .oki2_rom_addr(oa2), .oki2_rom_data(od2), .oki2_rom_ok(ook2),
    .o_ce_pix(ce_pix), .o_hblank(video_hblank), .o_vblank(video_vblank), .o_hs(video_hs), .o_vs(video_vs), .o_rgb(video_rgb),
    .audio_l(al), .audio_r(ar));

r2_mem mem (
    .clk(clk_sys), .pll_locked(pll_locked), .sdram_ready(sdram_ready),
    .dram_dq(dram_dq), .dram_a(dram_a), .dram_ba(dram_ba), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n), .dram_clk(dram_clk),
    .cram_a(cram_a), .cram_dq(cram_dq), .cram_adv_n(cram_adv_n), .cram_ce_n(cram_ce_n), .cram_oe_n(cram_oe_n), .cram_we_n(cram_we_n),
    .ioctl_download(ioctl_download), .ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wait(ioctl_wait),
    .tile_byte_addr(ta), .tile_req(tr), .gfx_kind(tk), .tile_data(td), .tile_valid(tv),
    .main_addr(ma), .sub_addr(sa), .main_req(mr), .sub_req(sr), .main_data(md), .sub_data(sd), .main_ready(mrdy), .sub_ready(srdy),
    .oki_addr(oa), .oki_data(od), .oki_ok(ook), .oki2_addr(oa2), .oki2_data(od2), .oki2_ok(ook2),
    .spr_addr(spa), .spr_req(spr), .spr_data(spd), .spr_valid(spv));
endmodule
