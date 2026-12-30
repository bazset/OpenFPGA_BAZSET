//============================================================================
//  board_template.sv - TehkanZ80 board template (NOT in files.qip, never compiled).
//  Copyright (C) 2026 Rodimus
//
//  Boards never instantiate a CPU, sound chip, ROM store or board RAM. Drive the pool ports. Copy this file to start a board.
//  Pools: rtl/tehkanz80_dispatcher.sv (chip_pool_pkg slots, Shared ROM blocks, Shared RAM pool rpool, block map there).
//  Boards go in rtl/boards/<board>/; replace the board's tie-off in the dispatcher. Keep only the pool ports the
//  board's slot list in the dispatcher names (z80_0 main, z80_1 sub, z80_2 sound, ...).
//  ROM: rom0 = store port A, rom1 = store port B (packed per set; region bases in rbase, 24 bits per
//  tools/gen_mra.py REGION_ORDER slot), prom = colour PROM block, rows_* = 8 DDR3 row clients (dispatcher rom_rows: tile layers, sprites,
//  CPU bank windows), ddr_byte_* = DDR3 byte port (samples).
//  CRT Flip is mandatory: crt_flip mirrors the picture 180 degrees inside the board (HDMI follows).
//  ym3526_0 is a TYPE 2 OPL (YM3526 / YM3812 at run time): the dispatcher sets its .opl2 from the variant; leave it 0.
//============================================================================

module board_template
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    output logic        ce_pix,

    input  logic [63:0] in_ports,
    input  logic  [7:0] sub_var,
    input  logic  [7:0] crypt_id,
    input  logic [287:0] rbase,

    output chip_pool_pkg::z80sed_i_t z80_0_i,
    input  chip_pool_pkg::z80sed_o_t z80_0_o,
    output chip_pool_pkg::z80sed_i_t z80_1_i,
    input  chip_pool_pkg::z80sed_o_t z80_1_o,
    output chip_pool_pkg::z80sed_i_t z80_2_i,
    input  chip_pool_pkg::z80sed_o_t z80_2_o,
    output chip_pool_pkg::ay8910_i_t ay8910_0_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_0_o,
    output chip_pool_pkg::ay8910_i_t ay8910_1_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_1_o,
    output chip_pool_pkg::ay8910_i_t ay8910_2_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_2_o,
    output chip_pool_pkg::sn76489_i_t sn76489_0_i,
    input  chip_pool_pkg::sn76489_o_t sn76489_0_o,
    output chip_pool_pkg::sn76489_i_t sn76489_1_i,
    input  chip_pool_pkg::sn76489_o_t sn76489_1_o,
    output chip_pool_pkg::sn76489_i_t sn76489_2_i,
    input  chip_pool_pkg::sn76489_o_t sn76489_2_o,
    output chip_pool_pkg::ym3526_i_t ym3526_0_i,
    input  chip_pool_pkg::ym3526_o_t ym3526_0_o,
    output chip_pool_pkg::ym3526_i_t ym3526_1_i,
    input  chip_pool_pkg::ym3526_o_t ym3526_1_o,
    output chip_pool_pkg::ym2608_i_t ym2608_0_i,
    input  chip_pool_pkg::ym2608_o_t ym2608_0_o,
    output chip_pool_pkg::ym2203sv_i_t ym2203_1_i,
    input  chip_pool_pkg::ym2203sv_o_t ym2203_1_o,
    output chip_pool_pkg::msm5205_i_t msm5205_0_i,
    input  chip_pool_pkg::msm5205_o_t msm5205_0_o,
    output chip_pool_pkg::msm5205_i_t msm5205_1_i,
    input  chip_pool_pkg::msm5205_o_t msm5205_1_o,
    output chip_pool_pkg::z80ctc_i_t z80ctc_0_i,
    input  chip_pool_pkg::z80ctc_o_t z80ctc_0_o,
    output chip_pool_pkg::z80ctc_i_t z80ctc_1_i,
    input  chip_pool_pkg::z80ctc_o_t z80ctc_1_o,
    output chip_pool_pkg::z80pio_i_t z80pio_0_i,
    input  chip_pool_pkg::z80pio_o_t z80pio_0_o,
    output chip_pool_pkg::sega_315_5018_i_t sega_315_5018_0_i,
    input  chip_pool_pkg::sega_315_5018_o_t sega_315_5018_0_o,
    output chip_pool_pkg::sega_decrypt_i_t sega_decrypt_0_i,
    input  chip_pool_pkg::sega_decrypt_o_t sega_decrypt_0_o,

    output logic [16:0] rom0_a,
    input  logic  [7:0] rom0_d,
    output logic [16:0] rom1_a,
    input  logic  [7:0] rom1_d,
    output logic  [9:0] prom_a,
    input  logic  [7:0] prom_d,

    output logic  [7:0]       rows_req,
    output logic  [7:0][24:0] rows_addr,
    input  logic  [7:0]       rows_gnt,
    input  logic  [7:0]       rows_rdy,
    input  logic [63:0]       rows_q,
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

    output ram_pool_pkg::pram_i_t [16:0] pr_i,
    input  ram_pool_pkg::pram_o_t [16:0] pr_o
);

assign z80_0_i = '0;
assign z80_1_i = '0;
assign z80_2_i = '0;
assign ay8910_0_i = '0;
assign ay8910_1_i = '0;
assign ay8910_2_i = '0;
assign sn76489_0_i = '0;
assign sn76489_1_i = '0;
assign sn76489_2_i = '0;
assign ym3526_0_i = '0;
assign ym3526_1_i = '0;
assign ym2608_0_i = '0;
assign ym2203_1_i = '0;
assign msm5205_0_i = '0;
assign msm5205_1_i = '0;
assign z80ctc_0_i = '0;
assign z80ctc_1_i = '0;
assign z80pio_0_i = '0;
assign sega_315_5018_0_i = '0;
assign sega_decrypt_0_i = '0;
assign ce_pix        = 1'b0;
assign rom0_a        = '0;
assign rom1_a        = '0;
assign prom_a        = '0;
assign video_r       = 8'd0;
assign video_g       = 8'd0;
assign video_b       = 8'd0;
assign video_hs      = 1'b0;
assign video_vs      = 1'b0;
assign video_hblank  = 1'b1;
assign video_vblank  = 1'b1;
assign audio         = 16'sd0;
assign hs_data_out   = 8'd0;
assign rows_req      = '0;
assign rows_addr     = '0;
assign ddr_byte_en   = 1'b0;
assign ddr_byte_addr = 25'd0;
assign pr_i          = '0;

endmodule
