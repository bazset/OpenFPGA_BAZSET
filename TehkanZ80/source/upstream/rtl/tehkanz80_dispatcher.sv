//============================================================================
//  tehkanz80_dispatcher - TehkanZ80 shared pools and board select
//  Copyright (C) 2026 Rodimus
//============================================================================

module tehkanz80_dispatcher #(
    parameter int CFG_AT = 84
)
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic  [7:0] variant,
    input  logic  [7:0] core_byte,
    input  logic  [7:0] game_flags2,
    output logic        ce_pix,

    input  logic [63:0] in_ports,
    input  logic [31:0] trk,            // tehkanwc trackballs {P2 Y, P2 X, P1 Y, P1 X}

    input  logic [24:0] ioctl_addr,
    input  logic  [7:0] ioctl_dout,
    input  logic        ioctl_wr0,
    input  logic        ioctl_wr1,

    output logic        ddr_row_req,
    output logic [24:0] ddr_row_addr,
    input  logic [63:0] ddr_row_q,
    input  logic        ddr_row_rdy,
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

    output logic signed [15:0] audio_l,
    output logic signed [15:0] audio_r,

    input  logic [15:0] hs_address,
    input  logic  [7:0] hs_data_in,
    output logic  [7:0] hs_data_out,
    input  logic        hs_write
);

wire is_sj  = variant == 8'd1;  // senjyo
wire is_bj  = variant == 8'd2;  // bombjack
wire is_cal = variant == 8'd3;  // calorie
wire is_twc = variant == 8'd4;  // tehkanwc
wire is_sol = variant == 8'd5;  // solomon
wire is_tec = variant == 8'd6;  // tecmo
wire is_pb  = variant == 8'd7;  // pbaction
wire is_wc  = variant == 8'd9;  // wc90
wire is_wcb = variant == 8'd10; // wc90b
wire is_wcx = is_wc | is_wcb;   // the wc90 board (both modes)
wire is_lv  = variant == 8'd11; // lvcards

/////////////////////////////  Game config (index 1 from CFG_AT)  /////////////////////////////

//   [0] board sub-variant, [1] decryption id, then 3 bytes per region slot (tools/gen_mra.py REGION_ORDER)
localparam int CFG_N  = 38;
localparam int RSLOTS = 12;

logic  [7:0] cfg [CFG_N];
logic  [7:0] sub_var, crypt_id;
logic [RSLOTS*24-1:0] rbase;

localparam [24:0] CFG_A = CFG_AT[24:0];
localparam [24:0] CFG_NA = CFG_N[24:0];
logic [24:0] cfg_off;
assign cfg_off = ioctl_addr - CFG_A;

always_ff @(posedge clk) begin
    if (ioctl_wr1 && ioctl_addr >= CFG_A && cfg_off < CFG_NA)
        cfg[cfg_off[5:0]] <= ioctl_dout;
end

assign sub_var  = cfg[0];
assign crypt_id = cfg[1];

genvar rs;
generate
    for (rs = 0; rs < RSLOTS; rs = rs + 1) begin : g_rbase
        assign rbase[rs*24 +: 24] = {cfg[2 + rs*3 + 2], cfg[2 + rs*3 + 1], cfg[2 + rs*3]};
    end
endgenerate

/////////////////////////////  Shared CPU / sound chip pool  /////////////////////////////

// z80_0: sj main CPU, bj main CPU, cal main CPU, twc main CPU, sol main CPU, tec main CPU, pb main CPU, wc main CPU, wcb main CPU, lv main CPU
chip_pool_pkg::z80sed_i_t z80_0_i, sj_z80_0_i, bj_z80_0_i, cal_z80_0_i, twc_z80_0_i, sol_z80_0_i, tec_z80_0_i, pb_z80_0_i, wc_z80_0_i, lv_z80_0_i;
chip_pool_pkg::z80sed_o_t z80_0_o;
assign z80_0_i = is_sj ? sj_z80_0_i : is_bj ? bj_z80_0_i : is_cal ? cal_z80_0_i : is_twc ? twc_z80_0_i : is_sol ? sol_z80_0_i : is_tec ? tec_z80_0_i : is_pb ? pb_z80_0_i : is_wcx ? wc_z80_0_i : is_lv ? lv_z80_0_i : '0;
t80sv_z80sed z80_0 (.clk(clk), .i(z80_0_i), .o(z80_0_o));

// z80_1: twc sub CPU, pb pbactiont display CPU, wc sub CPU, wcb sub CPU
chip_pool_pkg::z80sed_i_t z80_1_i, twc_z80_1_i, pb_z80_1_i, wc_z80_1_i;
chip_pool_pkg::z80sed_o_t z80_1_o;
assign z80_1_i = is_twc ? twc_z80_1_i : is_pb ? pb_z80_1_i : is_wcx ? wc_z80_1_i : '0;
t80sv_z80sed z80_1 (.clk(clk), .i(z80_1_i), .o(z80_1_o));

// z80_2: sj sound CPU, bj sound CPU, cal sound CPU, twc sound CPU, sol sound CPU, tec sound CPU, pb sound CPU, wc sound CPU, wcb sound CPU
chip_pool_pkg::z80sed_i_t z80_2_i, sj_z80_2_i, bj_z80_2_i, cal_z80_2_i, twc_z80_2_i, sol_z80_2_i, tec_z80_2_i, pb_z80_2_i, wc_z80_2_i;
chip_pool_pkg::z80sed_o_t z80_2_o;
assign z80_2_i = is_sj ? sj_z80_2_i : is_bj ? bj_z80_2_i : is_cal ? cal_z80_2_i : is_twc ? twc_z80_2_i : is_sol ? sol_z80_2_i : is_tec ? tec_z80_2_i : is_pb ? pb_z80_2_i : is_wcx ? wc_z80_2_i : '0;
t80sv_z80sed z80_2 (.clk(clk), .i(z80_2_i), .o(z80_2_o));

// ay8910_0: bj AY-3-8910 #1, cal YM2149 #1, twc YM2149 / AY #1, sol YM2149 #1, pb AY #1, lv AY-3-8910
chip_pool_pkg::ay8910_i_t ay8910_0_i, bj_ay8910_0_i, cal_ay8910_0_i, twc_ay8910_0_i, sol_ay8910_0_i, pb_ay8910_0_i, lv_ay8910_0_i;
chip_pool_pkg::ay8910_o_t ay8910_0_o;
assign ay8910_0_i = is_bj ? bj_ay8910_0_i : is_cal ? cal_ay8910_0_i : is_twc ? twc_ay8910_0_i : is_sol ? sol_ay8910_0_i : is_pb ? pb_ay8910_0_i : is_lv ? lv_ay8910_0_i : '0;
ay8910sv_fleet #(.TYPE(4), .PORTA_PINS(1'b1), .PORTB_PINS(1'b1)) ay8910_0 (.clk(clk), .i(ay8910_0_i), .o(ay8910_0_o));

