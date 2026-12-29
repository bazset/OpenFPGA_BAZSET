//============================================================================
//
//  srumbler_board.sv - Capcom Speed Rumbler board 86610 A / B (Capcom6809 variant 3)
//  Copyright (C) 2026 Rodimus
//
//  Permission is hereby granted, free of charge, to any person obtaining a
//  copy of this software and associated documentation files (the "Software"),
//  to deal in the Software without restriction, including without limitation
//  the rights to use, copy, modify, merge, publish, distribute, sublicense,
//  and/or sell copies of the Software, and to permit persons to whom the
//  Software is furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
//  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
//  DEALINGS IN THE SOFTWARE.
//
//============================================================================
//
//  Based on MAME capcom/srumbler.cpp (Paul Leaman, BSD-3-Clause)
//
//============================================================================

module srumbler_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic [167:0] rom_base,

    input  logic [47:0] in_ports,

    output chip_pool_pkg::m6809_i_t    m6809_0_i,
    input  chip_pool_pkg::m6809_o_t    m6809_0_o,
    output chip_pool_pkg::z80r_i_t     z80r_0_i,
    input  chip_pool_pkg::z80r_o_t     z80r_0_o,
    output chip_pool_pkg::ym2203sv_i_t ym2203_0_i,
    input  chip_pool_pkg::ym2203sv_o_t ym2203_0_o,
    output chip_pool_pkg::ym2203sv_i_t ym2203_1_i,
    input  chip_pool_pkg::ym2203sv_o_t ym2203_1_o,

    output logic [16:0] rom1_a,
    input  logic  [7:0] rom1_d,
    output logic  [9:0] rom2_a,
    input  logic  [7:0] rom2_d,
    output logic  [9:0] rom3_a,
    input  logic  [7:0] rom3_d,

    output logic        rr_req,         // rom_rows client 1: main-ROM rows for the cache
    output logic [24:0] rr_addr,
    input  logic        rr_gnt,
    input  logic        rr_rdy,
    input  logic [63:0] rr_q,

    output capvid_pkg::capvid_i_t cv_i,
    input  capvid_pkg::capvid_o_t cv_o,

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

wire [6:0][23:0] rb = rom_base;           // 0 MAIN (none), 1 SND, 2 PROM, 3 CHR, 4 TILE, 5 SPR, 6 MAIN_DDR

//--------------------------------------------------------------------------- clocks (CLK_SYS 48 MHz, 16 MHz board)

