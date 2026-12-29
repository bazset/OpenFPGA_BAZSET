//============================================================================
//  board_template.sv - Capcom6809 board template (NOT in files.qip, never compiled).
//  Copyright (C) 2026 Rodimus
//
//  Boards never instantiate a CPU, sound chip, ROM store or board RAM. Drive the pool ports. Copy this file to start a board.
//  Pools: rtl/capcom6809_dispatcher.sv (chip_pool_pkg slots, Shared ROM blocks, Shared RAM pool rpool B0-B9).
//  Boards go in rtl/boards/<board>/; replace the board's tie-off in the dispatcher (keep only the slots it uses).
//  Slots: m6809_0 main MC6809 (all), m6809_1 sound MC6809 (sonson), z80r_0 sound Z80 (gng, srumbler),
//  ym2203_0 / _1 (gng, srumbler), ay8910_0 / _1 (sonson).
//  ROM: rom0 = PRG store port B (main CPU), rom1 = PRG port A (sound CPU), rom2 / rom3 = PROM block ports B / A;
//  role bases from rom_base (7 x 24 bits: 0 MAIN, 1 SND, 2 PROM, 3 CHR, 4 TILE, 5 SPR, 6 MAIN_DDR; 0xFFFFFF = none).
//  Video: every board drives the ONE shared tile / sprite engine (rtl/dispatcher/capvid_engine.sv, protocol in
//  capvid_pkg.sv) through cv_i / cv_o; the engine owns rom_rows client 0 (graphics rows).
//  DDR3 (ROM_DDR = 1): rr_* client 1 = CPU program rows (client 0 is the engine's), ddr_byte_* bytes; index-0 offsets.
//  CRT Flip is mandatory: crt_flip mirrors the picture 180 degrees inside the board (HDMI follows).
//============================================================================

module board_template
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic  [7:0] variant,
    input  logic [167:0] rom_base,
    output logic        ce_pix,

    input  logic [47:0] in_ports,

    output chip_pool_pkg::m6809_i_t    m6809_0_i,
    input  chip_pool_pkg::m6809_o_t    m6809_0_o,
    output chip_pool_pkg::m6809_i_t    m6809_1_i,
    input  chip_pool_pkg::m6809_o_t    m6809_1_o,
    output chip_pool_pkg::z80r_i_t     z80r_0_i,
    input  chip_pool_pkg::z80r_o_t     z80r_0_o,
    output chip_pool_pkg::ym2203sv_i_t ym2203_0_i,
    input  chip_pool_pkg::ym2203sv_o_t ym2203_0_o,
    output chip_pool_pkg::ym2203sv_i_t ym2203_1_i,
    input  chip_pool_pkg::ym2203sv_o_t ym2203_1_o,
    output chip_pool_pkg::ay8910_i_t   ay8910_0_i,
    input  chip_pool_pkg::ay8910_o_t   ay8910_0_o,
    output chip_pool_pkg::ay8910_i_t   ay8910_1_i,
    input  chip_pool_pkg::ay8910_o_t   ay8910_1_o,

    output logic [16:0] rom0_a,
    input  logic  [7:0] rom0_d,
    output logic [16:0] rom1_a,
    input  logic  [7:0] rom1_d,
    output logic  [9:0] rom2_a,
    input  logic  [7:0] rom2_d,
    output logic  [9:0] rom3_a,
    input  logic  [7:0] rom3_d,

    output capvid_pkg::capvid_i_t cv_i,
    input  capvid_pkg::capvid_o_t cv_o,

    output logic  [1:0] rr_req,         // DDR3 rows through the dispatcher's rom_rows: [1] CPU program ([0] = engine)
    output logic [1:0][24:0] rr_addr,
    input  logic  [1:0] rr_gnt,
    input  logic  [1:0] rr_rdy,
    input  logic [63:0] rr_q,
    output logic        ddr_byte_en,
    output logic [24:0] ddr_byte_addr,
    input  logic  [7:0] ddr_byte_q,
    input  logic        ddr_byte_rdy,

    input  logic        crt_flip,
    input  logic  [3:0] h_adj,
    input  logic  [3:0] v_adj,

    output logic  [7:0] video_r,
    output logic  [7:0] video_g,
    output logic  [7:0] video_b,
    output logic        video_hs,
    output logic        video_vs,
    output logic        video_hblank,
    output logic        video_vblank,

    output logic signed [15:0] audio,

    input  logic [15:0] hs_address,
    input  logic  [7:0] hs_data_in,
    output logic  [7:0] hs_data_out,
    input  logic        hs_write,

    output ram_pool_pkg::pram_i_t [9:0] pr_i,
    input  ram_pool_pkg::pram_o_t [9:0] pr_o
);

assign ce_pix        = 1'b0;
assign m6809_0_i     = '0;
assign m6809_1_i     = '0;
assign z80r_0_i      = '0;
assign ym2203_0_i    = '0;
assign ym2203_1_i    = '0;
assign ay8910_0_i    = '0;
assign ay8910_1_i    = '0;
assign rom0_a        = '0;
assign rom1_a        = '0;
assign rom2_a        = '0;
assign rom3_a        = '0;
assign cv_i          = '0;
assign video_r       = 8'd0;
assign video_g       = 8'd0;
assign video_b       = 8'd0;
assign video_hs      = 1'b0;
assign video_vs      = 1'b0;
assign video_hblank  = 1'b1;
assign video_vblank  = 1'b1;
assign audio         = 16'sd0;
assign hs_data_out   = 8'd0;
assign rr_req        = '0;
assign rr_addr       = '0;
assign ddr_byte_en   = 1'b0;
assign ddr_byte_addr = 25'd0;
assign pr_i          = '0;

endmodule