// ay8910_1: bj AY #2, cal YM2149 #2, twc YM2149 / AY #2, sol YM2149 #2, pb AY #2
chip_pool_pkg::ay8910_i_t ay8910_1_i, bj_ay8910_1_i, cal_ay8910_1_i, twc_ay8910_1_i, sol_ay8910_1_i, pb_ay8910_1_i;
chip_pool_pkg::ay8910_o_t ay8910_1_o;
assign ay8910_1_i = is_bj ? bj_ay8910_1_i : is_cal ? cal_ay8910_1_i : is_twc ? twc_ay8910_1_i : is_sol ? sol_ay8910_1_i : is_pb ? pb_ay8910_1_i : '0;
ay8910sv_fleet #(.TYPE(4), .PORTA_PINS(1'b1), .PORTB_PINS(1'b1)) ay8910_1 (.clk(clk), .i(ay8910_1_i), .o(ay8910_1_o));

// ay8910_2: bj AY #3, cal YM2149 #3, sol YM2149 #3, pb AY #3
chip_pool_pkg::ay8910_i_t ay8910_2_i, bj_ay8910_2_i, cal_ay8910_2_i, sol_ay8910_2_i, pb_ay8910_2_i;
chip_pool_pkg::ay8910_o_t ay8910_2_o;
assign ay8910_2_i = is_bj ? bj_ay8910_2_i : is_cal ? cal_ay8910_2_i : is_sol ? sol_ay8910_2_i : is_pb ? pb_ay8910_2_i : '0;
ay8910sv_fleet #(.TYPE(4)) ay8910_2 (.clk(clk), .i(ay8910_2_i), .o(ay8910_2_o));

// sn76489_0: sj SN76489A #1
chip_pool_pkg::sn76489_i_t sn76489_0_i, sj_sn76489_0_i;
chip_pool_pkg::sn76489_o_t sn76489_0_o;
assign sn76489_0_i = is_sj ? sj_sn76489_0_i : '0;
logic signed [10:0] sn76489_0_sound;
logic               sn76489_0_ready;
sn76489sv #(.VARIANT(1)) sn76489_0 (.rst(sn76489_0_i.rst), .clk(clk), .ce(sn76489_0_i.ce), .wr_n(sn76489_0_i.wr_n), .cs_n(sn76489_0_i.cs_n),
    .din(sn76489_0_i.din), .sound(sn76489_0_sound), .ready(sn76489_0_ready));
assign sn76489_0_o.sound = sn76489_0_sound;
assign sn76489_0_o.ready = sn76489_0_ready;

// sn76489_1: sj SN76489A #2
chip_pool_pkg::sn76489_i_t sn76489_1_i, sj_sn76489_1_i;
chip_pool_pkg::sn76489_o_t sn76489_1_o;
assign sn76489_1_i = is_sj ? sj_sn76489_1_i : '0;
logic signed [10:0] sn76489_1_sound;
logic               sn76489_1_ready;
sn76489sv #(.VARIANT(1)) sn76489_1 (.rst(sn76489_1_i.rst), .clk(clk), .ce(sn76489_1_i.ce), .wr_n(sn76489_1_i.wr_n), .cs_n(sn76489_1_i.cs_n),
    .din(sn76489_1_i.din), .sound(sn76489_1_sound), .ready(sn76489_1_ready));
assign sn76489_1_o.sound = sn76489_1_sound;
assign sn76489_1_o.ready = sn76489_1_ready;

// sn76489_2: sj SN76489A #3
chip_pool_pkg::sn76489_i_t sn76489_2_i, sj_sn76489_2_i;
chip_pool_pkg::sn76489_o_t sn76489_2_o;
assign sn76489_2_i = is_sj ? sj_sn76489_2_i : '0;
logic signed [10:0] sn76489_2_sound;
logic               sn76489_2_ready;
sn76489sv #(.VARIANT(1)) sn76489_2 (.rst(sn76489_2_i.rst), .clk(clk), .ce(sn76489_2_i.ce), .wr_n(sn76489_2_i.wr_n), .cs_n(sn76489_2_i.cs_n),
    .din(sn76489_2_i.din), .sound(sn76489_2_sound), .ready(sn76489_2_ready));
assign sn76489_2_o.sound = sn76489_2_sound;
assign sn76489_2_o.ready = sn76489_2_ready;

