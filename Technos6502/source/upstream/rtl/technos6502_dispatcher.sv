//============================================================================
//  technos6502_dispatcher - Technos6502 shared pools and board select
//  Copyright (C) 2026 Rodimus
//
//  Variants (MRA game-ID byte 0): 0 test card, 1 bogeyman, 2 mystston, 3 dogfgt, 4 tagteam, 5 matmania,
//  6 ssozumo, 7 maniach, 8 renegade, 9 renegade without MCU, 10 spdodgeb, 11 vball. Boards drive the pool buses below; the variant picks the owner.
//============================================================================

module technos6502_dispatcher
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic  [7:0] variant,
    input  logic  [7:0] core_byte,
    input  logic  [7:0] game_flags2,
    output logic        ce_pix,

    input  logic [63:0] in_ports,

    input  logic [24:0] ioctl_addr,
    input  logic  [7:0] ioctl_dout,
    input  logic        ioctl_wr0,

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
    input  logic        hs_write,
    input  logic        hs_access,     // hiscore module reading / writing RAM (CPUs paused)

    // DDR3 row reads (ddr_rom row port: index-0 byte address, 8-byte aligned word, answers in request order)
    output logic        ddr_row_req,
    output logic [24:0] ddr_row_addr,
    input  logic [63:0] ddr_row_q,
    input  logic        ddr_row_rdy,
    output logic        ddr_byte_en,
    output logic [24:0] ddr_byte_addr,
    input  logic  [7:0] ddr_byte_q,
    input  logic        ddr_byte_rdy
);

wire is_tc  = variant == 8'd0;
wire is_bog = variant == 8'd1;
wire is_mys = variant == 8'd2;
wire is_dog = variant == 8'd3;
wire is_tag = variant == 8'd4;
wire is_mat = variant == 8'd5;
wire is_sso = variant == 8'd6;
wire is_man = variant == 8'd7;
wire is_ren = variant == 8'd8 || variant == 8'd9;
wire is_spd = variant == 8'd10;
wire is_vb  = variant == 8'd11;
wire is_ks  = is_ren | is_spd | is_vb;

localparam int ROM_AW      = 18;
localparam int STORE_BYTES = 'h36000;
localparam int STORE_PAGES = STORE_BYTES / 4096;
localparam int PROM_BASE   = 'h36000;
localparam int MCU_BASE    = 'h36800;

localparam chip_pool_pkg::t65_i_t       T65_IDLE = '0;
localparam chip_pool_pkg::ay8910_i_t    AY_IDLE  = {1'b1, {($bits(chip_pool_pkg::ay8910_i_t) - 1){1'b0}}};
localparam chip_pool_pkg::mc68705p3_i_t MCU_IDLE = {1'b1, {($bits(chip_pool_pkg::mc68705p3_i_t) - 1){1'b0}}};
// m6809 idle: held in reset, HALT / IRQ / FIRQ / NMI inactive, E / Q low
localparam chip_pool_pkg::m6809_i_t     M6809_IDLE = '{reset_n: 1'b0, halt_n: 1'b1, cen4: 1'b0, e: 1'b0, q: 1'b0,
                                                       irq_n: 1'b1, firq_n: 1'b1, nmi_n: 1'b1, mrdy: 1'b1,
                                                       dmabreq_n: 1'b1, tsc: 1'b0, d: 8'h00};
// ym3526 idle: held in power-on reset, bus inactive
localparam chip_pool_pkg::ym3526_i_t    YM_IDLE = '{rst: 1'b1, ce: 1'b0, cs_n: 1'b1, we_n: 1'b1, rd_n: 1'b1, a0: 1'b0,
                                                    din: 8'h00, ic_n: 1'b1, opl2: 1'b0, mem_ack: 1'b0,
                                                    mem_rd: 8'h00, kb_in: 8'h00, io_in: 4'h0};

/////////////////////////////  Shared CPU / sound chip pool  /////////////////////////////

chip_pool_pkg::t65_i_t       t65_0_i, t65_1_i;
chip_pool_pkg::t65_o_t       t65_0_o, t65_1_o;
chip_pool_pkg::ay8910_i_t    ay8910_0_i, ay8910_1_i;
chip_pool_pkg::ay8910_o_t    ay8910_0_o, ay8910_1_o;
chip_pool_pkg::mc68705p3_i_t mc68705p3_0_i;
chip_pool_pkg::mc68705p3_o_t mc68705p3_0_o;
chip_pool_pkg::m6809_i_t    m6809_0_i;
chip_pool_pkg::m6809_o_t    m6809_0_o;
chip_pool_pkg::ym3526_i_t    ym3526_0_i;
chip_pool_pkg::ym3526_o_t    ym3526_0_o;

// t65_0: main CPU (M6502, 1.5 MHz) - bogeyman, mystston, dogfgt, tagteam, matmania, ssozumo, maniach
chip_pool_pkg::t65_o_t t65_0_w;
logic                  t65_0_sync;
t65sv_t65 u_t65_0 (.clk(clk), .i(t65_0_i), .o(t65_0_w), .sync(t65_0_sync));
assign t65_0_o.a    = t65_0_w.a;
assign t65_0_o.dout = t65_0_w.dout;
assign t65_0_o.rw   = t65_0_w.rw;
assign t65_0_o.sync = t65_0_sync;

// t65_1: second M6502 - dogfgt sub CPU (1.5 MHz), tagteam / matmania sound (1 MHz), ssozumo sound (975 kHz)
chip_pool_pkg::t65_o_t t65_1_w;
logic                  t65_1_sync;
t65sv_t65 u_t65_1 (.clk(clk), .i(t65_1_i), .o(t65_1_w), .sync(t65_1_sync));
assign t65_1_o.a    = t65_1_w.a;
assign t65_1_o.dout = t65_1_w.dout;
assign t65_1_o.rw   = t65_1_w.rw;
assign t65_1_o.sync = t65_1_sync;

// ay8910_0 / ay8910_1: PSG pair, 1.5 MHz - bogeyman (YM2149), mystston (AY), dogfgt (YM2149), tagteam (AY),
// matmania (AY), ssozumo (YM2149). TYPE 4: each board drives ay8910_i_t.ym (1 = YM2149, 0 = AY-3-8910)
localparam int AY_TYPE = 4;
ay8910sv_fleet #(.TYPE(AY_TYPE)) u_ay8910_0 (.clk(clk), .i(ay8910_0_i), .o(ay8910_0_o));
ay8910sv_fleet #(.TYPE(AY_TYPE)) u_ay8910_1 (.clk(clk), .i(ay8910_1_i), .o(ay8910_1_o));

