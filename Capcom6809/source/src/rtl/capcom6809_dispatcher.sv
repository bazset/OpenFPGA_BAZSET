//============================================================================
//  capcom6809_dispatcher - Capcom6809 shared pools and board select
//  Copyright (C) 2026 Rodimus
//
//  Variants (game-ID byte 0): 1 gng board (gng map), 2 gng board (diamrun map), 3 srumbler, 4 sonson.
//============================================================================

module capcom6809_dispatcher
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic  [7:0] variant,
    input  logic  [7:0] core_byte,
    input  logic  [7:0] game_flags2,
    input  logic [167:0] rom_base,     // 7 x 24-bit index-0 role bases (0 MAIN, 1 SND, 2 PROM, 3 CHR, 4 TILE, 5 SPR, 6 MAIN_DDR)
    output logic        ce_pix,

    input  logic [47:0] in_ports,

    input  logic [24:0] ioctl_addr,
    input  logic  [7:0] ioctl_dout,
    input  logic        ioctl_wr0,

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

wire is_gng = variant == 8'd1 || variant == 8'd2;
wire is_srm = variant == 8'd3;
wire is_son = variant == 8'd4;

localparam chip_pool_pkg::m6809_i_t M6809_IDLE = '{reset_n: 1'b0, halt_n: 1'b1, cen4: 1'b0, e: 1'b0, q: 1'b0,
    irq_n: 1'b1, firq_n: 1'b1, nmi_n: 1'b1, mrdy: 1'b1, dmabreq_n: 1'b1, tsc: 1'b0, d: 8'h00};
localparam chip_pool_pkg::z80r_i_t Z80R_IDLE = '{reset_n: 1'b0, ce: 1'b0, wait_n: 1'b1, int_n: 1'b1, nmi_n: 1'b1,
    di: 8'hFF};
localparam chip_pool_pkg::ym2203sv_i_t YM2203_IDLE = '{rst: 1'b1, ce: 1'b0, ic_n: 1'b1, cs_n: 1'b1, we_n: 1'b1,
    rd_n: 1'b1, a0: 1'b0, din: 8'h00, ioa_in: 8'hFF, iob_in: 8'hFF};
localparam chip_pool_pkg::ay8910_i_t AY8910_IDLE = '{rst: 1'b1, ce: 1'b0, sel: 1'b1, bdir: 1'b0, bc2: 1'b1, bc1: 1'b0,
    din: 8'h00, ioa_in: 8'hFF, iob_in: 8'hFF, ym: 1'b0};

/////////////////////////////  Shared CPU / sound chip pool  /////////////////////////////

chip_pool_pkg::m6809_i_t    m6809_0_i, m6809_1_i;
chip_pool_pkg::m6809_o_t    m6809_0_o, m6809_1_o;
chip_pool_pkg::z80r_i_t     z80r_0_i;
chip_pool_pkg::z80r_o_t     z80r_0_o;
chip_pool_pkg::ym2203sv_i_t ym2203_0_i, ym2203_1_i;
chip_pool_pkg::ym2203sv_o_t ym2203_0_o, ym2203_1_o;
chip_pool_pkg::ay8910_i_t   ay8910_0_i, ay8910_1_i;
chip_pool_pkg::ay8910_o_t   ay8910_0_o, ay8910_1_o;