// ym3526_0: TYPE 2 (YM3526 / YM3812 chosen at run time): tec YM3526 (rygar, sub-variant 0) or YM3812 (gemini /
// silkworm / backfirt, sub-variants 1-6). The dispatcher owns .opl2 (boards leave it 0): 0 only for tec
// sub-variant 0; the chip takes it while the board's rst is high (reset is held through every download).
chip_pool_pkg::ym3526_i_t ym3526_0_i, ym3526_0_m, tec_ym3526_0_i;
chip_pool_pkg::ym3526_o_t ym3526_0_o;
wire ym3526_0_opl2 = !(is_tec && sub_var == 8'd0);
assign ym3526_0_m = is_tec ? tec_ym3526_0_i : '0;
always_comb begin
    ym3526_0_i         = ym3526_0_m;
    ym3526_0_i.opl2    = ym3526_0_opl2;
    ym3526_0_i.mem_ack = 1'b0;                 // Y8950-only inputs (TYPE 3): tied off on YM3526 / YM3812
    ym3526_0_i.mem_rd  = 8'd0;
    ym3526_0_i.kb_in   = 8'd0;
    ym3526_0_i.io_in   = 4'd0;
end
ym3526sv_fleet #(.TYPE(2)) ym3526_0 (.clk(clk), .i(ym3526_0_i), .o(ym3526_0_o));


// ym2608_0: wc YM2608, wcb YM2203 #1 (a YM2608 at twice the YM2203's clock, lower bank only: the YM2203's FM / SSG
// rates; the board scales its outputs)
chip_pool_pkg::ym2608_i_t ym2608_0_i, wc_ym2608_0_i;
chip_pool_pkg::ym2608_o_t ym2608_0_o;
assign ym2608_0_i = is_wcx ? wc_ym2608_0_i : '0;
ym2608sv_fleet ym2608_0 (.clk(clk), .i(ym2608_0_i), .o(ym2608_0_o));

// ym2203_1: wcb YM2203 #2
chip_pool_pkg::ym2203sv_i_t ym2203_1_i, wc_ym2203_1_i;
chip_pool_pkg::ym2203sv_o_t ym2203_1_o;
assign ym2203_1_i = is_wcx ? wc_ym2203_1_i : '0;
ym2203sv_fleet ym2203_1 (.clk(clk), .i(ym2203_1_i), .o(ym2203_1_o));

// msm5205_0: twc MSM5205, tec MSM5205, wcb MSM5205
chip_pool_pkg::msm5205_i_t msm5205_0_i, twc_msm5205_0_i, tec_msm5205_0_i, wc_msm5205_0_i;
chip_pool_pkg::msm5205_o_t msm5205_0_o;
assign msm5205_0_i = is_twc ? twc_msm5205_0_i : is_tec ? tec_msm5205_0_i : is_wcx ? wc_msm5205_0_i : '0;
logic signed [11:0] msm5205_0_signal;
msm5205 msm5205_0 (.clk(clk), .step(msm5205_0_i.step), .rst(msm5205_0_i.rst), .data(msm5205_0_i.data), .signal(msm5205_0_signal));
assign msm5205_0_o.signal = msm5205_0_signal;


// z80ctc_0: sj sound CTC (DAC clock), pb sound CTC
chip_pool_pkg::z80ctc_i_t z80ctc_0_i, sj_z80ctc_0_i, pb_z80ctc_0_i;
chip_pool_pkg::z80ctc_o_t z80ctc_0_o;
assign z80ctc_0_i = is_sj ? sj_z80ctc_0_i : is_pb ? pb_z80ctc_0_i : '0;
logic [7:0] z80ctc_0_dout, z80ctc_0_ack_vector;
logic       z80ctc_0_int_n, z80ctc_0_ieo, z80ctc_0_ack_oe;
logic [3:0] z80ctc_0_zc_to;
z80ctc z80ctc_0 (.clk(clk), .reset_n(z80ctc_0_i.reset_n), .ce(z80ctc_0_i.ce), .wr_stb(z80ctc_0_i.wr_stb), .wsel(z80ctc_0_i.wsel),
    .wdata(z80ctc_0_i.wdata), .rsel(z80ctc_0_i.rsel), .dout(z80ctc_0_dout), .trg(z80ctc_0_i.trg), .trg_en(z80ctc_0_i.trg_en),
    .inta(z80ctc_0_i.inta), .reti(z80ctc_0_i.reti), .iei(~z80ctc_0_i.iei_n), .ieo(z80ctc_0_ieo), .int_n(z80ctc_0_int_n),
    .ack_vector(z80ctc_0_ack_vector), .ack_oe(z80ctc_0_ack_oe), .zc_to(z80ctc_0_zc_to));
assign z80ctc_0_o.dout       = z80ctc_0_dout;
assign z80ctc_0_o.int_n      = z80ctc_0_int_n;
assign z80ctc_0_o.ack_vector = z80ctc_0_ack_vector;
assign z80ctc_0_o.zc_to      = z80ctc_0_zc_to;
assign z80ctc_0_o.ieo        = z80ctc_0_ieo;
assign z80ctc_0_o.ack_oe     = z80ctc_0_ack_oe;

// z80ctc_1: pb pbactiont sub CTC
chip_pool_pkg::z80ctc_i_t z80ctc_1_i, pb_z80ctc_1_i;
chip_pool_pkg::z80ctc_o_t z80ctc_1_o;
assign z80ctc_1_i = is_pb ? pb_z80ctc_1_i : '0;
logic [7:0] z80ctc_1_dout, z80ctc_1_ack_vector;
logic       z80ctc_1_int_n, z80ctc_1_ieo, z80ctc_1_ack_oe;
logic [3:0] z80ctc_1_zc_to;
z80ctc z80ctc_1 (.clk(clk), .reset_n(z80ctc_1_i.reset_n), .ce(z80ctc_1_i.ce), .wr_stb(z80ctc_1_i.wr_stb), .wsel(z80ctc_1_i.wsel),
    .wdata(z80ctc_1_i.wdata), .rsel(z80ctc_1_i.rsel), .dout(z80ctc_1_dout), .trg(z80ctc_1_i.trg), .trg_en(z80ctc_1_i.trg_en),
    .inta(z80ctc_1_i.inta), .reti(z80ctc_1_i.reti), .iei(~z80ctc_1_i.iei_n), .ieo(z80ctc_1_ieo), .int_n(z80ctc_1_int_n),
    .ack_vector(z80ctc_1_ack_vector), .ack_oe(z80ctc_1_ack_oe), .zc_to(z80ctc_1_zc_to));
assign z80ctc_1_o.dout       = z80ctc_1_dout;
assign z80ctc_1_o.int_n      = z80ctc_1_int_n;
assign z80ctc_1_o.ack_vector = z80ctc_1_ack_vector;
assign z80ctc_1_o.zc_to      = z80ctc_1_zc_to;
assign z80ctc_1_o.ieo        = z80ctc_1_ieo;
assign z80ctc_1_o.ack_oe     = z80ctc_1_ack_oe;

// z80pio_0: sj sound PIO (latch strobe)
chip_pool_pkg::z80pio_i_t z80pio_0_i, sj_z80pio_0_i;
chip_pool_pkg::z80pio_o_t z80pio_0_o;
assign z80pio_0_i = is_sj ? sj_z80pio_0_i : '0;
logic [7:0] z80pio_0_dout, z80pio_0_pa_out, z80pio_0_pb_out;
logic       z80pio_0_pa_upd, z80pio_0_pb_upd, z80pio_0_ardy, z80pio_0_ieo, z80pio_0_int_n, z80pio_0_ack_oe;
logic [7:0] z80pio_0_ack_vector;
z80pio z80pio_0 (.clk(clk), .reset(z80pio_0_i.reset), .cs(z80pio_0_i.cs), .wr(z80pio_0_i.wr), .ba_sel(z80pio_0_i.ba_sel), .cd_sel(z80pio_0_i.cd_sel),
    .din(z80pio_0_i.din), .dout(z80pio_0_dout), .pa_in(z80pio_0_i.pa_in), .pb_in(z80pio_0_i.pb_in), .pa_out(z80pio_0_pa_out), .pb_out(z80pio_0_pb_out),
    .pa_upd(z80pio_0_pa_upd), .pb_upd(z80pio_0_pb_upd), .astb_n(z80pio_0_i.astb_n), .ardy(z80pio_0_ardy),
    .bstb_n(z80pio_0_i.bstb_n), .iei(~z80pio_0_i.iei_n), .ieo(z80pio_0_ieo), .int_n(z80pio_0_int_n), .inta(z80pio_0_i.inta),
    .reti(z80pio_0_i.reti), .ack_vector(z80pio_0_ack_vector), .ack_oe(z80pio_0_ack_oe));
assign z80pio_0_o.dout   = z80pio_0_dout;
assign z80pio_0_o.pa_out = z80pio_0_pa_out;
assign z80pio_0_o.pb_out = z80pio_0_pb_out;
assign z80pio_0_o.pa_upd = z80pio_0_pa_upd;
assign z80pio_0_o.pb_upd = z80pio_0_pb_upd;
assign z80pio_0_o.ardy   = z80pio_0_ardy;
assign z80pio_0_o.ieo        = z80pio_0_ieo;
assign z80pio_0_o.int_n      = z80pio_0_int_n;
assign z80pio_0_o.ack_vector = z80pio_0_ack_vector;
assign z80pio_0_o.ack_oe     = z80pio_0_ack_oe;

// sega_315_5018_0: sj starforca main CPU decryption
chip_pool_pkg::sega_315_5018_i_t sega_315_5018_0_i, sj_sega_315_5018_0_i;
chip_pool_pkg::sega_315_5018_o_t sega_315_5018_0_o;
assign sega_315_5018_0_i = is_sj ? sj_sega_315_5018_0_i : '0;
logic [7:0] sega_315_5018_0_dout;
sega_315_5018 sega_315_5018_0 (.src(sega_315_5018_0_i.src), .addr(sega_315_5018_0_i.addr), .m1(sega_315_5018_0_i.m1), .dout(sega_315_5018_0_dout));
assign sega_315_5018_0_o.dout = sega_315_5018_0_dout;

// sega_decrypt_0: sj starforce / starforcb (id 28, 315-5015), pb pbaction2-4 (29, 315-5128), cal calorie (30, 317-0004).
// Clocked: dout one clock after din / a / op.
chip_pool_pkg::sega_decrypt_i_t sega_decrypt_0_i, sj_sega_decrypt_0_i, pb_sega_decrypt_0_i, cal_sega_decrypt_0_i;
chip_pool_pkg::sega_decrypt_o_t sega_decrypt_0_o;
assign sega_decrypt_0_i = is_sj ? sj_sega_decrypt_0_i : is_pb ? pb_sega_decrypt_0_i : is_cal ? cal_sega_decrypt_0_i : '0;
logic [7:0] sega_decrypt_0_dout;
sega_decrypt sega_decrypt_0 (.clk(clk), .chip(sega_decrypt_0_i.chip), .op(sega_decrypt_0_i.op), .a(sega_decrypt_0_i.a),
    .din(sega_decrypt_0_i.din), .dout(sega_decrypt_0_dout));
assign sega_decrypt_0_o.dout = sega_decrypt_0_dout;

/////////////////////////////  Shared ROM blocks  /////////////////////////////

//   index 0: 0x000000 packed store (every on-chip region of the set, bases in rbase), 0x040000 colour PROMs
//   (ROM_PARALLEL), 0x080000 up = DDR3 only (ROM_OFFCHIP: graphics, samples, CPU bank windows). Port A loads
//   during the download and is the boards' first read port afterwards.
localparam int ROM_AW  = 17;
localparam int PROM_AW = 10;

logic [ROM_AW-1:0]  rom0_a, rom1_a;
logic [PROM_AW-1:0] prom_a;
logic  [7:0] rom0_d, rom1_d, prom_d;
logic        rom_load, prom_load;

logic [ROM_AW-1:0] sj_rom0_a, sj_rom1_a, bj_rom0_a, bj_rom1_a, cal_rom0_a, cal_rom1_a, twc_rom0_a, twc_rom1_a, sol_rom0_a, sol_rom1_a, tec_rom0_a, tec_rom1_a, pb_rom0_a, pb_rom1_a, wc_rom0_a, wc_rom1_a, lv_rom0_a, lv_rom1_a;
logic [PROM_AW-1:0] lv_prom_a;
assign rom_load  = ioctl_wr0 && ioctl_addr[24:ROM_AW] == '0;
assign prom_load = ioctl_wr0 && ioctl_addr[24:PROM_AW] == 15'h0100;
assign rom0_a = is_sj ? sj_rom0_a : is_bj ? bj_rom0_a : is_cal ? cal_rom0_a : is_twc ? twc_rom0_a : is_sol ? sol_rom0_a : is_tec ? tec_rom0_a : is_pb ? pb_rom0_a : is_wcx ? wc_rom0_a : is_lv ? lv_rom0_a : '0;
assign rom1_a = is_sj ? sj_rom1_a : is_bj ? bj_rom1_a : is_cal ? cal_rom1_a : is_twc ? twc_rom1_a : is_sol ? sol_rom1_a : is_tec ? tec_rom1_a : is_pb ? pb_rom1_a : is_wcx ? wc_rom1_a : is_lv ? lv_rom1_a : '0;
assign prom_a = is_lv ? lv_prom_a : '0;

dpram_dc #(.widthad_a(ROM_AW)) rom
(
    .clock_a(clk), .address_a(rom_load ? ioctl_addr[ROM_AW-1:0] : rom0_a), .data_a(ioctl_dout), .wren_a(rom_load),
    .q_a(rom0_d),
    .clock_b(clk), .address_b(rom1_a), .data_b(8'd0), .wren_b(1'b0),
    .q_b(rom1_d)
);

dpram_dc #(.widthad_a(PROM_AW)) prom
(
    .clock_a(clk), .address_a(ioctl_addr[PROM_AW-1:0]), .data_a(ioctl_dout), .wren_a(prom_load),
    .q_a(),
    .clock_b(clk), .address_b(prom_a), .data_b(8'd0), .wren_b(1'b0),
    .q_b(prom_d)
);

localparam int ROW_CLIENTS = 8;

logic [ROW_CLIENTS-1:0]        rows_req, rows_gnt, rows_rdy;
logic [ROW_CLIENTS-1:0][24:0]  rows_addr;
logic [63:0]                   rows_q;

logic [ROW_CLIENTS-1:0] sj_rows_req, bj_rows_req, cal_rows_req, twc_rows_req, sol_rows_req, tec_rows_req, pb_rows_req, wc_rows_req, lv_rows_req;
logic [ROW_CLIENTS-1:0][24:0] sj_rows_addr, bj_rows_addr, cal_rows_addr, twc_rows_addr, sol_rows_addr, tec_rows_addr, pb_rows_addr, wc_rows_addr, lv_rows_addr;
assign rows_req  = is_sj ? sj_rows_req : is_bj ? bj_rows_req : is_cal ? cal_rows_req : is_twc ? twc_rows_req : is_sol ? sol_rows_req : is_tec ? tec_rows_req : is_pb ? pb_rows_req : is_wcx ? wc_rows_req : is_lv ? lv_rows_req : '0;
assign rows_addr = is_sj ? sj_rows_addr : is_bj ? bj_rows_addr : is_cal ? cal_rows_addr : is_twc ? twc_rows_addr : is_sol ? sol_rows_addr : is_tec ? tec_rows_addr : is_pb ? pb_rows_addr : is_wcx ? wc_rows_addr : is_lv ? lv_rows_addr : '0;

rom_rows #(.N(ROW_CLIENTS), .INFL(8)) rows
(
    .clk(clk), .reset(reset), .req(rows_req), .addr(rows_addr), .gnt(rows_gnt), .rdy(rows_rdy), .q(rows_q),
    .row_req(ddr_row_req), .row_addr(ddr_row_addr), .row_q(ddr_row_q), .row_rdy(ddr_row_rdy)
);

/////////////////////////////  Shared RAM pool  /////////////////////////////

//   block  0 (8K) main work RAM (port B: hiscore)  sj 8000 4K | bj 0000 4K | cal c000 4K | twc c000 2K | sol c000 4K | tec c000 4K (silkworm d000) | pb c000 4K | wc 8000 8K | wcb 8000 8K | lv nvram 6000 2K
//   block  1 (16K) sub CPU RAM                      sj graphics slot cache 8K | sol row cache data 16K (2048 x 8 B) | tec row cache data 16K (512 sets x 4 ways x 8 B) | twc sub 8000-bfff 16K | pb sprite band rows 16K (4 bands x 32 sprites x 8 lines x 16 B) | wc unit cache data 16K | wcb unit cache data 16K (256 sets x 2 ways x 32 B)
//   block  2 (8K) sound CPU RAM                    sj 4000 1K (starforcb: f000 4K) | bj 2K | cal 2K | twc 2K | sol 2K | tec 2K (+ 2000-207f at 0x800) | pb 2K | wc f000 2K (A) + sub d800 2K at 0x800, sub c000 4K at 0x1000 (B) | wcb f000 2K (A) + sub d800 2K at 0x800, sub c000 4K at 0x1000 (B)
//   block  3 (2K) shared / radar RAM               sj radar b800 1K | tec row cache tags (drawer copy) 2K | twc shareram c800 2K | pb pbactiont display board 4000 2K | wc unit cache tags (drawer copy) 512 | wcb unit cache tags (drawer copy) 512
//   block  4 (4K) palette RAM                      sj 512 | bj 256 | cal 256 | twc d800 2K | sol 512 | tec 2K | pb 512 | wc 2K (sub e000) | wcb 2K (sub e000)
//   block  5 (2K) sprite RAM                       sj 128 | bj 128 | cal 128 | twc 1K | sol 128 | tec 2K | pb 128 | wc 2K | wcb 2K
//   block  6 (4K) text / fg video RAM              sj fg v+c 2K | bj v+c 2K | cal v+c 2K | twc v+c 2K | sol fg v+c 2K | tec tx 2K | pb fg v+c 2K | wc tx 4K | wcb tx 4K (main e000) | lv v+c 2K
//   block  7 (8K) bg video RAM A                   sj bg1 b000 2K | bj graphics slot cache 7K | cal graphics slot cache 7K | twc videoram2 2K + sub c000-c7ff 2K (0x800) | sol bg v+c 2K | tec fg 1K | pb bg v+c 2K | wc fg 4K + main b000 4K at 0x1000 | wcb fg 4K
//   block  8 (8K) bg video RAM B                   sj bg2 a800 2K | twc row cache data 8K (1024 x 8 B) | tec bg 1K | pb tile band rows 8K (4 bands x 32 columns x 64 B) | wc bg 4K + main d000 4K at 0x1000 | wcb bg 4K + eurogael d000 4K at 0x1000
//   block  9 (4K) extra RAM C                      sj bg3 a000 2K | tec draw lists bytes 0-1 (8 x 256 entries) | twc sprite row cache tags 512 | pb tile colours + sprite descriptors (4 bands) | wc draw lists bytes 0-1 | wcb draw lists bytes 0-1
//   block 10 (4K) extra RAM D                     sj scroll regs 9e00 64 | tec draw lists bytes 2-3 | twc sprite row cache data 4K (512 x 8 B) | wc draw lists bytes 2-3 | wcb draw lists bytes 2-3
//   block 11 (2K) extra RAM E                     sj slot keys 512 | sol row cache tags 2K | tec row cache tags (scanner copy) 2K | twc row cache tags 1K | wc unit cache tags (scanner copy) 512 | wcb unit cache tags (scanner copy) 512
//   block 12 (1K) sprite line buffer 0 (low byte) every board with sprites (2 x 512 pixels) | sj 4 x 256 composed lines (low byte) | bj 4 x 256 composed lines | cal 4 x 256 composed lines | sol 4 x 256 composed lines | tec 4 x 256 composed lines (index [7:0]) | twc 4 x 256 composed lines (index [7:0]) | pb 4 x 256 composed lines | wc 4 x 256 composed lines (index [7:0]) | wcb 4 x 256 composed lines (index [7:0])
//   block 13 (1K) sprite line buffer 1 (high byte / priority) | sj composed lines (bit 8) | tec composed lines (index [9:8]) | twc composed lines ({over, index [9:8]}) | wc composed lines (index [9:8]) | wcb composed lines (index [9:8])
//   block 14 (1K) sprite line buffer 2           sj sprite line buffer 256 | tec composition state 4 x 256 {taken, layer} | twc sprite hit list 256 | wc composition state {taken, layer} | wcb composition state {top, under, layer}
//   block 15 (1K) sprite line buffer 3           sj starforcb sound 4000 1K | tec row cache way counters (512 sets) | twc sprite line buffer 4 x 256 | wc unit cache way counters (256 sets) | wcb unit cache way counters (256 sets)
//   block 16 (1K) main / sub shared RAM          wc f800 1K (A main, B sub) | wcb f800 1K (A main, B sub)
// Boards built for 16 blocks keep a [15:0] pool port (blocks 16+ idle for them); boards using block 16 have [16:0].
localparam int RAM_BLOCKS = 17;

ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] pool_i, wc_pr_i;
ram_pool_pkg::pram_i_t [15:0] sj_pr_i, bj_pr_i, cal_pr_i, twc_pr_i, sol_pr_i, tec_pr_i, pb_pr_i, lv_pr_i;
ram_pool_pkg::pram_o_t [RAM_BLOCKS-1:0] pool_o;