// mc68705p3_0: MC68705P5 / P3 MCU (3 MHz oscillator) - maniach, renegade. rom_* = the dispatcher's index-0 decode (MCU EPROM at
// 0x36800); a board leaves those fields 0
logic       mcu_rom_wr;
logic [7:0] mcu_pa_out, mcu_pa_latch, mcu_pb_out, mcu_pb_ddr;
logic [3:0] mcu_pc_out, mcu_pc_ddr;
logic       mcu_pa_stb;

assign mcu_rom_wr = ioctl_wr0 && ioctl_addr[24:11] == 14'(MCU_BASE >> 11);

mc68705p3 u_mc68705p3_0
(
    .clk(clk), .ce_4m(mc68705p3_0_i.ce_4m), .reset(mc68705p3_0_i.reset), .irq_n(mc68705p3_0_i.irq_n),
    .pa_in(mc68705p3_0_i.pa_in), .pa_out(mcu_pa_out), .pa_latch_out(mcu_pa_latch), .pa_wr_stb(mcu_pa_stb),
    .pb_in(mc68705p3_0_i.pb_in), .pb_out(mcu_pb_out), .pb_ddr(mcu_pb_ddr),
    .pc_in(mc68705p3_0_i.pc_in[3:0]), .pd_in(mc68705p3_0_i.pd_in), .an_in(mc68705p3_0_i.an_in), .pc_out(mcu_pc_out), .pc_ddr(mcu_pc_ddr),
    .rom_wr(mcu_rom_wr), .rom_addr(ioctl_addr[10:0]), .rom_data(ioctl_dout)
);
assign mc68705p3_0_o.pa_out       = mcu_pa_out;
assign mc68705p3_0_o.pa_latch_out = mcu_pa_latch;
assign mc68705p3_0_o.pa_wr_stb    = mcu_pa_stb;
assign mc68705p3_0_o.pb_out       = mcu_pb_out;
assign mc68705p3_0_o.pb_ddr       = mcu_pb_ddr;
assign mc68705p3_0_o.pc_out       = {4'h0, mcu_pc_out};      // P3: port C is 4 bits
assign mc68705p3_0_o.pc_ddr       = {4'h0, mcu_pc_ddr};

// m6809_0: MC6809E sound CPU (1.5 MHz) - maniach, renegade, spdodgeb: chips-repo m6809sv (E / Q levels from the board)
m6809sv #(.MODEL("MC6809E")) m6809_0
(
    .clk(clk), .cen4(1'b0), .e_in(m6809_0_i.e), .q_in(m6809_0_i.q), .reset_n(m6809_0_i.reset_n),
    .halt_n(m6809_0_i.halt_n), .nmi_n(m6809_0_i.nmi_n), .firq_n(m6809_0_i.firq_n), .irq_n(m6809_0_i.irq_n),
    .mrdy(1'b1), .dmabreq_n(1'b1), .tsc(1'b0), .d(m6809_0_i.d),
    .a(m6809_0_o.a), .dout(m6809_0_o.dout), .rw(m6809_0_o.rw), .ba(m6809_0_o.ba), .bs(m6809_0_o.bs),
    .e(m6809_0_o.e), .q(m6809_0_o.q), .lic(m6809_0_o.lic), .avma(m6809_0_o.avma),
    .busy(m6809_0_o.busy), .drive(m6809_0_o.drive)
);

// ym3526_0: 3 MHz, YM3526 - maniach, renegade; YM3812 - spdodgeb
ym3526sv_fleet #(.TYPE(2)) u_ym3526_0 (.clk(clk), .i(ym3526_0_i), .o(ym3526_0_o));

// m680x_0: HD63701Y0 input MCU, mode 2 (expanded with ROM) - spdodgeb. p5_in: IRQ1 IRQ2 MR HALT IS on bits 0-4, active low
chip_pool_pkg::m680x_i_t    m680x_0_i;
chip_pool_pkg::m680x_o_t    m680x_0_o;
chip_pool_pkg::z80_i_t      z80_0_i;
chip_pool_pkg::z80_o_t      z80_0_o;
chip_pool_pkg::ym2151_i_t   ym2151_0_i;
chip_pool_pkg::ym2151_o_t   ym2151_0_o;
chip_pool_pkg::okim6295_i_t okim6295_0_i;
chip_pool_pkg::okim6295_o_t okim6295_0_o;
chip_pool_pkg::msm5205_i_t  msm5205_0_i, msm5205_1_i;
chip_pool_pkg::msm5205_o_t  msm5205_0_o, msm5205_1_o;
/* verilator lint_off PINCONNECTEMPTY */
m6301ysv #(.MODEL("HD63701Y0")) u_m680x_0
(
    .clk(clk), .cen4(m680x_0_i.cen4), .reset_n(m680x_0_i.reset_n), .mode(2'd2), .nmi_n(m680x_0_i.nmi_n), .d(m680x_0_i.d),
    .a(m680x_0_o.a), .dout(m680x_0_o.dout), .rw(m680x_0_o.rw), .x_cs(m680x_0_o.x_cs), .ba(m680x_0_o.ba), .e(m680x_0_o.e), .q(m680x_0_o.q),
    .cyc_end(), .rom_a(m680x_0_o.rom_a), .rom_d(m680x_0_i.rom_d),
    .p1_in(m680x_0_i.p1_in), .p2_in(m680x_0_i.p2_in), .p3_in(m680x_0_i.p3_in), .p4_in(m680x_0_i.p4_in), .p5_in(m680x_0_i.p5_in), .p6_in(m680x_0_i.p6_in),
    .p1_out(m680x_0_o.p1_out), .p2_out(m680x_0_o.p2_out), .p3_out(m680x_0_o.p3_out), .p4_out(m680x_0_o.p4_out), .p5_out(m680x_0_o.p5_out),
    .p6_out(m680x_0_o.p6_out), .p7_out(m680x_0_o.p7_out),
    .p1_ddr(m680x_0_o.p1_ddr), .p2_ddr(m680x_0_o.p2_ddr), .p3_ddr(m680x_0_o.p3_ddr), .p4_ddr(m680x_0_o.p4_ddr), .p5_ddr(m680x_0_o.p5_ddr),
    .p6_ddr(m680x_0_o.p6_ddr)
);
assign m680x_0_o.vma    = m680x_0_o.x_cs;
assign m680x_0_o.os3_n  = 1'b1;
assign m680x_0_o.p7_ddr = 8'hFF;

/* verilator lint_on PINCONNECTEMPTY */

// z80_0, ym2151_0, okim6295_0: vball
t80sv_z80 u_z80_0 (.clk(clk), .reset_n(~reset & is_vb), .i(z80_0_i), .o(z80_0_o));
ym2151sv_fleet u_ym2151_0 (.clk(clk), .i(ym2151_0_i), .o(ym2151_0_o));
okim6295 u_okim6295_0
(
    .clk(clk), .reset(okim6295_0_i.reset), .cen(okim6295_0_i.cen), .pin7(okim6295_0_i.pin7), .vrst(okim6295_0_i.vrst), .wr(okim6295_0_i.wr),
    .din(okim6295_0_i.din), .dout(okim6295_0_o.dout), .idle(okim6295_0_o.idle), .rom_addr(okim6295_0_o.rom_addr), .rom_rd(okim6295_0_o.rom_rd),
    .rom_data(okim6295_0_i.rom_data), .rom_ok(okim6295_0_i.rom_ok), .sample(okim6295_0_o.sample), .sample_ce(okim6295_0_o.sample_ce)
);
// renegade (0), spdodgeb (both)
msm5205 u_msm5205_0 (.clk(clk), .step(msm5205_0_i.step), .rst(msm5205_0_i.rst), .data(msm5205_0_i.data), .signal(msm5205_0_o.signal));
msm5205 u_msm5205_1 (.clk(clk), .step(msm5205_1_i.step), .rst(msm5205_1_i.rst), .data(msm5205_1_i.data), .signal(msm5205_1_o.signal));

// vball clock enables from 48 MHz: 3.579545 = 105 / 1408, 1.056 = 11 / 500
logic [10:0] fm_acc;
logic  [8:0] oki_acc;
logic        ce_fm, ce_oki;
always_ff @(posedge clk) begin
    ce_fm   <= fm_acc >= 11'd1303;
    fm_acc  <= fm_acc >= 11'd1303 ? fm_acc - 11'd1303 : fm_acc + 11'd105;
    ce_oki  <= oki_acc >= 9'd489;
    oki_acc <= oki_acc >= 9'd489 ? oki_acc - 9'd489 : oki_acc + 9'd11;
end

/////////////////////////////  Shared ROM blocks  /////////////////////////////

//   index 0 (tools/gen_mra.py): 0x00000-0x35FFF packed store, per-board region bases (largest board maniach);
//   0x36000-0x361FF colour PROMs (own block: read every pixel with the tile / sprite fetch); 0x36800-0x36FFF maniach
//   MCU EPROM (into mc68705p3_0); 0x40000+ matmania / maniach / ssozumo sprites = DDR3 (ROM_OFFCHIP, ddr_rom row port)
//   Store = power-of-two banks for each set bit of STORE_PAGES (128K + 64K + 16K + 8K), largest at 0.
//   rom0 = port B; rom1 = port A (the download writes it while ioctl_wr0)
//   renegade / spdodgeb / vball: 00000 main (bank 0, bank 1, 8000-FFFF), 10000 sound, 18000 renegade characters, spdodgeb
//   MCU (PROMs at 1C000), vball PROMs. DDR3: 080000 tiles, 100000 sprites, 180000 samples
logic [ROM_AW-1:0] rom0_a, rom1_a;
logic        [7:0] rom0_d, rom1_d;
logic        [8:0] prom_a;
logic        [7:0] prom_d;

wire        st_wr = ioctl_wr0 && ioctl_addr < 25'(STORE_BYTES);
wire  [7:0] st_qa [0:5];
wire  [7:0] st_qb [0:5];
logic [5:0] rom0_pg, rom1_pg;

genvar sb;
generate
    for (sb = 0; sb < 6; sb = sb + 1) begin : store
        if (((STORE_PAGES >> sb) & 1) != 0) begin : bank
            localparam int BAW = 12 + sb;
            localparam int BPG = ((STORE_PAGES >> (sb + 1)) << 1);
            dpram_dc #(.widthad_a(BAW)) rom
            (
                .clock_a(clk), .address_a(st_wr ? ioctl_addr[BAW-1:0] : rom1_a[BAW-1:0]), .data_a(ioctl_dout),
                .wren_a(st_wr && (ioctl_addr[ROM_AW-1:BAW] == (ROM_AW-BAW)'(BPG))),
                .q_a(st_qa[sb]),
                .clock_b(clk), .address_b(rom0_a[BAW-1:0]), .data_b(8'd0), .wren_b(1'b0),
                .q_b(st_qb[sb])
            );
        end else begin : none
            assign st_qa[sb] = 8'd0;
            assign st_qb[sb] = 8'd0;
        end
    end
endgenerate

always_ff @(posedge clk) begin
    rom0_pg <= rom0_a[ROM_AW-1:12];
    rom1_pg <= rom1_a[ROM_AW-1:12];
end

always_comb begin
    rom0_d = 8'd0;
    rom1_d = 8'd0;
    for (int k = 0; k < 6; k++) begin
        if (((STORE_PAGES >> k) & 1) != 0 && (int'(rom0_pg) >> k) == ((STORE_PAGES >> (k + 1)) << 1)) rom0_d = st_qb[k];
        if (((STORE_PAGES >> k) & 1) != 0 && (int'(rom1_pg) >> k) == ((STORE_PAGES >> (k + 1)) << 1)) rom1_d = st_qa[k];
    end
end

dpram_dc #(.widthad_a(9)) prom
(
    .clock_a(clk), .address_a(ioctl_addr[8:0]), .data_a(ioctl_dout),
    .wren_a(ioctl_wr0 && ioctl_addr[24:9] == 16'(PROM_BASE >> 9)),
    .q_a(),
    .clock_b(clk), .address_b(prom_a), .data_b(8'd0), .wren_b(1'b0),
    .q_b(prom_d)
);

/////////////////////////////  Shared RAM pool  /////////////////////////////

//   block 0 (8K)  CPU work RAM, port A = main CPU, port B = the board's second user + hiscore (under hs_pause):
//                 bogeyman 0000-17FF; mystston 0000-0FFF (incl. sprites 0780-07DF, port B = sprite reader);
//                 dogfgt main/sub shared 2K (port B = sub CPU); tagteam 0000-07FF;
//                 matmania / maniach 0000-07FF (incl. sprites 0780-07DF); ssozumo 0000-07FF (incl. sprites 0780-07FF)
//   block 1 (1K)  separate sprite RAM, port B = sprite reader: bogeyman 2800-2BFF; dogfgt 0F80-0FDF
//   block 2 (2K)  tile layer A (video + colour), port B = video: bogeyman fg 1800-1FFF; mystston fg 1000-17FF;
//                 dogfgt bg 1000-17FF; tagteam 4800-4FFF (mirrors 4000-47FF); matmania / maniach bg 1000-17FF;
//                 ssozumo bg 2000-27FF. Hiscore: mystston 1033-103A
//   block 3 (2K)  tile layer B, port B = video: bogeyman bg 2000-21FF; mystston bg 1800-1FFF;
//                 matmania / maniach fg pages 2000-27FF; ssozumo fg 3000-37FF; dogfgt sub CPU work RAM 0000-07FF
//   block 4 (32K) dogfgt bitmap 3 x 8K planes (CPU window 2000-3FFF, plane select); sound CPU RAM:
//                 tagteam 1K, matmania 512, ssozumo 512, maniach 4K
//   block 5 (512) sprite line buffer, 2 halves x 256 pixels (line parity): port A = the board's sprite engine,
//                 port B = display read + clear (every board with sprites)
//   renegade / spdodgeb / vball (port B = ks_video): 0 work RAM; 1 sprites 000, renegade palette 200; 2 renegade text map,
//                 spdodgeb sound RAM low; 3 spdodgeb sound RAM high, vball sound RAM; 4 tile map 0000, tile cache 2000,
//                 renegade sound RAM 4000; 5 sprite line buffers
//   private: palette registers (bogeyman 16, mystston 32, dogfgt 16, matmania / maniach / ssozumo 48 bytes) are
//            under 64 entries = board registers, not RAM
localparam int RAM_BLOCKS = 6;

ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] pool_i;
ram_pool_pkg::pram_o_t [RAM_BLOCKS-1:0] pool_o;

function automatic int ram_aw(input int n);
    case (n)
        0:       ram_aw = 13;
        1:       ram_aw = 10;
        4:       ram_aw = 15;
        5:       ram_aw = 9;
        default: ram_aw = 11;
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

typedef struct packed {
    logic        ce;
    logic  [7:0] r;
    logic  [7:0] g;
    logic  [7:0] b;
    logic        hs;
    logic        vs;
    logic        hb;
    logic        vb;
    logic [15:0] audio;
    logic  [7:0] hs_d;
} bout_t;

localparam bout_t BOUT_IDLE = '0;

// test card (variant 0): delete with rtl/boards/testcard/ when the first real board lands
logic [11:0] tc_rom_a;
bout_t       tc_o;
logic [15:0] tc_audio;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] tc_pr_i;

assign tc_pr_i[RAM_BLOCKS-1:1] = '0;
assign tc_o.audio = tc_audio;

testcard_board testcard
(
    .clk(clk),
    .reset(reset | ~is_tc),
    .pause(pause),
    .ce_pix(tc_o.ce),
    .in_ports(in_ports[47:0]),
    .rom_a(tc_rom_a),
    .rom_d(rom0_d),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(tc_o.r),
    .video_g(tc_o.g),
    .video_b(tc_o.b),
    .video_hs(tc_o.hs),
    .video_vs(tc_o.vs),
    .video_hblank(tc_o.hb),
    .video_vblank(tc_o.vb),
    .audio(tc_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(tc_o.hs_d),
    .hs_write(hs_write),
    .pr_i(tc_pr_i[0:0]),
    .pr_o(pool_o[0:0])
);

// bogeyman (variant 1): t65_0, ay8910_0 / 1, RAM blocks 0-3 + 5
chip_pool_pkg::t65_i_t    bog_t65_0_i;
chip_pool_pkg::ay8910_i_t bog_ay8910_0_i, bog_ay8910_1_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] bog_pr_i;
logic [ROM_AW-1:0] bog_rom0_a, bog_rom1_a;
logic        [8:0] bog_prom_a;
bout_t             bog_o;
logic       [15:0] bog_audio;

assign bog_o.audio = bog_audio;

// Bogey Manor is a ROT180 game (bogeyman.cpp GAME line): its whole-picture mirror is on by default and the OSD
// Flip Screen turns it back.
bogeyman_board bogeyman
(
    .clk(clk),
    .reset(reset | ~is_bog),
    .pause(pause),
    .ce_pix(bog_o.ce),
    .in_ports(in_ports[47:0]),
    .t65_0_i(bog_t65_0_i),
    .t65_0_o(t65_0_o),
    .ay8910_0_i(bog_ay8910_0_i),
    .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(bog_ay8910_1_i),
    .ay8910_1_o(ay8910_1_o),
    .rom0_a(bog_rom0_a),
    .rom0_d(rom0_d),
    .rom1_a(bog_rom1_a),
    .rom1_d(rom1_d),
    .prom_a(bog_prom_a),
    .prom_d(prom_d),
    .pr_i(bog_pr_i),
    .pr_o(pool_o),
    .crt_flip(~crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(bog_o.r),
    .video_g(bog_o.g),
    .video_b(bog_o.b),
    .video_hs(bog_o.hs),
    .video_vs(bog_o.vs),
    .video_hblank(bog_o.hb),
    .video_vblank(bog_o.vb),
    .audio(bog_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(bog_o.hs_d),
    .hs_write(hs_write)
);

// mystston (variant 2): t65_0, ay8910_0 / 1, RAM blocks 0, 2, 3 + 5
chip_pool_pkg::t65_i_t    mys_t65_0_i;
chip_pool_pkg::ay8910_i_t mys_ay8910_0_i, mys_ay8910_1_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] mys_pr_i;
logic [ROM_AW-1:0] mys_rom0_a, mys_rom1_a;
logic        [8:0] mys_prom_a;
bout_t             mys_o;
logic       [15:0] mys_audio;

assign mys_o.audio = mys_audio;

mystston_board mystston
(
    .clk(clk),
    .reset(reset | ~is_mys),
    .pause(pause),
    .ce_pix(mys_o.ce),
    .in_ports(in_ports[47:0]),
    .t65_0_i(mys_t65_0_i),
    .t65_0_o(t65_0_o),
    .ay8910_0_i(mys_ay8910_0_i),
    .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(mys_ay8910_1_i),
    .ay8910_1_o(ay8910_1_o),
    .rom0_a(mys_rom0_a),
    .rom0_d(rom0_d),
    .rom1_a(mys_rom1_a),
    .rom1_d(rom1_d),
    .prom_a(mys_prom_a),
    .prom_d(prom_d),
    .pr_i(mys_pr_i),
    .pr_o(pool_o),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(mys_o.r),
    .video_g(mys_o.g),
    .video_b(mys_o.b),
    .video_hs(mys_o.hs),
    .video_vs(mys_o.vs),
    .video_hblank(mys_o.hb),
    .video_vblank(mys_o.vb),
    .audio(mys_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(mys_o.hs_d),
    .hs_write(hs_write),
    .hs_access(hs_access)
);

// dogfgt (variant 3): t65_0 main, t65_1 sub, ay8910_0 / 1, RAM blocks 0-5
chip_pool_pkg::t65_i_t    dog_t65_0_i, dog_t65_1_i;
chip_pool_pkg::ay8910_i_t dog_ay8910_0_i, dog_ay8910_1_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] dog_pr_i;
logic [ROM_AW-1:0] dog_rom0_a, dog_rom1_a;
logic        [8:0] dog_prom_a;
bout_t             dog_o;
logic       [15:0] dog_audio;

assign dog_o.audio = dog_audio;

dogfgt_board dogfgt
(
    .clk(clk),
    .reset(reset | ~is_dog),
    .pause(pause),
    .ce_pix(dog_o.ce),
    .in_ports(in_ports[47:0]),
    .t65_0_i(dog_t65_0_i),
    .t65_0_o(t65_0_o),
    .t65_1_i(dog_t65_1_i),
    .t65_1_o(t65_1_o),
    .ay8910_0_i(dog_ay8910_0_i),
    .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(dog_ay8910_1_i),
    .ay8910_1_o(ay8910_1_o),
    .rom0_a(dog_rom0_a),
    .rom0_d(rom0_d),
    .rom1_a(dog_rom1_a),
    .rom1_d(rom1_d),
    .prom_a(dog_prom_a),
    .prom_d(prom_d),
    .pr_i(dog_pr_i),
    .pr_o(pool_o),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(dog_o.r),
    .video_g(dog_o.g),
    .video_b(dog_o.b),
    .video_hs(dog_o.hs),
    .video_vs(dog_o.vs),
    .video_hblank(dog_o.hb),
    .video_vblank(dog_o.vb),
    .audio(dog_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(dog_o.hs_d),
    .hs_write(hs_write),
    .hs_access(hs_access)
);

// tagteam (variant 4): t65_0 main, t65_1 sound, ay8910_0 / 1, RAM blocks 0, 2, 4, 5
chip_pool_pkg::t65_i_t    tag_t65_0_i, tag_t65_1_i;
chip_pool_pkg::ay8910_i_t tag_ay8910_0_i, tag_ay8910_1_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] tag_pr_i;
logic [ROM_AW-1:0] tag_rom0_a, tag_rom1_a;
logic        [8:0] tag_prom_a;
bout_t             tag_o;
logic       [15:0] tag_audio;

assign tag_o.audio = tag_audio;

tagteam_board tagteam
(
    .clk(clk),
    .reset(reset | ~is_tag),
    .pause(pause),
    .ce_pix(tag_o.ce),
    .in_ports(in_ports[47:0]),
    .t65_0_i(tag_t65_0_i),
    .t65_0_o(t65_0_o),
    .t65_1_i(tag_t65_1_i),
    .t65_1_o(t65_1_o),
    .ay8910_0_i(tag_ay8910_0_i),
    .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(tag_ay8910_1_i),
    .ay8910_1_o(ay8910_1_o),
    .rom0_a(tag_rom0_a),
    .rom0_d(rom0_d),
    .rom1_a(tag_rom1_a),
    .rom1_d(rom1_d),
    .prom_a(tag_prom_a),
    .prom_d(prom_d),
    .pr_i(tag_pr_i),
    .pr_o(pool_o),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(tag_o.r),
    .video_g(tag_o.g),
    .video_b(tag_o.b),
    .video_hs(tag_o.hs),
    .video_vs(tag_o.vs),
    .video_hblank(tag_o.hb),
    .video_vblank(tag_o.vb),
    .audio(tag_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(tag_o.hs_d),
    .hs_write(hs_write)
);

// matmania / excthour (variant 5): t65_0 main, t65_1 sound, ay8910_0 / 1, RAM blocks 0, 2, 3, 4, 5, DDR3 row port
chip_pool_pkg::t65_i_t    mat_t65_0_i, mat_t65_1_i;
chip_pool_pkg::ay8910_i_t mat_ay8910_0_i, mat_ay8910_1_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] mat_pr_i;
logic [ROM_AW-1:0] mat_rom0_a, mat_rom1_a;
logic        [8:0] mat_prom_a;
bout_t             mat_o;
logic              mat_row_req;
logic       [24:0] mat_row_addr;
logic       [15:0] mat_audio;

assign mat_o.audio = mat_audio;

matmania_board matmania
(
    .clk(clk),
    .reset(reset | ~is_mat),
    .pause(pause),
    .ce_pix(mat_o.ce),
    .in_ports(in_ports[47:0]),
    .t65_0_i(mat_t65_0_i),
    .t65_0_o(t65_0_o),
    .t65_1_i(mat_t65_1_i),
    .t65_1_o(t65_1_o),
    .ay8910_0_i(mat_ay8910_0_i),
    .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(mat_ay8910_1_i),
    .ay8910_1_o(ay8910_1_o),
    .rom0_a(mat_rom0_a),
    .rom0_d(rom0_d),
    .rom1_a(mat_rom1_a),
    .rom1_d(rom1_d),
    .prom_a(mat_prom_a),
    .prom_d(prom_d),
    .ddr_row_req(mat_row_req),
    .ddr_row_addr(mat_row_addr),
    .ddr_row_q(ddr_row_q),
    .ddr_row_rdy(ddr_row_rdy),
    .pr_i(mat_pr_i),
    .pr_o(pool_o),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(mat_o.r),
    .video_g(mat_o.g),
    .video_b(mat_o.b),
    .video_hs(mat_o.hs),
    .video_vs(mat_o.vs),
    .video_hblank(mat_o.hb),
    .video_vblank(mat_o.vb),
    .audio(mat_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(mat_o.hs_d),
    .hs_write(hs_write),
    .hs_access(hs_access)
);

// ssozumo (variant 6): t65_0 main, t65_1 sound, ay8910_0 / 1, RAM blocks 0, 2, 3, 4, 5, DDR3 row port
chip_pool_pkg::t65_i_t    sso_t65_0_i, sso_t65_1_i;
chip_pool_pkg::ay8910_i_t sso_ay8910_0_i, sso_ay8910_1_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] sso_pr_i;
logic [ROM_AW-1:0] sso_rom0_a, sso_rom1_a;
logic        [8:0] sso_prom_a;
bout_t             sso_o;
logic              sso_row_req;
logic       [24:0] sso_row_addr;
logic       [15:0] sso_audio;

assign sso_o.audio = sso_audio;

ssozumo_board ssozumo
(
    .clk(clk),
    .reset(reset | ~is_sso),
    .pause(pause),
    .ce_pix(sso_o.ce),
    .in_ports(in_ports[47:0]),
    .t65_0_i(sso_t65_0_i),
    .t65_0_o(t65_0_o),
    .t65_1_i(sso_t65_1_i),
    .t65_1_o(t65_1_o),
    .ay8910_0_i(sso_ay8910_0_i),
    .ay8910_0_o(ay8910_0_o),
    .ay8910_1_i(sso_ay8910_1_i),
    .ay8910_1_o(ay8910_1_o),
    .rom0_a(sso_rom0_a),
    .rom0_d(rom0_d),
    .rom1_a(sso_rom1_a),
    .rom1_d(rom1_d),
    .prom_a(sso_prom_a),
    .prom_d(prom_d),
    .ddr_row_req(sso_row_req),
    .ddr_row_addr(sso_row_addr),
    .ddr_row_q(ddr_row_q),
    .ddr_row_rdy(ddr_row_rdy),
    .pr_i(sso_pr_i),
    .pr_o(pool_o),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(sso_o.r),
    .video_g(sso_o.g),
    .video_b(sso_o.b),
    .video_hs(sso_o.hs),
    .video_vs(sso_o.vs),
    .video_hblank(sso_o.hb),
    .video_vblank(sso_o.vb),
    .audio(sso_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(sso_o.hs_d),
    .hs_write(hs_write),
    .hs_access(hs_access)
);

// maniach (variant 7): t65_0 main, m6809_0 sound, ym3526_0, mc68705p3_0, RAM blocks 0, 2, 3, 4, 5, DDR3 row port
chip_pool_pkg::t65_i_t       man_t65_0_i;
chip_pool_pkg::mc68705p3_i_t man_mc68705p3_0_i;
chip_pool_pkg::m6809_i_t    man_m6809_0_i;
chip_pool_pkg::ym3526_i_t    man_ym3526_0_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] man_pr_i;
logic [ROM_AW-1:0] man_rom0_a, man_rom1_a;
logic        [8:0] man_prom_a;
bout_t             man_o;
logic              man_row_req;
logic       [24:0] man_row_addr;
logic       [15:0] man_audio;

assign man_o.audio = man_audio;

maniach_board maniach
(
    .clk(clk),
    .reset(reset | ~is_man),
    .pause(pause),
    .ce_pix(man_o.ce),
    .in_ports(in_ports[47:0]),
    .t65_0_i(man_t65_0_i),
    .t65_0_o(t65_0_o),
    .m6809_0_i(man_m6809_0_i),
    .m6809_0_o(m6809_0_o),
    .ym3526_0_i(man_ym3526_0_i),
    .ym3526_0_o(ym3526_0_o),
    .mc68705p3_0_i(man_mc68705p3_0_i),
    .mc68705p3_0_o(mc68705p3_0_o),
    .rom0_a(man_rom0_a),
    .rom0_d(rom0_d),
    .rom1_a(man_rom1_a),
    .rom1_d(rom1_d),
    .prom_a(man_prom_a),
    .prom_d(prom_d),
    .ddr_row_req(man_row_req),
    .ddr_row_addr(man_row_addr),
    .ddr_row_q(ddr_row_q),
    .ddr_row_rdy(ddr_row_rdy),
    .pr_i(man_pr_i),
    .pr_o(pool_o),
    .crt_flip(crt_flip),
    .h_adj(h_adj),
    .v_adj(v_adj),
    .video_r(man_o.r),
    .video_g(man_o.g),
    .video_b(man_o.b),
    .video_hs(man_o.hs),
    .video_vs(man_o.vs),
    .video_hblank(man_o.hb),
    .video_vblank(man_o.vb),
    .audio(man_audio),
    .hs_address(hs_address),
    .hs_data_in(hs_data_in),
    .hs_data_out(man_o.hs_d),
    .hs_write(hs_write),
    .hs_access(hs_access)
);

// shared picture of renegade, spdodgeb, vball
ks_pkg::vid_i_t ks_i;
ks_pkg::vid_o_t ks_o;
logic              ks_ce, ks_hs, ks_vs, ks_hb, ks_vb;
logic  [7:0]       ks_r, ks_g, ks_b;
logic [17:0]       ks_rom0_a, ks_rom1_a;
logic              ks_byte_en;
logic [24:0]       ks_byte_addr;
logic signed [15:0] ks_audio;
logic  [7:0]       ks_hs_d;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] ks_pr_i;
logic  [9:0]       kl_a;
logic [10:0]       kt_a;
logic [14:0]       kv_a;
logic  [7:0]       kv_d, kw_d;
logic  [8:0]       kw_a, kr_a;
logic              kv_we, kw_we, kr_we;
logic  [1:0]       rr_req, rr_gnt, rr_rdy, ks_late;
logic  [1:0][24:0] rr_addr;
logic [63:0]       rr_q;
logic              ks_row_req;
logic [24:0]       ks_row_addr;

rom_rows #(.N(2), .INFL(4)) rows
(
    .clk(clk), .reset(reset | ~is_ks), .req(rr_req), .addr(rr_addr), .gnt(rr_gnt), .rdy(rr_rdy), .q(rr_q),
    .row_req(ks_row_req), .row_addr(ks_row_addr), .row_q(ddr_row_q), .row_rdy(ddr_row_rdy & is_ks)
);
ks_video picture
(
    .clk(clk), .reset(reset | ~is_ks), .kind(is_ren ? 2'd1 : is_spd ? 2'd2 : is_vb ? 2'd3 : 2'd0), .crt_flip(crt_flip),
    .h_adj(h_adj), .v_adj(v_adj), .vi(ks_i), .vo(ks_o), .ce_pix(ks_ce),
    .rr_req(rr_req), .rr_addr(rr_addr), .rr_gnt(rr_gnt), .rr_rdy(rr_rdy), .rr_q(rr_q),
    .rom_a(ks_rom0_a), .rom_d(rom0_d),
    .list_a(kl_a), .list_q(pool_o[1].b_q), .text_a(kt_a), .text_q(pool_o[2].b_q),
    .tile_a(kv_a), .tile_d(kv_d), .tile_we(kv_we), .tile_q(pool_o[4].b_q),
    .lw_a(kw_a), .lw_d(kw_d), .lw_we(kw_we),
    .lr_a(kr_a), .lr_we(kr_we), .lr_q(pool_o[5].b_q),
    .r(ks_r), .g(ks_g), .b(ks_b), .hs(ks_hs), .vs(ks_vs), .hblank(ks_hb), .vblank(ks_vb), .late(ks_late)
);

// renegade (variant 8 / 9)
chip_pool_pkg::t65_i_t ren_t65_0_i;
chip_pool_pkg::m6809_i_t ren_m6809_0_i;
chip_pool_pkg::ym3526_i_t ren_ym3526_0_i;
chip_pool_pkg::mc68705p3_i_t ren_mc68705p3_0_i;
chip_pool_pkg::msm5205_i_t ren_msm5205_0_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] ren_pr_i;
ks_pkg::vid_i_t ren_vid_i;
logic [17:0] ren_rom1_a;
logic        ren_byte_en;
logic [24:0] ren_byte_addr;
logic signed [15:0] ren_audio;
logic  [7:0] ren_hs_d;
renegade_board renegade
(
    .clk(clk), .reset(reset | ~is_ren), .pause(pause), .in_ports(in_ports),
    .has_mcu(variant == 8'd8),
    .t65_0_i(ren_t65_0_i), .t65_0_o(t65_0_o),
    .m6809_0_i(ren_m6809_0_i), .m6809_0_o(m6809_0_o),
    .ym3526_0_i(ren_ym3526_0_i), .ym3526_0_o(ym3526_0_o),
    .mc68705p3_0_i(ren_mc68705p3_0_i), .mc68705p3_0_o(mc68705p3_0_o),
    .msm5205_0_i(ren_msm5205_0_i), .msm5205_0_o(msm5205_0_o),
    .rom1_a(ren_rom1_a), .rom1_d(rom1_d),
    .ddr_byte_en(ren_byte_en), .ddr_byte_addr(ren_byte_addr), .ddr_byte_q(ddr_byte_q), .ddr_byte_rdy(ddr_byte_rdy),
    .pr_i(ren_pr_i), .pr_o(pool_o), .vid_i(ren_vid_i), .vid_o(ks_o), .audio(ren_audio),
    .hs_address(hs_address), .hs_data_in(hs_data_in), .hs_data_out(ren_hs_d), .hs_write(hs_write), .hs_access(hs_access)
);

// spdodgeb (variant 10)
chip_pool_pkg::t65_i_t spd_t65_0_i;
chip_pool_pkg::m6809_i_t spd_m6809_0_i;
chip_pool_pkg::ym3526_i_t spd_ym3526_0_i;
chip_pool_pkg::m680x_i_t spd_m680x_0_i;
chip_pool_pkg::msm5205_i_t spd_msm5205_0_i;
chip_pool_pkg::msm5205_i_t spd_msm5205_1_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] spd_pr_i;
ks_pkg::vid_i_t spd_vid_i;
logic [17:0] spd_rom1_a;
logic        spd_byte_en;
logic [24:0] spd_byte_addr;
logic signed [15:0] spd_audio;
logic  [7:0] spd_hs_d;
spdodgeb_board spdodgeb
(
    .clk(clk), .reset(reset | ~is_spd), .pause(pause), .in_ports(in_ports),
    .t65_0_i(spd_t65_0_i), .t65_0_o(t65_0_o),
    .m6809_0_i(spd_m6809_0_i), .m6809_0_o(m6809_0_o),
    .ym3526_0_i(spd_ym3526_0_i), .ym3526_0_o(ym3526_0_o),
    .m680x_0_i(spd_m680x_0_i), .m680x_0_o(m680x_0_o),
    .msm5205_0_i(spd_msm5205_0_i), .msm5205_0_o(msm5205_0_o),
    .msm5205_1_i(spd_msm5205_1_i), .msm5205_1_o(msm5205_1_o),
    .rom1_a(spd_rom1_a), .rom1_d(rom1_d),
    .ddr_byte_en(spd_byte_en), .ddr_byte_addr(spd_byte_addr), .ddr_byte_q(ddr_byte_q), .ddr_byte_rdy(ddr_byte_rdy),
    .pr_i(spd_pr_i), .pr_o(pool_o), .vid_i(spd_vid_i), .vid_o(ks_o), .audio(spd_audio),
    .hs_address(hs_address), .hs_data_in(hs_data_in), .hs_data_out(spd_hs_d), .hs_write(hs_write), .hs_access(hs_access)
);

// vball (variant 11)
chip_pool_pkg::t65_i_t vb_t65_0_i;
chip_pool_pkg::z80_i_t vb_z80_0_i;
chip_pool_pkg::ym2151_i_t vb_ym2151_0_i;
chip_pool_pkg::okim6295_i_t vb_okim6295_0_i;
ram_pool_pkg::pram_i_t [RAM_BLOCKS-1:0] vb_pr_i;
ks_pkg::vid_i_t vb_vid_i;
logic [17:0] vb_rom1_a;
logic        vb_byte_en;
logic [24:0] vb_byte_addr;
logic signed [15:0] vb_audio;
logic  [7:0] vb_hs_d;
vball_board vball
(
    .clk(clk), .reset(reset | ~is_vb), .pause(pause), .in_ports(in_ports),
    .ce_fm(ce_fm), .ce_oki(ce_oki),
    .t65_0_i(vb_t65_0_i), .t65_0_o(t65_0_o),
    .z80_0_i(vb_z80_0_i), .z80_0_o(z80_0_o),
    .ym2151_0_i(vb_ym2151_0_i), .ym2151_0_o(ym2151_0_o),
    .okim6295_0_i(vb_okim6295_0_i), .okim6295_0_o(okim6295_0_o),
    .rom1_a(vb_rom1_a), .rom1_d(rom1_d),
    .ddr_byte_en(vb_byte_en), .ddr_byte_addr(vb_byte_addr), .ddr_byte_q(ddr_byte_q), .ddr_byte_rdy(ddr_byte_rdy),
    .pr_i(vb_pr_i), .pr_o(pool_o), .vid_i(vb_vid_i), .vid_o(ks_o), .audio(vb_audio),
    .hs_address(hs_address), .hs_data_in(hs_data_in), .hs_data_out(vb_hs_d), .hs_write(hs_write), .hs_access(hs_access)
);

assign ks_i         = is_ren ? ren_vid_i : is_spd ? spd_vid_i : vb_vid_i;
assign ks_rom1_a    = is_ren ? ren_rom1_a : is_spd ? spd_rom1_a : vb_rom1_a;
assign ks_audio     = is_ren ? ren_audio : is_spd ? spd_audio : vb_audio;
assign ks_hs_d      = is_ren ? ren_hs_d : is_spd ? spd_hs_d : vb_hs_d;
assign ks_byte_en   = is_ren ? ren_byte_en : is_spd ? spd_byte_en : vb_byte_en;
assign ks_byte_addr = is_ren ? ren_byte_addr : is_spd ? spd_byte_addr : vb_byte_addr;
assign ddr_byte_en   = is_ks & ks_byte_en;
assign ddr_byte_addr = ks_byte_addr;
// port B of 1, 2, 4 and both ports of 5 belong to the picture
always_comb begin
    ks_pr_i = is_ren ? ren_pr_i : is_spd ? spd_pr_i : vb_pr_i;
    ks_pr_i[1].b_addr = {6'd0, kl_a};
    ks_pr_i[2].b_addr = {5'd0, kt_a};
    ks_pr_i[4].b_addr = {1'b0, kv_a};
    ks_pr_i[4].b_d    = kv_d;
    ks_pr_i[4].b_we   = kv_we;
    ks_pr_i[5].a_addr = {7'd0, kw_a};
    ks_pr_i[5].a_d    = kw_d;
    ks_pr_i[5].a_we   = kw_we;
    ks_pr_i[5].b_addr = {7'd0, kr_a};
    ks_pr_i[5].b_d    = 8'd0;
    ks_pr_i[5].b_we   = kr_we;
end

// variant muxes
assign t65_0_i = is_bog ? bog_t65_0_i : is_mys ? mys_t65_0_i : is_dog ? dog_t65_0_i : is_tag ? tag_t65_0_i :
                 is_mat ? mat_t65_0_i : is_sso ? sso_t65_0_i : is_man ? man_t65_0_i :
                 is_ren ? ren_t65_0_i : is_spd ? spd_t65_0_i : is_vb ? vb_t65_0_i : T65_IDLE;
assign t65_1_i = is_dog ? dog_t65_1_i : is_tag ? tag_t65_1_i : is_mat ? mat_t65_1_i : is_sso ? sso_t65_1_i : T65_IDLE;

assign ay8910_0_i = is_bog ? bog_ay8910_0_i : is_mys ? mys_ay8910_0_i : is_dog ? dog_ay8910_0_i :
                    is_tag ? tag_ay8910_0_i : is_mat ? mat_ay8910_0_i : is_sso ? sso_ay8910_0_i : AY_IDLE;
assign ay8910_1_i = is_bog ? bog_ay8910_1_i : is_mys ? mys_ay8910_1_i : is_dog ? dog_ay8910_1_i :
                    is_tag ? tag_ay8910_1_i : is_mat ? mat_ay8910_1_i : is_sso ? sso_ay8910_1_i : AY_IDLE;

assign mc68705p3_0_i = is_man ? man_mc68705p3_0_i : is_ren ? ren_mc68705p3_0_i : MCU_IDLE;
assign m6809_0_i    = is_man ? man_m6809_0_i : is_ren ? ren_m6809_0_i : is_spd ? spd_m6809_0_i : M6809_IDLE;
assign ym3526_0_i    = is_man ? man_ym3526_0_i : is_ren ? ren_ym3526_0_i : is_spd ? spd_ym3526_0_i : YM_IDLE;
assign m680x_0_i     = is_spd ? spd_m680x_0_i : '0;
assign z80_0_i       = is_vb ? vb_z80_0_i : '0;
assign ym2151_0_i    = is_vb ? vb_ym2151_0_i : {1'b1, {($bits(chip_pool_pkg::ym2151_i_t) - 1){1'b0}}};
assign okim6295_0_i  = is_vb ? vb_okim6295_0_i : {1'b1, {($bits(chip_pool_pkg::okim6295_i_t) - 1){1'b0}}};
assign msm5205_0_i   = is_ren ? ren_msm5205_0_i : is_spd ? spd_msm5205_0_i : '0;
assign msm5205_1_i   = is_spd ? spd_msm5205_1_i : '0;

assign pool_i = is_tc  ? tc_pr_i  : is_bog ? bog_pr_i : is_mys ? mys_pr_i : is_dog ? dog_pr_i : is_tag ? tag_pr_i :
                is_mat ? mat_pr_i : is_sso ? sso_pr_i : is_man ? man_pr_i : is_ks ? ks_pr_i : '0;

assign rom0_a = is_tc  ? ROM_AW'(tc_rom_a) : is_bog ? bog_rom0_a : is_mys ? mys_rom0_a : is_dog ? dog_rom0_a :
                is_tag ? tag_rom0_a : is_mat ? mat_rom0_a : is_sso ? sso_rom0_a : is_man ? man_rom0_a : is_ks ? ks_rom0_a : '0;
assign rom1_a = is_bog ? bog_rom1_a : is_mys ? mys_rom1_a : is_dog ? dog_rom1_a : is_tag ? tag_rom1_a :
                is_mat ? mat_rom1_a : is_sso ? sso_rom1_a : is_man ? man_rom1_a : is_ks ? ks_rom1_a : '0;
assign prom_a = is_bog ? bog_prom_a : is_mys ? mys_prom_a : is_dog ? dog_prom_a : is_tag ? tag_prom_a :
                is_mat ? mat_prom_a : is_sso ? sso_prom_a : is_man ? man_prom_a : '0;

bout_t sel_o, ks_bo;
assign ks_bo.ce = ks_ce;
assign ks_bo.r = ks_r;
assign ks_bo.g = ks_g;
assign ks_bo.b = ks_b;
assign ks_bo.hs = ks_hs;
assign ks_bo.vs = ks_vs;
assign ks_bo.hb = ks_hb;
assign ks_bo.vb = ks_vb;
assign ks_bo.audio = ks_audio;
assign ks_bo.hs_d = ks_hs_d;
assign sel_o = is_tc  ? tc_o  : is_bog ? bog_o : is_mys ? mys_o : is_dog ? dog_o : is_tag ? tag_o :
               is_mat ? mat_o : is_sso ? sso_o : is_man ? man_o : is_ks ? ks_bo : BOUT_IDLE;

assign ce_pix       = sel_o.ce;
assign video_r      = sel_o.r;
assign video_g      = sel_o.g;
assign video_b      = sel_o.b;
assign video_hs     = sel_o.hs;
assign video_vs     = sel_o.vs;
assign video_hblank = sel_o.hb | ~(is_tc | is_bog | is_mys | is_dog | is_tag | is_mat | is_sso | is_man | is_ks);
assign video_vblank = sel_o.vb | ~(is_tc | is_bog | is_mys | is_dog | is_tag | is_mat | is_sso | is_man | is_ks);
assign audio_l      = $signed(sel_o.audio);
assign audio_r      = $signed(sel_o.audio);
assign hs_data_out  = sel_o.hs_d;

// DDR3 row port: matmania / excthour, ssozumo, maniach sprites; renegade, spdodgeb, vball tiles and sprites
assign ddr_row_req  = is_mat ? mat_row_req  : is_sso ? sso_row_req  : is_man ? man_row_req  : is_ks & ks_row_req;
assign ddr_row_addr = is_mat ? mat_row_addr : is_sso ? sso_row_addr : is_man ? man_row_addr : ks_row_addr;

endmodule