// m6809_0: main CPU, MC6809 (EXTAL = cen4; MRDY = video RAM waits) - users: gng (gng 6 MHz, diamrun), srumbler (8 MHz), sonson (6 MHz)
logic [15:0] m0_a;
logic  [7:0] m0_dout;
logic        m0_rw, m0_ba, m0_bs, m0_e, m0_q, m0_lic, m0_avma, m0_busy, m0_drive;
m6809sv #(.MODEL("MC6809")) m6809_0
(
    .clk(clk), .cen4(m6809_0_i.cen4), .e_in(1'b0), .q_in(1'b0), .reset_n(m6809_0_i.reset_n), .halt_n(m6809_0_i.halt_n),
    .nmi_n(m6809_0_i.nmi_n), .firq_n(m6809_0_i.firq_n), .irq_n(m6809_0_i.irq_n), .mrdy(m6809_0_i.mrdy),
    .dmabreq_n(m6809_0_i.dmabreq_n), .tsc(1'b0), .d(m6809_0_i.d),
    .a(m0_a), .dout(m0_dout), .rw(m0_rw), .ba(m0_ba), .bs(m0_bs), .e(m0_e), .q(m0_q), .lic(m0_lic), .avma(m0_avma),
    .busy(m0_busy), .drive(m0_drive)
);
assign m6809_0_o.a     = m0_a;
assign m6809_0_o.dout  = m0_dout;
assign m6809_0_o.rw    = m0_rw;
assign m6809_0_o.ba    = m0_ba;
assign m6809_0_o.bs    = m0_bs;
assign m6809_0_o.e     = m0_e;
assign m6809_0_o.q     = m0_q;
assign m6809_0_o.lic   = m0_lic;
assign m6809_0_o.avma  = m0_avma;
assign m6809_0_o.busy  = m0_busy;
assign m6809_0_o.drive = m0_drive;

// m6809_1: sound CPU, MC6809 - users: sonson (6 MHz; FIRQ from the main latch, IRQ 4 per frame)
logic [15:0] m1_a;
logic  [7:0] m1_dout;
logic        m1_rw, m1_ba, m1_bs, m1_e, m1_q, m1_lic, m1_avma, m1_busy, m1_drive;
m6809sv #(.MODEL("MC6809")) m6809_1
(
    .clk(clk), .cen4(m6809_1_i.cen4), .e_in(1'b0), .q_in(1'b0), .reset_n(m6809_1_i.reset_n), .halt_n(m6809_1_i.halt_n),
    .nmi_n(m6809_1_i.nmi_n), .firq_n(m6809_1_i.firq_n), .irq_n(m6809_1_i.irq_n), .mrdy(m6809_1_i.mrdy),
    .dmabreq_n(m6809_1_i.dmabreq_n), .tsc(1'b0), .d(m6809_1_i.d),
    .a(m1_a), .dout(m1_dout), .rw(m1_rw), .ba(m1_ba), .bs(m1_bs), .e(m1_e), .q(m1_q), .lic(m1_lic), .avma(m1_avma),
    .busy(m1_busy), .drive(m1_drive)
);
assign m6809_1_o.a     = m1_a;
assign m6809_1_o.dout  = m1_dout;
assign m6809_1_o.rw    = m1_rw;
assign m6809_1_o.ba    = m1_ba;
assign m6809_1_o.bs    = m1_bs;
assign m6809_1_o.e     = m1_e;
assign m6809_1_o.q     = m1_q;
assign m6809_1_o.lic   = m1_lic;
assign m6809_1_o.avma  = m1_avma;
assign m6809_1_o.busy  = m1_busy;
assign m6809_1_o.drive = m1_drive;

// z80r_0: sound Z80 (reset_n = LS259 SRES on gng) - users: gng (3 MHz), srumbler (4 MHz)
t80sv_z80r z80r_0 (.clk(clk), .i(z80r_0_i), .o(z80r_0_o));

// ym2203_0 / ym2203_1: YM2203 (SSG inside) - users: gng (1.5 MHz), srumbler (4 MHz; ym2203_0 /IRQ -> sound Z80)
ym2203sv_fleet ym2203_0 (.clk(clk), .i(ym2203_0_i), .o(ym2203_0_o));
ym2203sv_fleet ym2203_1 (.clk(clk), .i(ym2203_1_i), .o(ym2203_1_o));

// ay8910_0 / ay8910_1: AY-3-8910 - users: sonson (1.5 MHz)
ay8910sv_fleet #(.TYPE(0)) ay8910_0 (.clk(clk), .i(ay8910_0_i), .o(ay8910_0_o));
ay8910sv_fleet #(.TYPE(0)) ay8910_1 (.clk(clk), .i(ay8910_1_i), .o(ay8910_1_o));

/////////////////////////////  Shared ROM blocks  /////////////////////////////

// index-0 layout (tools/gen_mra.py): 0x00000 PRG store (112 KB), 0x1C000 PROM block (1 KB, read every pixel), 0x20000..
// DDR3 only; rom0 / rom2 = port B, rom1 / rom3 = port A (ioctl while reset is high, the board's second read port after).
logic [16:0] rom0_a, rom1_a;
logic  [7:0] rom0_d, rom1_d;
logic  [9:0] rom2_a, rom3_a;
logic  [7:0] rom2_d, rom3_d;

wire [16:0] prg_pa = reset ? ioctl_addr[16:0] : rom1_a;
wire  [9:0] prom_pa = reset ? ioctl_addr[9:0] : rom3_a;
wire        prg0_we = ioctl_wr0 && ioctl_addr[24:16] == 9'd0;
wire        prg1_we = ioctl_wr0 && ioctl_addr[24:15] == 10'd2;
wire        prg2_we = ioctl_wr0 && ioctl_addr[24:14] == 11'd6;
wire        prom_we = ioctl_wr0 && ioctl_addr[24:10] == 15'h70;

logic  [7:0] prg0_qa, prg0_qb, prg1_qa, prg1_qb, prg2_qa, prg2_qb;
logic  [1:0] rom0_sel, rom1_sel;

dpram_dc #(.widthad_a(16)) prg0
(
    .clock_a(clk), .address_a(prg_pa[15:0]), .data_a(ioctl_dout), .wren_a(prg0_we), .q_a(prg0_qa),
    .clock_b(clk), .address_b(rom0_a[15:0]), .data_b(8'd0), .wren_b(1'b0), .q_b(prg0_qb)
);
dpram_dc #(.widthad_a(15)) prg1
(
    .clock_a(clk), .address_a(prg_pa[14:0]), .data_a(ioctl_dout), .wren_a(prg1_we), .q_a(prg1_qa),
    .clock_b(clk), .address_b(rom0_a[14:0]), .data_b(8'd0), .wren_b(1'b0), .q_b(prg1_qb)
);
dpram_dc #(.widthad_a(14)) prg2
(
    .clock_a(clk), .address_a(prg_pa[13:0]), .data_a(ioctl_dout), .wren_a(prg2_we), .q_a(prg2_qa),
    .clock_b(clk), .address_b(rom0_a[13:0]), .data_b(8'd0), .wren_b(1'b0), .q_b(prg2_qb)
);
dpram_dc #(.widthad_a(10)) prom
(
    .clock_a(clk), .address_a(prom_pa), .data_a(ioctl_dout), .wren_a(prom_we), .q_a(rom3_d),
    .clock_b(clk), .address_b(rom2_a), .data_b(8'd0), .wren_b(1'b0), .q_b(rom2_d)
);

always_ff @(posedge clk) begin
    rom0_sel <= rom0_a[16:15];
    rom1_sel <= prg_pa[16:15];
end
assign rom0_d = !rom0_sel[1] ? prg0_qb : !rom0_sel[0] ? prg1_qb : prg2_qb;
assign rom1_d = !rom1_sel[1] ? prg0_qa : !rom1_sel[0] ? prg1_qa : prg2_qa;

// DDR3 rows: client 0 = the engine's graphics rows, client 1 = the board's program rows (srumbler main-ROM cache fill)
logic [1:0]        rr_req, rr_gnt, rr_rdy;
logic [1:0][24:0]  rr_addr;
logic [63:0]       rr_q;

rom_rows #(.N(2), .INFL(4)) rows
(
    .clk(clk), .reset(reset),
    .req(rr_req), .addr(rr_addr), .gnt(rr_gnt), .rdy(rr_rdy), .q(rr_q),
    .row_req(ddr_row_req), .row_addr(ddr_row_addr), .row_q(ddr_row_q), .row_rdy(ddr_row_rdy)
);

logic        eng_req;
logic [24:0] eng_addr;
logic  [1:0] b_rr_req;
logic [1:0][24:0] b_rr_addr;
assign rr_req  = {b_rr_req[1], eng_req};
assign rr_addr = {b_rr_addr[1], eng_addr};

/////////////////////////////  Shared Capcom tile / sprite engine  /////////////////////////////

// one engine for every board: raster, DDR3 row cache, drawer, line buffer (rtl/dispatcher/)
capvid_pkg::capvid_i_t cv_i, gng_cv_i, srm_cv_i, son_cv_i;
capvid_pkg::capvid_o_t cv_o;
assign cv_i = is_gng ? gng_cv_i : is_srm ? srm_cv_i : is_son ? son_cv_i : '0;

capvid_engine capvid
(
    .clk(clk), .reset(reset), .crt_flip(crt_flip), .h_adj(h_adj), .v_adj(v_adj),
    .i(cv_i), .o(cv_o),
    .dr_req(eng_req), .dr_addr(eng_addr), .dr_gnt(rr_gnt[0]), .dr_rdy(rr_rdy[0]), .dr_q(rr_q)
);

/////////////////////////////  Shared RAM pool  /////////////////////////////

// block map (8-bit, two ports each; block -> RAM per board):
//   B0 8K  gng: work 0000-1fff (sprites 1e00-1fff)   srumbler: work 0000-1fff        sonson: work 0000-0fff   port B = hiscore
//   B1 8K  gng: scroll RAM 2800-2fff (2K)             srumbler: bg 2000-3fff (8K)     sonson: video + colour 1000-17ff
//   B2 4K  gng: char RAM 2000-27ff (2K)               srumbler: fg 5000-5fff (4K)     sonson: sprite RAM 2020-207f
//   B3 2K  gng: sound RAM (Z80 c000-c7ff)             srumbler: sound RAM c000-c7ff   sonson: sound RAM (6809 0000-07ff)
//   B4 1K  gng: palette 3800-39ff (RG / B, 2 x 256)   srumbler: palette 7000-73ff     sonson: -
//   B5 512 gng: sprite DMA buffer (2114 x 2)          srumbler: sprite buffer         sonson: -
//   B6 1K  gng: sprite line buffers 2 x 256           srumbler: line buffers 2 x 512  sonson: line buffers 2 x 256
//   B7 256 gng: per-line object list 2 x 128          srumbler: per-line object list  sonson: -
//   B8 8K  srumbler: main-ROM DDR3 cache data (1024 rows x 8 bytes)
//   B9 1K  srumbler: main-ROM cache tags
localparam int RAM_BLOCKS = 10;

ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] pool_i, gng_pr_i, srm_pr_i, son_pr_i;
ram_pool_pkg::pram_o_t [RAM_BLOCKS-1:0] pool_o;

assign pool_i = is_gng ? gng_pr_i : is_srm ? srm_pr_i : is_son ? son_pr_i : '0;

function automatic int ram_aw(input int n);
    case (n)
        0, 1, 8: ram_aw = 13;
        2:       ram_aw = 12;
        3:       ram_aw = 11;
        5:       ram_aw = 9;
        7:       ram_aw = 8;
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

// gng board (variants 1 gng, 2 diamrun): rtl/boards/gng/
chip_pool_pkg::m6809_i_t    gng_m6809_0_i;
chip_pool_pkg::z80r_i_t     gng_z80r_0_i;
chip_pool_pkg::ym2203sv_i_t gng_ym2203_0_i, gng_ym2203_1_i;
logic [16:0] gng_rom0_a, gng_rom1_a;
logic  [9:0] gng_rom2_a, gng_rom3_a;
logic  [1:0] gng_rr_req;
logic [1:0][24:0] gng_rr_addr;
logic        gng_byte_en, gng_ce, gng_hs, gng_vs, gng_hb, gng_vb;
logic [24:0] gng_byte_addr;
logic  [7:0] gng_r, gng_g, gng_b, gng_hs_d;
logic signed [15:0] gng_audio;

gng_board gng
(
    .clk(clk), .reset(reset | ~is_gng), .pause(pause), .variant(variant), .rom_base(rom_base),
    .in_ports(in_ports),
    .m6809_0_i(gng_m6809_0_i), .m6809_0_o(m6809_0_o), .z80r_0_i(gng_z80r_0_i), .z80r_0_o(z80r_0_o),
    .ym2203_0_i(gng_ym2203_0_i), .ym2203_0_o(ym2203_0_o), .ym2203_1_i(gng_ym2203_1_i), .ym2203_1_o(ym2203_1_o),
    .rom0_a(gng_rom0_a), .rom0_d(rom0_d), .rom1_a(gng_rom1_a), .rom1_d(rom1_d),
    .cv_i(gng_cv_i), .cv_o(cv_o),
    .video_r(gng_r), .video_g(gng_g), .video_b(gng_b), .video_hs(gng_hs), .video_vs(gng_vs),
    .video_hblank(gng_hb), .video_vblank(gng_vb),
    .audio(gng_audio),
    .hs_address(hs_address), .hs_data_in(hs_data_in), .hs_data_out(gng_hs_d), .hs_write(hs_write),
    .pr_i(gng_pr_i), .pr_o(pool_o)
);
assign gng_ce = cv_o.ce_pix;
assign {gng_rom2_a, gng_rom3_a} = '0;
assign {gng_rr_req, gng_rr_addr, gng_byte_en, gng_byte_addr} = '0;

// srumbler board (variant 3): rtl/boards/srumbler/
chip_pool_pkg::m6809_i_t    srm_m6809_0_i;
chip_pool_pkg::z80r_i_t     srm_z80r_0_i;
chip_pool_pkg::ym2203sv_i_t srm_ym2203_0_i, srm_ym2203_1_i;
logic [16:0] srm_rom0_a, srm_rom1_a;
logic  [9:0] srm_rom2_a, srm_rom3_a;
logic  [1:0] srm_rr_req;
logic [1:0][24:0] srm_rr_addr;
logic        srm_byte_en, srm_ce, srm_hs, srm_vs, srm_hb, srm_vb;
logic [24:0] srm_byte_addr;
logic  [7:0] srm_r, srm_g, srm_b, srm_hs_d;
logic signed [15:0] srm_audio;
srumbler_board srumbler
(
    .clk(clk), .reset(reset | ~is_srm), .pause(pause), .rom_base(rom_base),
    .in_ports(in_ports),
    .m6809_0_i(srm_m6809_0_i), .m6809_0_o(m6809_0_o), .z80r_0_i(srm_z80r_0_i), .z80r_0_o(z80r_0_o),
    .ym2203_0_i(srm_ym2203_0_i), .ym2203_0_o(ym2203_0_o), .ym2203_1_i(srm_ym2203_1_i), .ym2203_1_o(ym2203_1_o),
    .rom1_a(srm_rom1_a), .rom1_d(rom1_d), .rom2_a(srm_rom2_a), .rom2_d(rom2_d), .rom3_a(srm_rom3_a), .rom3_d(rom3_d),
    .rr_req(srm_rr_req[1]), .rr_addr(srm_rr_addr[1]), .rr_gnt(rr_gnt[1]), .rr_rdy(rr_rdy[1]), .rr_q(rr_q),
    .cv_i(srm_cv_i), .cv_o(cv_o),
    .video_r(srm_r), .video_g(srm_g), .video_b(srm_b), .video_hs(srm_hs), .video_vs(srm_vs),
    .video_hblank(srm_hb), .video_vblank(srm_vb),
    .audio(srm_audio),
    .hs_address(hs_address), .hs_data_in(hs_data_in), .hs_data_out(srm_hs_d), .hs_write(hs_write),
    .pr_i(srm_pr_i), .pr_o(pool_o)
);
assign srm_ce         = cv_o.ce_pix;
assign srm_rom0_a     = '0;
assign srm_rr_req[0]  = 1'b0;
assign srm_rr_addr[0] = '0;
assign {srm_byte_en, srm_byte_addr} = '0;

// sonson board (variant 4): rtl/boards/sonson/
chip_pool_pkg::m6809_i_t    son_m6809_0_i, son_m6809_1_i;
chip_pool_pkg::ay8910_i_t   son_ay8910_0_i, son_ay8910_1_i;
logic [16:0] son_rom0_a, son_rom1_a;
logic  [9:0] son_rom2_a, son_rom3_a;
logic  [1:0] son_rr_req;
logic [1:0][24:0] son_rr_addr;
logic        son_byte_en, son_ce, son_hs, son_vs, son_hb, son_vb;
logic [24:0] son_byte_addr;
logic  [7:0] son_r, son_g, son_b, son_hs_d;
logic signed [15:0] son_audio;

sonson_board sonson
(
    .clk(clk), .reset(reset | ~is_son), .pause(pause), .rom_base(rom_base),
    .in_ports(in_ports),
    .m6809_0_i(son_m6809_0_i), .m6809_0_o(m6809_0_o), .m6809_1_i(son_m6809_1_i), .m6809_1_o(m6809_1_o),
    .ay8910_0_i(son_ay8910_0_i), .ay8910_0_o(ay8910_0_o), .ay8910_1_i(son_ay8910_1_i), .ay8910_1_o(ay8910_1_o),
    .rom0_a(son_rom0_a), .rom0_d(rom0_d), .rom1_a(son_rom1_a), .rom1_d(rom1_d),
    .rom2_a(son_rom2_a), .rom2_d(rom2_d), .rom3_a(son_rom3_a), .rom3_d(rom3_d),
    .cv_i(son_cv_i), .cv_o(cv_o),
    .video_r(son_r), .video_g(son_g), .video_b(son_b), .video_hs(son_hs), .video_vs(son_vs),
    .video_hblank(son_hb), .video_vblank(son_vb),
    .audio(son_audio),
    .hs_address(hs_address), .hs_data_in(hs_data_in), .hs_data_out(son_hs_d), .hs_write(hs_write),
    .pr_i(son_pr_i), .pr_o(pool_o)
);
assign son_ce = cv_o.ce_pix;
assign {son_rr_req, son_rr_addr, son_byte_en, son_byte_addr} = '0;

// variant muxes: pool slots
assign m6809_0_i  = is_gng ? gng_m6809_0_i  : is_srm ? srm_m6809_0_i  : is_son ? son_m6809_0_i : M6809_IDLE;
assign m6809_1_i  = is_son ? son_m6809_1_i  : M6809_IDLE;
assign z80r_0_i   = is_gng ? gng_z80r_0_i   : is_srm ? srm_z80r_0_i   : Z80R_IDLE;
assign ym2203_0_i = is_gng ? gng_ym2203_0_i : is_srm ? srm_ym2203_0_i : YM2203_IDLE;
assign ym2203_1_i = is_gng ? gng_ym2203_1_i : is_srm ? srm_ym2203_1_i : YM2203_IDLE;
assign ay8910_0_i = is_son ? son_ay8910_0_i : AY8910_IDLE;
assign ay8910_1_i = is_son ? son_ay8910_1_i : AY8910_IDLE;

// variant muxes: ROM ports, DDR3
assign rom0_a = is_gng ? gng_rom0_a : is_srm ? srm_rom0_a : is_son ? son_rom0_a : 17'd0;
assign rom1_a = is_gng ? gng_rom1_a : is_srm ? srm_rom1_a : is_son ? son_rom1_a : 17'd0;
assign rom2_a = is_gng ? gng_rom2_a : is_srm ? srm_rom2_a : is_son ? son_rom2_a : 10'd0;
assign rom3_a = is_gng ? gng_rom3_a : is_srm ? srm_rom3_a : is_son ? son_rom3_a : 10'd0;
assign b_rr_req      = is_gng ? gng_rr_req    : is_srm ? srm_rr_req    : is_son ? son_rr_req    : 2'd0;
assign b_rr_addr     = is_gng ? gng_rr_addr   : is_srm ? srm_rr_addr   : is_son ? son_rr_addr   : '0;
assign ddr_byte_en   = is_gng ? gng_byte_en   : is_srm ? srm_byte_en   : is_son ? son_byte_en   : 1'b0;
assign ddr_byte_addr = is_gng ? gng_byte_addr : is_srm ? srm_byte_addr : is_son ? son_byte_addr : 25'd0;

// variant muxes: video, audio, hiscore
assign ce_pix       = is_gng ? gng_ce : is_srm ? srm_ce : is_son ? son_ce : 1'b0;
assign video_r      = is_gng ? gng_r  : is_srm ? srm_r  : is_son ? son_r  : 8'd0;
assign video_g      = is_gng ? gng_g  : is_srm ? srm_g  : is_son ? son_g  : 8'd0;
assign video_b      = is_gng ? gng_b  : is_srm ? srm_b  : is_son ? son_b  : 8'd0;
assign video_hs     = is_gng ? gng_hs : is_srm ? srm_hs : is_son ? son_hs : 1'b0;
assign video_vs     = is_gng ? gng_vs : is_srm ? srm_vs : is_son ? son_vs : 1'b0;
assign video_hblank = is_gng ? gng_hb : is_srm ? srm_hb : is_son ? son_hb : 1'b1;
assign video_vblank = is_gng ? gng_vb : is_srm ? srm_vb : is_son ? son_vb : 1'b1;
assign audio_l      = is_gng ? gng_audio : is_srm ? srm_audio : is_son ? son_audio : 16'sd0;
assign audio_r      = audio_l;
assign hs_data_out  = is_gng ? gng_hs_d : is_srm ? srm_hs_d : is_son ? son_hs_d : 8'd0;

endmodule