always_comb begin
    pool_i = '0;
    if (is_sj) pool_i[15:0] = sj_pr_i;
    else if (is_bj) pool_i[15:0] = bj_pr_i;
    else if (is_cal) pool_i[15:0] = cal_pr_i;
    else if (is_twc) pool_i[15:0] = twc_pr_i;
    else if (is_sol) pool_i[15:0] = sol_pr_i;
    else if (is_tec) pool_i[15:0] = tec_pr_i;
    else if (is_pb) pool_i[15:0] = pb_pr_i;
    else if (is_wcx) pool_i = wc_pr_i;
    else if (is_lv) pool_i[15:0] = lv_pr_i;
end

function automatic int ram_aw(input int n);
    case (n)
        0: ram_aw = 13;
        1: ram_aw = 14;
        2: ram_aw = 13;
        3: ram_aw = 11;
        4: ram_aw = 12;
        5: ram_aw = 11;
        6: ram_aw = 12;
        7: ram_aw = 13;
        8: ram_aw = 13;
        9: ram_aw = 12;
        10: ram_aw = 12;
        11: ram_aw = 11;
        12: ram_aw = 10;
        13: ram_aw = 10;
        14: ram_aw = 10;
        15: ram_aw = 10;
        16: ram_aw = 10;
        default: ram_aw = 10;
    endcase