logic [2:0] c6;
logic       c12;
always_ff @(posedge clk) begin
    c6  <= (reset || c6 == 3'd5) ? 3'd0 : c6 + 3'd1;
    if (reset) c12 <= 1'b0;
    else if (c6 == 3'd5) c12 <= !c12;
end
wire run = !pause;
wire c8m = c6 == 3'd0 && run;             // 8 MHz: MC6809 EXTAL (E 2 MHz)
wire sce = c6 == 3'd3 && c12 && run;      // 4 MHz: sound Z80
wire yce = c6 == 3'd3 && !c12 && run;     // 4 MHz: YM2203

//--------------------------------------------------------------------------- main CPU (HD68B09P)

wire [15:0] ma    = m6809_0_o.a;
wire  [7:0] mdo   = m6809_0_o.dout;
wire        m_wr  = m6809_0_o.drive && !m6809_0_o.rw && m6809_0_o.e;
wire        m_ack = !m6809_0_o.ba && m6809_0_o.bs;          // vector fetch

wire sel_ram  = ma[15:9]  <  7'h0F;                         // 0000-1dff work RAM
wire sel_spr  = ma[15:9]  == 7'h0F;                         // 1e00-1fff sprite RAM
wire sel_bg   = ma[15:13] == 3'b001;                        // 2000-3fff background RAM
wire sel_io   = ma[15:4]  == 12'h400 && ma[3];              // 4008-400f
wire sel_fg   = ma[15:12] == 4'h5;                          // 5000-5fff foreground RAM (write; reads = ROM)
wire sel_pal  = ma[15:10] == 6'b011100;                     // 7000-73ff palette (write; reads = ROM)
wire sel_rom  = ma[15:12] >= 4'h5;                          // 5000-ffff paged ROM

logic [7:0] snd_latch, bank_r;
logic [9:0] scx, scy;
logic       flip_g;

always_ff @(posedge clk) begin
    if (m_wr && sel_io) case (ma[2:0])
        3'd0: bank_r <= mdo;                                 // 4008 bank (PROMs 12A / 13A)
        3'd1: flip_g <= mdo[0];                              // 4009 control
        3'd2: scx[7:0] <= mdo;                               // 400a-400d scroll
        3'd3: scx[9:8] <= mdo[1:0];
        3'd4: scy[7:0] <= mdo;
        3'd5: scy[9:8] <= mdo[1:0];
        3'd6: snd_latch <= mdo;                              // 400e
        default: ;
    endcase
    if (reset) begin
        bank_r <= 8'd0; flip_g <= 1'b0; scx <= 10'd0; scy <= 10'd0; snd_latch <= 8'd0;
    end
end

// page table: 4K page p (5..f) -> ROM page {12A[(d & f0) + p][1:0], 13A[100 + (d & 0f) x 16 + p][3:0]}, rebuilt from the
// PROMs after each bank write (and at reset with d = 0)
logic [10:0][5:0] ptab;
logic [3:0]  pw;                          // walk: page being looked up (5..f), 0 = idle
logic [3:0]  pw_q;
logic        bank_wr_q;
wire         bank_wr = m_wr && sel_io && ma[2:0] == 3'd0;
always_ff @(posedge clk) begin
    bank_wr_q <= bank_wr;
    pw_q      <= pw;
    if (pw != 4'd0) pw <= (pw == 4'hF) ? 4'd0 : pw + 4'd1;
    if (pw_q != 4'd0) ptab[pw_q - 4'd5] <= {rom2_d[1:0], rom3_d[3:0]};
    if ((bank_wr && !bank_wr_q) || reset) pw <= 4'd5;
    if (reset) pw_q <= 4'd0;
end
assign rom2_a = {2'b00, bank_r[7:4], pw};                            // 12A at PROM block 000
assign rom3_a = {2'b01, bank_r[3:0], pw};                            // 13A at PROM block 100

// main ROM through the DDR3 row cache: MRDY low until the byte is cached
wire  [5:0] m_page = ptab[ma[15:12] - 4'd5];
wire [24:0] rd_ix  = {1'b0, rb[6]} + {7'd0, m_page, ma[11:0]};
logic [24:0] rd_ix_q;
always_ff @(posedge clk) rd_ix_q <= rd_ix;
logic [7:0] c_q;
logic       c_hit;
ram_pool_pkg::pram_i_t [1:0] mc_pr_i;    // B8 cache data, B9 cache tags
wire        rom_rd  = m6809_0_o.drive && m6809_0_o.rw && sel_rom;
wire        hit_ok  = c_hit && rd_ix_q == rd_ix && pw == 4'd0;
wire        ann_ok  = rom_rd && ma[11:3] != 9'h1FF;                  // next row in the same page

ddr_row_cache #(.IW(10), .RB(17), .SWB(1)) mcache
(
    .clk(clk), .reset(reset), .en(1'b1),
    .ann_valid(ann_ok), .ann_ix(rd_ix + 25'd8),
    .rd_ix(rd_ix), .rd_need(rom_rd && !hit_ok),
    .sw_row(), .sw_ix(rd_ix),
    .rd_q(c_q), .rd_hit(c_hit),
    .rr_req(rr_req), .rr_addr(rr_addr), .rr_gnt(rr_gnt), .rr_rdy(rr_rdy), .rr_q(rr_q),
    .pr_i(mc_pr_i), .pr_o(pr_o[9:8])
);

logic [7:0] in_d;
always_comb begin
    case (ma[2:0])
        3'd0:    in_d = in_ports[7:0];                       // 4008 SYSTEM
        3'd1:    in_d = in_ports[15:8];                      // 4009 P1
        3'd2:    in_d = in_ports[23:16];                     // 400a P2
        3'd3:    in_d = in_ports[31:24];                     // 400b DSW1
        3'd4:    in_d = in_ports[39:32];                     // 400c DSW2
        default: in_d = 8'hFF;
    endcase
end

logic [7:0] m_di;
always_comb begin
    if (sel_ram)      m_di = pr_o[0].a_q;
    else if (sel_spr) m_di = pr_o[6].a_q;
    else if (sel_bg)  m_di = pr_o[1].a_q;
    else if (sel_io)  m_di = in_d;
    else if (sel_rom) m_di = c_q;
    else              m_di = 8'hFF;
end

// IRQ at the start of vblank (line 248), FIRQ at its end (line 8); each held until its vector fetch
logic m_irq, m_firq;
wire  lstart = cv_o.ce_pix && cv_o.hc == 10'd0;
always_ff @(posedge clk) begin
    if (lstart && cv_o.vc == 9'd248) m_irq  <= 1'b1;
    if (lstart && cv_o.vc == 9'd8)   m_firq <= 1'b1;
    if (m_ack && ma[3:1] == 3'b100)  m_irq  <= 1'b0;        // fff8
    if (m_ack && ma[3:1] == 3'b011)  m_firq <= 1'b0;        // fff6
    if (reset) begin
        m_irq  <= 1'b0;
        m_firq <= 1'b0;
    end
end

assign m6809_0_i.reset_n   = !reset;
assign m6809_0_i.halt_n    = 1'b1;
assign m6809_0_i.cen4      = c8m;
assign m6809_0_i.e         = 1'b0;
assign m6809_0_i.q         = 1'b0;
assign m6809_0_i.irq_n     = !m_irq;
assign m6809_0_i.firq_n    = !m_firq;
assign m6809_0_i.nmi_n     = 1'b1;
assign m6809_0_i.mrdy      = !(rom_rd && !hit_ok);
assign m6809_0_i.dmabreq_n = 1'b1;
assign m6809_0_i.tsc       = 1'b0;
assign m6809_0_i.d         = m_di;

//--------------------------------------------------------------------------- sound: Z80 + 2 x YM2203

wire [15:0] sa     = z80r_0_o.a;
wire        s_mreq = !z80r_0_o.mreq_n;
wire        s_wr   = !z80r_0_o.wr_n;
wire        s_inta = !z80r_0_o.m1_n && !z80r_0_o.iorq_n;
wire        s_rom  = !sa[15];                                // 0000-7fff
wire        s_ram  = sa[15:11] == 5'b11000;                  // c000-c7ff
wire        s_lat  = sa[15:13] == 3'b111;                    // e000
wire        s_ym0  = s_mreq && s_wr && sa[15:13] == 3'b100;  // 8000-8001
wire        s_ym1  = s_mreq && s_wr && sa[15:13] == 3'b101;  // a000-a001

logic [7:0] s_di;
always_comb begin
    if (s_inta)     s_di = 8'hFF;
    else if (s_rom) s_di = rom1_d;
    else if (s_ram) s_di = pr_o[3].a_q;
    else if (s_lat) s_di = snd_latch;
    else            s_di = 8'hFF;
end

wire [23:0] s_rom_a = rb[1] + {9'd0, sa[14:0]};
assign rom1_a = s_rom_a[16:0];

assign z80r_0_i.reset_n = !reset;
assign z80r_0_i.ce      = sce;
assign z80r_0_i.wait_n  = 1'b1;
assign z80r_0_i.int_n   = ym2203_0_o.irq_n;                  // ym1 timer IRQ
assign z80r_0_i.nmi_n   = 1'b1;
assign z80r_0_i.di      = s_di;

assign ym2203_0_i.rst    = reset;
assign ym2203_0_i.ce     = yce;
assign ym2203_0_i.ic_n   = !reset;
assign ym2203_0_i.cs_n   = !s_ym0;
assign ym2203_0_i.we_n   = !s_ym0;
assign ym2203_0_i.rd_n   = 1'b1;
assign ym2203_0_i.a0     = sa[0];
assign ym2203_0_i.din    = z80r_0_o.dout;
assign ym2203_0_i.ioa_in = 8'hFF;
assign ym2203_0_i.iob_in = 8'hFF;

assign ym2203_1_i.rst    = reset;
assign ym2203_1_i.ce     = yce;
assign ym2203_1_i.ic_n   = !reset;
assign ym2203_1_i.cs_n   = !s_ym1;
assign ym2203_1_i.we_n   = !s_ym1;
assign ym2203_1_i.rd_n   = 1'b1;
assign ym2203_1_i.a0     = sa[0];
assign ym2203_1_i.din    = z80r_0_o.dout;
assign ym2203_1_i.ioa_in = 8'hFF;
assign ym2203_1_i.iob_in = 8'hFF;

// 6 SSG + 2 FM summed; the SSG sum AC-coupled (DC tracker ~2 Hz); x 5 / 16, saturated
wire signed [19:0] ssg20 = {6'd0, ym2203_0_o.ssg_a} + {6'd0, ym2203_0_o.ssg_b} + {6'd0, ym2203_0_o.ssg_c}
                         + {6'd0, ym2203_1_o.ssg_a} + {6'd0, ym2203_1_o.ssg_b} + {6'd0, ym2203_1_o.ssg_c};
wire signed [19:0] fm20  = {{4{ym2203_0_o.fm[15]}}, ym2203_0_o.fm} + {{4{ym2203_1_o.fm[15]}}, ym2203_1_o.fm};
logic [9:0]         dc_div;
logic signed [31:0] ssg_dc;
always_ff @(posedge clk) begin
    dc_div <= dc_div + 10'd1;
    if (dc_div == 10'd0) ssg_dc <= ssg_dc + (($signed({ssg20, 12'd0}) - ssg_dc) >>> 12);
    if (reset) begin
        dc_div <= 10'd0;
        ssg_dc <= 32'sd0;
    end
end
wire signed [19:0] ssg_ac = ssg20 - ssg_dc[31:12];
wire signed [19:0] sum20  = fm20 + ssg_ac;
wire signed [22:0] mix23  = {{3{sum20[19]}}, sum20} * 23'sd5;
wire signed [19:0] mix20  = {mix23[22], mix23[22:4]};
always_ff @(posedge clk)
    audio <= (mix20 > 20'sd32767) ? 16'sh7FFF : (mix20 < -20'sd32768) ? 16'sh8000 : mix20[15:0];

//--------------------------------------------------------------------------- sprite buffer: copied at vblank start

logic [9:0] cp_a;                          // [9] = done
logic       cp_wr;
logic [8:0] cp_wa;
wire        cp_busy = !cp_a[9];
always_ff @(posedge clk) begin
    cp_wr <= 1'b0;
    if (cp_busy) begin
        cp_wr <= 1'b1;
        cp_wa <= cp_a[8:0];
        cp_a  <= cp_a + 10'd1;
    end
    if (lstart && cv_o.vc == 9'd248) cp_a <= 10'd0;
    if (reset) cp_a <= 10'h200;
end

//--------------------------------------------------------------------------- video: line scanner (items for the engine)

// screen x = raster x - 80 (visible 80-431). Per line, painter order: background back half (all tiles, all pens),
// sprites (the first 32 of 128 on the line, drawn highest first: sprite 0 on top), background front half (split type
// 1: pens 0-10 clear), foreground
localparam logic [4:0] SC_IDLE = 5'd0, BG_A = 5'd1, BG_B = 5'd2, BG_C = 5'd3, BG_P0 = 5'd4, BG_P1 = 5'd5,
                       OS_A = 5'd6, OS_B = 5'd7, OS_C = 5'd8, SP_A = 5'd9, SP_B = 5'd10, SP_C = 5'd11, SP_D = 5'd12,
                       SP_E = 5'd13, SP_P0 = 5'd14, SP_P1 = 5'd15, FG_A = 5'd16, FG_B = 5'd17, FG_C = 5'd18,
                       FG_P = 5'd19, SC_EOL = 5'd20;
localparam int SPL = 32;                  // sprites per line kept (#unverified: no schematic)
logic [4:0]  sc;
logic        front;
logic [7:0]  y;
logic [6:0]  k;                           // bg tile 0..22 / sprite 0..127 / fg column 0..43
logic [7:0]  t_at, t_code, o0, o1, o2, o3;
logic [SPL-1:0][6:0] olist;
logic [5:0]  ocnt, oj;
logic [9:0]  pal_a;                       // palette RAM colour lookup (B4 port B)

// background: 1024 x 1024 map of 16 x 16, column-major, 2 bytes per tile {attr, code}
wire  [9:0] bmy   = scy + {2'd0, y};
wire  [9:0] x0    = scx + 10'd80;
wire  [5:0] bcol  = x0[9:4] + {1'b0, k[4:0]};
wire [12:0] bg_ca = {bcol, bmy[9:4], 1'b0};
wire signed [10:0] bg_x = $signed({2'b00, k[4:0], 4'd0}) - $signed({7'd0, x0[3:0]});
wire        bg_fy = t_at[3];
wire  [3:0] bg_r  = bg_fy ? ~bmy[3:0] : bmy[3:0];
wire        bg_push = !front || t_at[4];

// sprites
wire  [7:0] sp_o   = y - o2;
wire        o_hit  = y >= pr_o[5].b_q && (y - pr_o[5].b_q) < 8'd16;
wire  [6:0] sp_idx = olist[oj[4:0]];
wire        sp_fy  = o1[1];
wire signed [10:0] sp_x = $signed({3'b000, o3}) + $signed({2'b00, o1[0], 8'd0}) - 11'sd80;

// foreground: 64 x 32 of 8 x 8, column-major, 2 bytes per tile {attr, code}; visible columns 10..53
wire  [5:0] fcol  = 6'd10 + k[5:0];
wire [11:0] fg_ca = {fcol, y[7:3], 1'b0};

always_comb begin
    pr_i      = '0;
    pr_i[9:8] = mc_pr_i;
    // B0 work RAM 0000-1dff: A = CPU, B = hiscore
    pr_i[0].a_addr = {3'd0, ma[12:0]};
    pr_i[0].a_d    = mdo;
    pr_i[0].a_we   = m_wr && sel_ram;
    pr_i[0].b_addr = {3'd0, hs_address[12:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write;
    // B1 background RAM 2000-3fff
    pr_i[1].a_addr = {3'd0, ma[12:0]};
    pr_i[1].a_d    = mdo;
    pr_i[1].a_we   = m_wr && sel_bg;
    pr_i[1].b_addr = {3'd0, bg_ca[12:1], sc != BG_A};
    // B2 foreground RAM 5000-5fff
    pr_i[2].a_addr = {4'd0, ma[11:0]};
    pr_i[2].a_d    = mdo;
    pr_i[2].a_we   = m_wr && sel_fg;
    pr_i[2].b_addr = {4'd0, fg_ca[11:1], sc != FG_A};
    // B3 sound RAM c000-c7ff
    pr_i[3].a_addr = {5'd0, sa[10:0]};
    pr_i[3].a_d    = z80r_0_o.dout;
    pr_i[3].a_we   = s_mreq && s_wr && s_ram;
    // B4 palette 7000-73ff: entry n = bytes 2n {R, G}, 2n + 1 {B, x}
    pr_i[4].a_addr = {6'd0, ma[9:0]};
    pr_i[4].a_d    = mdo;
    pr_i[4].a_we   = m_wr && sel_pal;
    pr_i[4].b_addr = {6'd0, pal_a};
    // B5 sprite buffer: A = vblank copy, B = scanner
    pr_i[5].a_addr = {7'd0, cp_wa};
    pr_i[5].a_d    = pr_o[6].b_q;
    pr_i[5].a_we   = cp_wr;
    pr_i[5].b_addr = (sc == OS_A || sc == OS_B) ? {7'd0, k, 2'd2}
                   : {7'd0, sp_idx, sc == SP_A ? 2'd0 : sc == SP_B ? 2'd1 : sc == SP_C ? 2'd2 : 2'd3};
    // B6 sprite RAM 1e00-1fff: A = CPU, B = vblank copy reads
    pr_i[6].a_addr = {7'd0, ma[8:0]};
    pr_i[6].a_d    = mdo;
    pr_i[6].a_we   = m_wr && sel_spr;
    pr_i[6].b_addr = {7'd0, cp_a[8:0]};
end

assign hs_data_out = pr_o[0].b_q;

capvid_pkg::item_t it_c;
capvid_pkg::raster_t r_c;
capvid_pkg::mode_t [7:0] md_c;
always_comb begin
    it_c = '0;
    case (sc)
        BG_P0, BG_P1: begin
            it_c.mode    = 3'd1;
            it_c.code    = {2'd0, t_at[2:0], t_code};
            it_c.row     = {1'b0, bg_r};
            it_c.col     = {1'b0, sc == BG_P1};
            it_c.x       = bg_x + (sc == BG_P1 ? 11'sd8 : 11'sd0);
            it_c.pal     = {6'd0, t_at[7:5]};
            it_c.layer   = 3'd1;
            it_c.tr_mask = front ? 16'h07FF : 16'h0000;
        end
        SP_P0, SP_P1: begin
            it_c.mode    = 3'd2;
            it_c.code    = {2'd0, o1[7:5], o0};
            it_c.row     = {1'b0, sp_fy ? ~sp_o[3:0] : sp_o[3:0]};
            it_c.col     = {1'b0, sc == SP_P1};
            it_c.x       = sp_x + (sc == SP_P1 ? 11'sd8 : 11'sd0);
            it_c.pal     = {6'd0, o1[4:2]};
            it_c.layer   = 3'd2;
            it_c.tr_mask = 16'h8000;
        end
        default: begin                    // FG_P
            it_c.mode    = 3'd0;
            it_c.code    = {3'd0, t_at[1:0], t_code};
            it_c.row     = {2'b00, y[2:0]};
            it_c.x       = $signed({2'b00, k[5:0], 3'd0});
            it_c.pal     = {5'd0, t_at[5:2]};
            it_c.layer   = 3'd3;
            it_c.tr_mask = t_at[6] ? 16'h0000 : 16'h0008;   // attr 0x40: opaque
        end
    endcase
end

assign cv_i.it       = it_c;
assign cv_i.r        = r_c;
assign cv_i.modes    = md_c;
assign cv_i.flip     = flip_g;
assign cv_i.it_valid = (sc == BG_P0 || sc == BG_P1) ? bg_push : (sc == SP_P0 || sc == SP_P1 || sc == FG_P);
assign cv_i.it_eol   = sc == SC_EOL;

always_ff @(posedge clk) begin
    case (sc)
        SC_IDLE: if (cv_o.scan_go) begin
            y     <= cv_o.scan_y[7:0];
            k     <= 7'd0;
            front <= 1'b0;
            sc    <= BG_A;
        end
        BG_A: sc <= BG_B;
        BG_B: begin t_at   <= pr_o[1].b_q; sc <= BG_C; end
        BG_C: begin t_code <= pr_o[1].b_q; sc <= BG_P0; end
        BG_P0: if (cv_o.it_ready || !bg_push) sc <= BG_P1;
        BG_P1: if (cv_o.it_ready || !bg_push) begin
            k <= (k == 7'd22) ? 7'd0 : k + 7'd1;
            if (k != 7'd22)  sc <= BG_A;
            else if (!front) begin sc <= OS_A; ocnt <= 6'd0; end
            else             sc <= FG_A;
        end
        OS_A: if (!cp_busy) sc <= OS_B;
        OS_B: begin
            if (o_hit && ocnt != 6'(SPL)) begin
                olist[ocnt[4:0]] <= k;
                ocnt <= ocnt + 6'd1;
            end
            k  <= (k == 7'd127) ? 7'd0 : k + 7'd1;
            sc <= (k == 7'd127) ? OS_C : OS_A;
        end
        OS_C: if (ocnt != 6'd0) begin
            oj <= ocnt - 6'd1;
            sc <= SP_A;
        end else begin
            front <= 1'b1;
            sc    <= BG_A;
        end
        SP_A: sc <= SP_B;
        SP_B: begin o0 <= pr_o[5].b_q; sc <= SP_C; end
        SP_C: begin o1 <= pr_o[5].b_q; sc <= SP_D; end
        SP_D: begin o2 <= pr_o[5].b_q; sc <= SP_E; end
        SP_E: begin o3 <= pr_o[5].b_q; sc <= SP_P0; end
        SP_P0: if (cv_o.it_ready) sc <= SP_P1;
        SP_P1: if (cv_o.it_ready) begin
            if (oj != 6'd0) begin
                oj <= oj - 6'd1;
                sc <= SP_A;
            end else begin
                front <= 1'b1;
                sc    <= BG_A;
            end
        end
        FG_A: sc <= FG_B;
        FG_B: begin t_at   <= pr_o[2].b_q; sc <= FG_C; end
        FG_C: begin t_code <= pr_o[2].b_q; sc <= FG_P; end
        FG_P: if (cv_o.it_ready) begin
            k  <= k + 7'd1;
            sc <= (k == 7'd43) ? SC_EOL : FG_A;
        end
        default: sc <= SC_IDLE;           // SC_EOL
    endcase
    if (reset) sc <= SC_IDLE;
end

//--------------------------------------------------------------------------- engine set-up

always_comb begin
    r_c.htot   = 10'd512;
    r_c.hvis   = 10'd352;
    r_c.hs0    = 10'd392;
    r_c.hs1    = 10'd424;
    r_c.vtot   = 9'd272;
    r_c.vs     = 9'd8;
    r_c.ve     = 9'd248;
    r_c.vs0    = 9'd252;
    r_c.vs1    = 9'd255;
    r_c.vmir   = 9'd255;
    r_c.pixdiv = 4'd6;
    md_c       = '0;
    md_c[0].fmt    = capvid_pkg::FMT_C8X2;                   // chars 6G
    md_c[0].base   = {1'b0, rb[3]};
    md_c[1].fmt    = capvid_pkg::FMT_S16X4;                  // background: 2 x 0x20000
    md_c[1].base   = {1'b0, rb[4]};
    md_c[1].stride = 25'h0020000;
    md_c[2].fmt    = capvid_pkg::FMT_T16X4P;                 // sprites: planes in 4 x 0x10000, region 3 = top bit
    md_c[2].base   = {1'b0, rb[5]};
    md_c[2].stride = 25'h0010000;
end

//--------------------------------------------------------------------------- colour: palette RAM (RGBx_444, 512)

// pix = {layer, pal, pen}: 1 background 128-255, 2 sprites 256-383, 3 foreground 448-511
wire  [2:0] p_lay = cv_o.pix[15:13];
wire  [8:0] p_pal = cv_o.pix[12:4];
wire  [3:0] p_pen = cv_o.pix[3:0];
logic [8:0] idx;
always_comb begin
    case (p_lay)
        3'd1:    idx = {2'b01, p_pal[2:0], p_pen};
        3'd2:    idx = {2'b10, p_pal[2:0], p_pen};
        default: idx = {3'b111, p_pal[3:0], p_pen[1:0]};
    endcase
end
always_comb pal_a = {idx, cv_o.ph == 4'd3};                 // ph 2: {R, G}, ph 3: {B, x}

logic [3:0] cr, cg, cb;
logic       c_on;
always_ff @(posedge clk) begin
    if (cv_o.ph == 4'd3) begin
        cr   <= pr_o[4].b_q[7:4];
        cg   <= pr_o[4].b_q[3:0];
        c_on <= p_lay != 3'd0;
    end
    if (cv_o.ph == 4'd4) cb <= pr_o[4].b_q[7:4];
    if (cv_o.ce_pix) begin
        video_r      <= (c_on && !cv_o.pix_hb && !cv_o.pix_vb) ? {cr, cr} : 8'd0;
        video_g      <= (c_on && !cv_o.pix_hb && !cv_o.pix_vb) ? {cg, cg} : 8'd0;
        video_b      <= (c_on && !cv_o.pix_hb && !cv_o.pix_vb) ? {cb, cb} : 8'd0;
        video_hblank <= cv_o.pix_hb;
        video_vblank <= cv_o.pix_vb;
        video_hs     <= cv_o.pix_hs;
        video_vs     <= cv_o.pix_vs;
    end
end

endmodule