endfunction

genvar pn;
generate
    for (pn = 0; pn < RAM_BLOCKS; pn = pn + 1) begin : rpool
        localparam int AW = ram_aw(pn);
        dpram_dc #(.widthad_a(AW)) ram
        (
            .clock_a(clk), .address_a(pool_i[pn].a_addr[AW-1:0]), .data_a(pool_i[pn].a_d), .wren_a(pool_i[pn].a_we),
            .q_a(pool_o[pn].a_q),
            .clock_b(clk), .address_b(pool_i[pn].b_addr[AW-1:0]), .data_b(pool_i[pn].b_d), .wren_b(pool_i[pn].b_we),
            .q_b(pool_o[pn].b_q)
        );
    end
endgenerate

/////////////////////////////  Boards  /////////////////////////////

logic sj_ddr_byte_en, bj_ddr_byte_en, cal_ddr_byte_en, twc_ddr_byte_en, sol_ddr_byte_en, tec_ddr_byte_en, pb_ddr_byte_en, wc_ddr_byte_en, lv_ddr_byte_en;
logic [24:0] sj_ddr_byte_addr, bj_ddr_byte_addr, cal_ddr_byte_addr, twc_ddr_byte_addr, sol_ddr_byte_addr, tec_ddr_byte_addr, pb_ddr_byte_addr, wc_ddr_byte_addr, lv_ddr_byte_addr;

// senjyo (variant 1)
logic        sj_ce, sj_hs, sj_vs, sj_hb, sj_vb;
logic  [7:0] sj_r, sj_g, sj_b, sj_hs_d;
logic signed [15:0] sj_audio;

senjyo_board senjyo
(
    .clk(clk),
    .reset(reset | ~is_sj),
    .pause(pause),
    .ce_pix(sj_ce),
    .in_ports(in_ports),
    .sub_var(sub_var),
    .crypt_id(crypt_id),
    .rbase(rbase),
    .z80_0_i(sj_z80_0_i), .z80_0_o(z80_0_o),
    .z80_2_i(sj_z80_2_i), .z80_2_o(z80_2_o),
    .sn76489_0_i(sj_sn76489_0_i), .sn76489_0_o(sn76489_0_o),
    .sn76489_1_i(sj_sn76489_1_i), .sn76489_1_o(sn76489_1_o),
    .sn76489_2_i(sj_sn76489_2_i), .sn76489_2_o(sn76489_2_o),
    .z80ctc_0_i(sj_z80ctc_0_i), .z80ctc_0_o(z80ctc_0_o),
    .z80pio_0_i(sj_z80pio_0_i), .z80pio_0_o(z80pio_0_o),
    .sega_315_5018_0_i(sj_sega_315_5018_0_i), .sega_315_5018_0_o(sega_315_5018_0_o),
    .sega_decrypt_0_i(sj_sega_decrypt_0_i), .sega_decrypt_0_o(sega_decrypt_0_o),
    .rom0_a(sj_rom0_a), .rom0_d(rom0_d),
    .rom1_a(sj_rom1_a), .rom1_d(rom1_d),
    .rows_req(sj_rows_req), .rows_addr(sj_rows_addr), .rows_gnt(rows_gnt), .rows_rdy(rows_rdy), .rows_q(rows_q),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(sj_r),
    .video_g(sj_g),
    .video_b(sj_b),
    .video_hs(sj_hs),
    .video_vs(sj_vs),
    .video_hblank(sj_hb),
    .video_vblank(sj_vb),
    .audio(sj_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(sj_hs_d),
    .hs_write(hs_write),
    .pr_i(sj_pr_i),
    .pr_o(pool_o[15:0])
);
assign sj_ddr_byte_en = 1'b0;
assign sj_ddr_byte_addr = '0;

// bombjack (variant 2)
logic        bj_ce, bj_hs, bj_vs, bj_hb, bj_vb;
logic  [7:0] bj_r, bj_g, bj_b, bj_hs_d;
logic signed [15:0] bj_audio;

bombjack_board bombjack
(
    .clk(clk),
    .reset(reset | ~is_bj),
    .pause(pause),
    .ce_pix(bj_ce),
    .in_ports(in_ports),
    .sub_var(sub_var),
    .rbase(rbase),
    .z80_0_i(bj_z80_0_i), .z80_0_o(z80_0_o),
    .z80_2_i(bj_z80_2_i), .z80_2_o(z80_2_o),
    .ay8910_0_i(bj_ay8910_0_i), .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(bj_ay8910_1_i), .ay8910_1_o(ay8910_1_o),
    .ay8910_2_i(bj_ay8910_2_i), .ay8910_2_o(ay8910_2_o),
    .rom0_a(bj_rom0_a), .rom0_d(rom0_d),
    .rom1_a(bj_rom1_a), .rom1_d(rom1_d),
    .rows_req(bj_rows_req), .rows_addr(bj_rows_addr), .rows_gnt(rows_gnt), .rows_rdy(rows_rdy), .rows_q(rows_q),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(bj_r),
    .video_g(bj_g),
    .video_b(bj_b),
    .video_hs(bj_hs),
    .video_vs(bj_vs),
    .video_hblank(bj_hb),
    .video_vblank(bj_vb),
    .audio(bj_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(bj_hs_d),
    .hs_write(hs_write),
    .pr_i(bj_pr_i),
    .pr_o(pool_o[15:0])
);
assign bj_ddr_byte_en = 1'b0;
assign bj_ddr_byte_addr = '0;

// calorie (variant 3)
logic        cal_ce, cal_hs, cal_vs, cal_hb, cal_vb;
logic  [7:0] cal_r, cal_g, cal_b, cal_hs_d;
logic signed [15:0] cal_audio;

calorie_board calorie
(
    .clk(clk),
    .reset(reset | ~is_cal),
    .pause(pause),
    .ce_pix(cal_ce),
    .in_ports(in_ports),
    .sub_var(sub_var),
    .crypt_id(crypt_id),
    .rbase(rbase),
    .z80_0_i(cal_z80_0_i), .z80_0_o(z80_0_o),
    .z80_2_i(cal_z80_2_i), .z80_2_o(z80_2_o),
    .ay8910_0_i(cal_ay8910_0_i), .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(cal_ay8910_1_i), .ay8910_1_o(ay8910_1_o),
    .ay8910_2_i(cal_ay8910_2_i), .ay8910_2_o(ay8910_2_o),
    .sega_decrypt_0_i(cal_sega_decrypt_0_i), .sega_decrypt_0_o(sega_decrypt_0_o),
    .rom0_a(cal_rom0_a), .rom0_d(rom0_d),
    .rom1_a(cal_rom1_a), .rom1_d(rom1_d),
    .rows_req(cal_rows_req), .rows_addr(cal_rows_addr), .rows_gnt(rows_gnt), .rows_rdy(rows_rdy), .rows_q(rows_q),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(cal_r),
    .video_g(cal_g),
    .video_b(cal_b),
    .video_hs(cal_hs),
    .video_vs(cal_vs),
    .video_hblank(cal_hb),
    .video_vblank(cal_vb),
    .audio(cal_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(cal_hs_d),
    .hs_write(hs_write),
    .pr_i(cal_pr_i),
    .pr_o(pool_o[15:0])
);
assign cal_ddr_byte_en = 1'b0;
assign cal_ddr_byte_addr = '0;

// tehkanwc (variant 4)
logic        twc_ce, twc_hs, twc_vs, twc_hb, twc_vb;
logic  [7:0] twc_r, twc_g, twc_b, twc_hs_d;
logic signed [15:0] twc_audio;

tehkanwc_board tehkanwc
(
    .clk(clk),
    .reset(reset | ~is_twc),
    .pause(pause),
    .ce_pix(twc_ce),
    .in_ports(in_ports),
    .trk(trk),
    .sub_var(sub_var),
    .rbase(rbase),
    .z80_0_i(twc_z80_0_i), .z80_0_o(z80_0_o),
    .z80_1_i(twc_z80_1_i), .z80_1_o(z80_1_o),
    .z80_2_i(twc_z80_2_i), .z80_2_o(z80_2_o),
    .ay8910_0_i(twc_ay8910_0_i), .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(twc_ay8910_1_i), .ay8910_1_o(ay8910_1_o),
    .msm5205_0_i(twc_msm5205_0_i), .msm5205_0_o(msm5205_0_o),
    .rom0_a(twc_rom0_a), .rom0_d(rom0_d),
    .rom1_a(twc_rom1_a), .rom1_d(rom1_d),
    .rows_req(twc_rows_req), .rows_addr(twc_rows_addr), .rows_gnt(rows_gnt), .rows_rdy(rows_rdy), .rows_q(rows_q),
    .ddr_byte_en(twc_ddr_byte_en), .ddr_byte_addr(twc_ddr_byte_addr), .ddr_byte_q(ddr_byte_q), .ddr_byte_rdy(ddr_byte_rdy),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(twc_r),
    .video_g(twc_g),
    .video_b(twc_b),
    .video_hs(twc_hs),
    .video_vs(twc_vs),
    .video_hblank(twc_hb),
    .video_vblank(twc_vb),
    .audio(twc_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(twc_hs_d),
    .hs_write(hs_write),
    .pr_i(twc_pr_i),
    .pr_o(pool_o[15:0])
);

// solomon (variant 5)
logic        sol_ce, sol_hs, sol_vs, sol_hb, sol_vb;
logic  [7:0] sol_r, sol_g, sol_b, sol_hs_d;
logic signed [15:0] sol_audio;

solomon_board solomon
(
    .clk(clk),
    .reset(reset | ~is_sol),
    .pause(pause),
    .ce_pix(sol_ce),
    .in_ports(in_ports),
    .rbase(rbase),
    .z80_0_i(sol_z80_0_i), .z80_0_o(z80_0_o),
    .z80_2_i(sol_z80_2_i), .z80_2_o(z80_2_o),
    .ay8910_0_i(sol_ay8910_0_i), .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(sol_ay8910_1_i), .ay8910_1_o(ay8910_1_o),
    .ay8910_2_i(sol_ay8910_2_i), .ay8910_2_o(ay8910_2_o),
    .rom0_a(sol_rom0_a), .rom0_d(rom0_d),
    .rom1_a(sol_rom1_a), .rom1_d(rom1_d),
    .rows_req(sol_rows_req), .rows_addr(sol_rows_addr), .rows_gnt(rows_gnt), .rows_rdy(rows_rdy), .rows_q(rows_q),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(sol_r),
    .video_g(sol_g),
    .video_b(sol_b),
    .video_hs(sol_hs),
    .video_vs(sol_vs),
    .video_hblank(sol_hb),
    .video_vblank(sol_vb),
    .audio(sol_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(sol_hs_d),
    .hs_write(hs_write),
    .pr_i(sol_pr_i),
    .pr_o(pool_o[15:0])
);
assign sol_ddr_byte_en = 1'b0;
assign sol_ddr_byte_addr = '0;

// tecmo (variant 6)
logic        tec_ce, tec_hs, tec_vs, tec_hb, tec_vb;
logic  [7:0] tec_r, tec_g, tec_b, tec_hs_d;
logic signed [15:0] tec_audio;

tecmo_board tecmo
(
    .clk(clk),
    .reset(reset | ~is_tec),
    .pause(pause),
    .ce_pix(tec_ce),
    .in_ports(in_ports),
    .sub_var(sub_var),
    .rbase(rbase),
    .z80_0_i(tec_z80_0_i), .z80_0_o(z80_0_o),
    .z80_2_i(tec_z80_2_i), .z80_2_o(z80_2_o),
    .ym3526_0_i(tec_ym3526_0_i), .ym3526_0_o(ym3526_0_o),
    .msm5205_0_i(tec_msm5205_0_i), .msm5205_0_o(msm5205_0_o),
    .rom0_a(tec_rom0_a), .rom0_d(rom0_d),
    .rom1_a(tec_rom1_a), .rom1_d(rom1_d),
    .rows_req(tec_rows_req), .rows_addr(tec_rows_addr), .rows_gnt(rows_gnt), .rows_rdy(rows_rdy), .rows_q(rows_q),
    .ddr_byte_en(tec_ddr_byte_en), .ddr_byte_addr(tec_ddr_byte_addr), .ddr_byte_q(ddr_byte_q), .ddr_byte_rdy(ddr_byte_rdy),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(tec_r),
    .video_g(tec_g),
    .video_b(tec_b),
    .video_hs(tec_hs),
    .video_vs(tec_vs),
    .video_hblank(tec_hb),
    .video_vblank(tec_vb),
    .audio(tec_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(tec_hs_d),
    .hs_write(hs_write),
    .pr_i(tec_pr_i),
    .pr_o(pool_o[15:0])
);

// pbaction (variant 7)
logic        pb_ce, pb_hs, pb_vs, pb_hb, pb_vb;
logic  [7:0] pb_r, pb_g, pb_b, pb_hs_d;
logic signed [15:0] pb_audio;

pbaction_board pbaction
(
    .clk(clk),
    .reset(reset | ~is_pb),
    .pause(pause),
    .ce_pix(pb_ce),
    .in_ports(in_ports),
    .sub_var(sub_var),
    .crypt_id(crypt_id),
    .rbase(rbase),
    .z80_0_i(pb_z80_0_i), .z80_0_o(z80_0_o),
    .z80_1_i(pb_z80_1_i), .z80_1_o(z80_1_o),
    .z80_2_i(pb_z80_2_i), .z80_2_o(z80_2_o),
    .ay8910_0_i(pb_ay8910_0_i), .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(pb_ay8910_1_i), .ay8910_1_o(ay8910_1_o),
    .ay8910_2_i(pb_ay8910_2_i), .ay8910_2_o(ay8910_2_o),
    .z80ctc_0_i(pb_z80ctc_0_i), .z80ctc_0_o(z80ctc_0_o),
    .z80ctc_1_i(pb_z80ctc_1_i), .z80ctc_1_o(z80ctc_1_o),
    .sega_decrypt_0_i(pb_sega_decrypt_0_i), .sega_decrypt_0_o(sega_decrypt_0_o),
    .rom0_a(pb_rom0_a), .rom0_d(rom0_d),
    .rom1_a(pb_rom1_a), .rom1_d(rom1_d),
    .rows_req(pb_rows_req), .rows_addr(pb_rows_addr), .rows_gnt(rows_gnt), .rows_rdy(rows_rdy), .rows_q(rows_q),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(pb_r),
    .video_g(pb_g),
    .video_b(pb_b),
    .video_hs(pb_hs),
    .video_vs(pb_vs),
    .video_hblank(pb_hb),
    .video_vblank(pb_vb),
    .audio(pb_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(pb_hs_d),
    .hs_write(hs_write),
    .pr_i(pb_pr_i),
    .pr_o(pool_o[15:0])
);
assign pb_ddr_byte_en = 1'b0;
assign pb_ddr_byte_addr = '0;

// wc90 (variant 9) and its bootlegs (variant 10): one board
logic        wc_ce, wc_hs, wc_vs, wc_hb, wc_vb;
logic  [7:0] wc_r, wc_g, wc_b, wc_hs_d;
logic signed [15:0] wc_audio;

wc90_board wc90
(
    .clk(clk),
    .reset(reset | ~is_wcx),
    .pause(pause),
    .ce_pix(wc_ce),
    .bl(is_wcb),
    .in_ports(in_ports),
    .sub_var(sub_var),
    .rbase(rbase),
    .z80_0_i(wc_z80_0_i), .z80_0_o(z80_0_o),
    .z80_1_i(wc_z80_1_i), .z80_1_o(z80_1_o),
    .z80_2_i(wc_z80_2_i), .z80_2_o(z80_2_o),
    .ym2608_0_i(wc_ym2608_0_i), .ym2608_0_o(ym2608_0_o),
    .ym2203_1_i(wc_ym2203_1_i), .ym2203_1_o(ym2203_1_o),
    .msm5205_0_i(wc_msm5205_0_i), .msm5205_0_o(msm5205_0_o),
    .rom0_a(wc_rom0_a), .rom0_d(rom0_d),
    .rom1_a(wc_rom1_a), .rom1_d(rom1_d),
    .rows_req(wc_rows_req), .rows_addr(wc_rows_addr), .rows_gnt(rows_gnt), .rows_rdy(rows_rdy), .rows_q(rows_q),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(wc_r),
    .video_g(wc_g),
    .video_b(wc_b),
    .video_hs(wc_hs),
    .video_vs(wc_vs),
    .video_hblank(wc_hb),
    .video_vblank(wc_vb),
    .audio(wc_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(wc_hs_d),
    .hs_write(hs_write),
    .pr_i(wc_pr_i),
    .pr_o(pool_o)
);
assign wc_ddr_byte_en = 1'b0;
assign wc_ddr_byte_addr = '0;

// lvcards (variant 11)
logic        lv_ce, lv_hs, lv_vs, lv_hb, lv_vb;
logic  [7:0] lv_r, lv_g, lv_b, lv_hs_d;
logic signed [15:0] lv_audio;

lvcards_board lvcards
(
    .clk(clk),
    .reset(reset | ~is_lv),
    .pause(pause),
    .ce_pix(lv_ce),
    .in_ports(in_ports),
    .sub_var(sub_var),
    .rbase(rbase),
    .z80_0_i(lv_z80_0_i), .z80_0_o(z80_0_o),
    .ay8910_0_i(lv_ay8910_0_i), .ay8910_0_o(ay8910_0_o),
    .rom0_a(lv_rom0_a), .rom0_d(rom0_d),
    .rom1_a(lv_rom1_a), .rom1_d(rom1_d),
    .prom_a(lv_prom_a), .prom_d(prom_d),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(lv_r),
    .video_g(lv_g),
    .video_b(lv_b),
    .video_hs(lv_hs),
    .video_vs(lv_vs),
    .video_hblank(lv_hb),
    .video_vblank(lv_vb),
    .audio(lv_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(lv_hs_d),
    .hs_write(hs_write),
    .pr_i(lv_pr_i),
    .pr_o(pool_o[15:0])
);
assign lv_rows_req = '0;
assign lv_rows_addr = '0;
assign lv_ddr_byte_en = 1'b0;
assign lv_ddr_byte_addr = '0;

assign ddr_byte_en   = is_sj ? sj_ddr_byte_en : is_bj ? bj_ddr_byte_en : is_cal ? cal_ddr_byte_en : is_twc ? twc_ddr_byte_en : is_sol ? sol_ddr_byte_en : is_tec ? tec_ddr_byte_en : is_pb ? pb_ddr_byte_en : is_wcx ? wc_ddr_byte_en : is_lv ? lv_ddr_byte_en : 1'b0;
assign ddr_byte_addr = is_sj ? sj_ddr_byte_addr : is_bj ? bj_ddr_byte_addr : is_cal ? cal_ddr_byte_addr : is_twc ? twc_ddr_byte_addr : is_sol ? sol_ddr_byte_addr : is_tec ? tec_ddr_byte_addr : is_pb ? pb_ddr_byte_addr : is_wcx ? wc_ddr_byte_addr : is_lv ? lv_ddr_byte_addr : '0;

assign ce_pix       = is_sj ? sj_ce : is_bj ? bj_ce : is_cal ? cal_ce : is_twc ? twc_ce : is_sol ? sol_ce : is_tec ? tec_ce : is_pb ? pb_ce : is_wcx ? wc_ce : is_lv ? lv_ce : 1'b0;
assign video_r      = is_sj ? sj_r : is_bj ? bj_r  : is_cal ? cal_r : is_twc ? twc_r : is_sol ? sol_r : is_tec ? tec_r : is_pb ? pb_r : is_wcx ? wc_r : is_lv ? lv_r : 8'd0;
assign video_g      = is_sj ? sj_g : is_bj ? bj_g  : is_cal ? cal_g : is_twc ? twc_g : is_sol ? sol_g : is_tec ? tec_g : is_pb ? pb_g : is_wcx ? wc_g : is_lv ? lv_g : 8'd0;
assign video_b      = is_sj ? sj_b : is_bj ? bj_b  : is_cal ? cal_b : is_twc ? twc_b : is_sol ? sol_b : is_tec ? tec_b : is_pb ? pb_b : is_wcx ? wc_b : is_lv ? lv_b : 8'd0;
assign video_hs     = is_sj ? sj_hs : is_bj ? bj_hs : is_cal ? cal_hs : is_twc ? twc_hs : is_sol ? sol_hs : is_tec ? tec_hs : is_pb ? pb_hs : is_wcx ? wc_hs : is_lv ? lv_hs : 1'b0;
assign video_vs     = is_sj ? sj_vs : is_bj ? bj_vs : is_cal ? cal_vs : is_twc ? twc_vs : is_sol ? sol_vs : is_tec ? tec_vs : is_pb ? pb_vs : is_wcx ? wc_vs : is_lv ? lv_vs : 1'b0;
assign video_hblank = is_sj ? sj_hb : is_bj ? bj_hb : is_cal ? cal_hb : is_twc ? twc_hb : is_sol ? sol_hb : is_tec ? tec_hb : is_pb ? pb_hb : is_wcx ? wc_hb : is_lv ? lv_hb : 1'b1;
assign video_vblank = is_sj ? sj_vb : is_bj ? bj_vb : is_cal ? cal_vb : is_twc ? twc_vb : is_sol ? sol_vb : is_tec ? tec_vb : is_pb ? pb_vb : is_wcx ? wc_vb : is_lv ? lv_vb : 1'b1;
assign audio_l      = is_sj ? sj_audio : is_bj ? bj_audio : is_cal ? cal_audio : is_twc ? twc_audio : is_sol ? sol_audio : is_tec ? tec_audio : is_pb ? pb_audio : is_wcx ? wc_audio : is_lv ? lv_audio : 16'sd0;
assign audio_r      = is_sj ? sj_audio : is_bj ? bj_audio : is_cal ? cal_audio : is_twc ? twc_audio : is_sol ? sol_audio : is_tec ? tec_audio : is_pb ? pb_audio : is_wcx ? wc_audio : is_lv ? lv_audio : 16'sd0;
assign hs_data_out  = is_sj ? sj_hs_d : is_bj ? bj_hs_d : is_cal ? cal_hs_d : is_twc ? twc_hs_d : is_sol ? sol_hs_d : is_tec ? tec_hs_d : is_pb ? pb_hs_d : is_wcx ? wc_hs_d : is_lv ? lv_hs_d : 8'd0;

endmodule
