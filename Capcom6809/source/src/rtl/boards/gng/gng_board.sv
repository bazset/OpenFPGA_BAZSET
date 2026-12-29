//============================================================================
//
//  gng_board.sv - Capcom Ghosts'n Goblins board 85606 A / B (Capcom6809 variants 1 gng, 2 diamrun)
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
//  Based on MAME capcom/gng.cpp (Pierpaolo Prazzoli, BSD-3-Clause)
//
//============================================================================

module gng_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic  [7:0] variant,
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

    output logic [16:0] rom0_a,
    input  logic  [7:0] rom0_d,
    output logic [16:0] rom1_a,
    input  logic  [7:0] rom1_d,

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

wire [6:0][23:0] rb = rom_base;           // 0 MAIN, 1 SND, 2 PROM, 3 CHR, 4 TILE, 5 SPR
wire             is_dr = variant == 8'd2; // diamrun map: no LS259, 6000 reads 0

//--------------------------------------------------------------------------- clocks (CLK_SYS 48 MHz)

logic [4:0] cdiv;
always_ff @(posedge clk) cdiv <= reset ? 5'd0 : cdiv + 5'd1;
wire run  = !pause;
wire c6m  = cdiv[2:0] == 3'd0 && run;     // 6 MHz: MC6809 EXTAL (E 1.5 MHz)
wire sce  = cdiv[3:0] == 4'd4 && run;     // 3 MHz: sound Z80
wire yce  = cdiv == 5'd12 && run;         // 1.5 MHz: YM2203
wire dtk  = cdiv[3:0] == 4'd15;           // 3 MHz: sprite DMA byte (H1)

//--------------------------------------------------------------------------- main CPU (MC68B09, 11L)

wire [15:0] ma    = m6809_0_o.a;
wire  [7:0] mdo   = m6809_0_o.dout;
wire        m_wr  = m6809_0_o.drive && !m6809_0_o.rw && m6809_0_o.e;
wire        m_ack = !m6809_0_o.ba && m6809_0_o.bs;          // vector fetch = IRQ acknowledge (9K '139)

wire sel_ram  = ma[15:13] == 3'b000;                         // 0000-1fff work RAM 2C
wire sel_fg   = ma[15:11] == 5'b00100;                       // 2000-27ff char RAM 7H
wire sel_bg   = ma[15:11] == 5'b00101;                       // 2800-2fff scroll RAM 7A
wire sel_in   = ma[15:11] == 5'b00110;                       // 3000-37ff IN0-IN4 (3A '138)
wire sel_pal  = ma[15:9]  == 7'b0011100;                     // 3800-39ff palette (RG / B)
wire sel_snd  = ma[15:8]  == 8'h3A;
wire sel_scr  = ma[15:8]  == 8'h3B && ma[3:2] == 2'b10;      // 3b08-3b0b scroll x / y
wire sel_dma  = ma[15:8]  == 8'h3C;                          // OKOUT: any access (the POST reads 3c00)
wire sel_259  = ma[15:8]  == 8'h3D;                          // LS259 9B
wire sel_bank = ma[15:8]  == 8'h3E;                          // bank latch 3C
wire sel_bnk  = ma[15:13] == 3'b010;                         // 4000-5fff banked ROM
wire sel_rom  = ma[15:13] >= 3'b011;                         // 6000-ffff

logic [7:0] snd_latch, scx_lo, scy_lo;
logic       scx_hi, scy_hi;
logic [2:0] bank;
logic [7:0] q259;

always_ff @(posedge clk) begin
    if (m_wr) begin
        if (sel_snd)  snd_latch <= mdo;
        if (sel_bank) bank      <= mdo[2:0];
        if (sel_259 && !is_dr) q259[ma[2:0]] <= mdo[0];
        if (sel_scr) case (ma[1:0])
            2'd0: scx_lo <= mdo;
            2'd1: scx_hi <= mdo[0];
            2'd2: scy_lo <= mdo;
            2'd3: scy_hi <= mdo[0];
        endcase
    end
    if (reset) begin
        snd_latch <= 8'd0; scx_lo <= 8'd0; scy_lo <= 8'd0; scx_hi <= 1'b0; scy_hi <= 1'b0;
        bank <= 3'd0; q259 <= 8'd0;
    end
end

wire flip_g  = !is_dr && !q259[0];                           // Q0 FLIP (inverted)
wire snd_rst = !is_dr && !q259[1];                           // Q1 SRES: sound CPU + YM2203 reset while low

// program store: MAIN = maincpu ROM 0x4000-0x17fff rebased to 0 (page 4 = 0x0000, 6000-ffff = 0x2000.., pages 0-3 = 0xc000..)
logic [16:0] m_off;
always_comb begin
    if (sel_bnk) m_off = bank == 3'd4 ? {4'd0, ma[12:0]} : 17'h0C000 + {2'd0, bank[1:0], ma[12:0]};
    else         m_off = {1'b0, ma} - 17'h04000;
end
wire [23:0] m_rom = rb[0] + {7'd0, m_off};
assign rom0_a = m_rom[16:0];

logic [7:0] in_d;
always_comb begin
    case (ma[2:0])
        3'd0:    in_d = in_ports[7:0];                       // SYSTEM
        3'd1:    in_d = in_ports[15:8];                      // P1
        3'd2:    in_d = in_ports[23:16];                     // P2
        3'd3:    in_d = in_ports[31:24];                     // DSW1
        3'd4:    in_d = in_ports[39:32];                     // DSW2
        default: in_d = 8'hFF;
    endcase
end

logic [7:0] m_di;
always_comb begin
    if (sel_ram)                         m_di = pr_o[0].a_q;
    else if (sel_fg)                     m_di = pr_o[2].a_q;
    else if (sel_bg)                     m_di = pr_o[1].a_q;
    else if (sel_in)                     m_di = in_d;
    else if (is_dr && ma == 16'h6000)    m_di = 8'h00;
    else if (sel_bnk || sel_rom)         m_di = rom0_d;
    else                                 m_di = 8'hFF;
end

// IRQ: '74 9J set at the start of vblank (line 240), cleared by the vector fetch
logic m_irq;
wire  lstart = cv_o.ce_pix && cv_o.hc == 10'd0;
always_ff @(posedge clk) begin
    if (lstart && cv_o.vc == 9'd240) m_irq <= 1'b1;
    if (m_ack) m_irq <= 1'b0;
    if (reset) m_irq <= 1'b0;
end

// sprite DMA: OKOUT (3c00 access) -> HALT; at BA / BS = 11 the counter copies objects 1e00-1f7f into the 2114 buffer,
// one byte per H1 (3 MHz), then releases HALT
localparam logic [1:0] DMA_IDLE = 2'd0, DMA_HALT = 2'd1, DMA_RUN = 2'd2, DMA_DONE = 2'd3;
logic [1:0] dma_st;
logic [8:0] dma_a, dma_wa;
logic       dma_wr;
wire        dma_hit = m6809_0_o.drive && m6809_0_o.e && sel_dma;
always_ff @(posedge clk) begin
    dma_wr <= 1'b0;
    case (dma_st)
        DMA_IDLE: if (dma_hit) dma_st <= DMA_HALT;
        DMA_HALT: if (m6809_0_o.ba && m6809_0_o.bs) begin
            dma_st <= DMA_RUN;
            dma_a  <= 9'd0;
        end
        DMA_RUN: if (dtk) begin
            dma_wr <= 1'b1;
            dma_wa <= dma_a;
            dma_a  <= dma_a + 9'd1;
            if (dma_a == 9'd383) dma_st <= DMA_DONE;
        end
        default: if (!dma_hit) dma_st <= DMA_IDLE;
    endcase
    if (reset) dma_st <= DMA_IDLE;
end

// MRDY: char RAM serves the CPU only while H2 = H4 = 1, scroll RAM only in scrolled-H slot 7 of each 8 pixels
// (flip-inverted); otherwise E is stretched
wire [2:0] sh8     = cv_o.hc[2:0] + scx_lo[2:0];
wire       chr_rdy = cv_o.hc[2:1] == 2'b11;
wire       scr_rdy = flip_g ? sh8 == 3'd0 : sh8 == 3'd7;
wire       m_mrdy  = !(m6809_0_o.drive && ((sel_fg && !chr_rdy) || (sel_bg && !scr_rdy)));

assign m6809_0_i.reset_n   = !reset;
assign m6809_0_i.halt_n    = !(dma_st == DMA_HALT || dma_st == DMA_RUN);
assign m6809_0_i.cen4      = c6m;
assign m6809_0_i.e         = 1'b0;
assign m6809_0_i.q         = 1'b0;
assign m6809_0_i.irq_n     = !m_irq;
assign m6809_0_i.firq_n    = 1'b1;
assign m6809_0_i.nmi_n     = 1'b1;
assign m6809_0_i.mrdy      = m_mrdy;
assign m6809_0_i.dmabreq_n = 1'b1;
assign m6809_0_i.tsc       = 1'b0;
assign m6809_0_i.d         = m_di;

//--------------------------------------------------------------------------- sound: custom 13K (Z80 + 2K RAM), 2 x YM2203

wire [15:0] sa     = z80r_0_o.a;
wire        s_mreq = !z80r_0_o.mreq_n;
wire        s_wr   = !z80r_0_o.wr_n;
wire        s_inta = !z80r_0_o.m1_n && !z80r_0_o.iorq_n;
wire        s_rom  = !sa[15];                                // 0000-7fff
wire        s_ram  = sa[15:11] == 5'b11000;                  // c000-c7ff
wire        s_lat  = sa[15:11] == 5'b11001;                  // c800
wire        s_ym0  = s_mreq && s_wr && sa[15:13] == 3'b111 && !sa[1];   // e000-e001
wire        s_ym1  = s_mreq && s_wr && sa[15:13] == 3'b111 && sa[1];    // e002-e003

// SINT from V32: 4 per frame
logic s_int;
always_ff @(posedge clk) begin
    if (lstart && cv_o.vc[5:0] == 6'd32) s_int <= 1'b1;
    if (s_inta) s_int <= 1'b0;
    if (reset || snd_rst) s_int <= 1'b0;
end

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

assign z80r_0_i.reset_n = !(reset || snd_rst);
assign z80r_0_i.ce      = sce;
assign z80r_0_i.wait_n  = 1'b1;
assign z80r_0_i.int_n   = !s_int;
assign z80r_0_i.nmi_n   = 1'b1;
assign z80r_0_i.di      = s_di;

assign ym2203_0_i.rst    = reset;
assign ym2203_0_i.ce     = yce;
assign ym2203_0_i.ic_n   = !(reset || snd_rst);
assign ym2203_0_i.cs_n   = !s_ym0;
assign ym2203_0_i.we_n   = !s_ym0;
assign ym2203_0_i.rd_n   = 1'b1;
assign ym2203_0_i.a0     = sa[0];
assign ym2203_0_i.din    = z80r_0_o.dout;
assign ym2203_0_i.ioa_in = 8'hFF;
assign ym2203_0_i.iob_in = 8'hFF;

assign ym2203_1_i.rst    = reset;
assign ym2203_1_i.ce     = yce;
assign ym2203_1_i.ic_n   = !(reset || snd_rst);
assign ym2203_1_i.cs_n   = !s_ym1;
assign ym2203_1_i.we_n   = !s_ym1;
assign ym2203_1_i.rd_n   = 1'b1;
assign ym2203_1_i.a0     = sa[0];
assign ym2203_1_i.din    = z80r_0_o.dout;
assign ym2203_1_i.ioa_in = 8'hFF;
assign ym2203_1_i.iob_in = 8'hFF;

// mixer: 6 AC-coupled SSG channels (DC tracker, ~2 Hz) + the 2 FM DACs, x 5 / 16, saturated
wire signed [19:0] ssg20 = {6'd0, ym2203_0_o.ssg_a} + {6'd0, ym2203_0_o.ssg_b} + {6'd0, ym2203_0_o.ssg_c}
                         + {6'd0, ym2203_1_o.ssg_a} + {6'd0, ym2203_1_o.ssg_b} + {6'd0, ym2203_1_o.ssg_c};
wire signed [19:0] fm20  = {{4{ym2203_0_o.fm[15]}}, ym2203_0_o.fm} + {{4{ym2203_1_o.fm[15]}}, ym2203_1_o.fm};
logic [9:0]         dc_div;
logic signed [31:0] ssg_dc;                // SSG mean, 20.12 fixed point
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

//--------------------------------------------------------------------------- video: line scanner (items for the engine)

// per line, painter order: scroll back half (every tile, all pens), objects (the first 24 of 96 on the line, drawn
// highest first so object 0 ends on top), scroll front half (split-type-1 tiles, pens 0 / 6 clear), characters
localparam logic [4:0] SC_IDLE = 5'd0, BG_A = 5'd1, BG_B = 5'd2, BG_C = 5'd3, BG_P0 = 5'd4, BG_P1 = 5'd5,
                       OS_A = 5'd6, OS_B = 5'd7, OS_C = 5'd8, SP_A = 5'd9, SP_B = 5'd10, SP_C = 5'd11, SP_D = 5'd12,
                       SP_E = 5'd13, SP_P0 = 5'd14, SP_P1 = 5'd15, FG_A = 5'd16, FG_B = 5'd17, FG_C = 5'd18,
                       FG_P = 5'd19, SC_EOL = 5'd20;
logic [4:0]  sc;
logic        front;                       // scroll pass: 0 back, 1 front
logic [7:0]  y;
logic [6:0]  k;                           // scroll tile 0..16 / object 0..95 / char column 0..31
logic [7:0]  t_code, t_col, o0, o1, o2, o3;
logic [23:0][6:0] olist;                  // per-line object list (11H 12H / 11J 12J): up to 24
logic [4:0]  ocnt, oj;
logic [8:0]  pal_a;                       // palette RAM colour lookup (B4 port B)

// scroll: 512 x 512 map of 16 x 16, column-major; tile k covers screen x 16k - (scroll x & 15)
wire  [8:0] scx   = {scx_hi, scx_lo};
wire  [8:0] scy   = {scy_hi, scy_lo};
wire  [8:0] bmx   = scx + {k[4:0], 4'd0};
wire  [8:0] bmy   = scy + {1'b0, y};
wire  [9:0] bg_ca = {bmx[8:4], bmy[8:4]};
wire signed [10:0] bg_x = $signed({2'b00, k[4:0], 4'd0}) - $signed({7'd0, scx[3:0]});
wire        bg_fx = t_col[4];
wire        bg_fy = t_col[5];
wire  [3:0] bg_r  = bg_fy ? ~bmy[3:0] : bmy[3:0];
wire        bg_push = !front || t_col[3];

// objects: y match for the list scan, then the listed objects pushed last-listed first
wire  [7:0] sp_o  = y - o2;
wire        o_hit = y >= pr_o[5].b_q && (y - pr_o[5].b_q) < 8'd16;
wire  [6:0] sp_idx = olist[oj];
wire        sp_fx = o1[2];
wire        sp_fy = o1[3];
wire signed [10:0] sp_x = $signed({3'b000, o3}) - $signed({2'b00, o1[0], 8'd0});

// characters: 32 x 32 of 8 x 8, row-major
wire  [9:0] fg_ca = {y[7:3], k[4:0]};
wire        fg_fx = t_col[4];
wire        fg_fy = t_col[5];

always_comb begin
    pr_i = '0;
    // B0 work RAM 0000-1fff: A = CPU / DMA reads, B = hiscore
    pr_i[0].a_addr = dma_st == DMA_RUN ? {3'd0, 13'h1E00 + {4'd0, dma_a}} : {3'd0, ma[12:0]};
    pr_i[0].a_d    = mdo;
    pr_i[0].a_we   = m_wr && sel_ram;
    pr_i[0].b_addr = {3'd0, hs_address[12:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write;
    // B1 scroll RAM 2800-2fff: code 000-3ff, attribute 400-7ff
    pr_i[1].a_addr = {5'd0, ma[10:0]};
    pr_i[1].a_d    = mdo;
    pr_i[1].a_we   = m_wr && sel_bg;
    pr_i[1].b_addr = {5'd0, sc == BG_A ? {1'b0, bg_ca} : {1'b1, bg_ca}};
    // B2 char RAM 2000-27ff
    pr_i[2].a_addr = {5'd0, ma[10:0]};
    pr_i[2].a_d    = mdo;
    pr_i[2].a_we   = m_wr && sel_fg;
    pr_i[2].b_addr = {5'd0, sc == FG_A ? {1'b0, fg_ca} : {1'b1, fg_ca}};
    // B3 sound RAM c000-c7ff
    pr_i[3].a_addr = {5'd0, sa[10:0]};
    pr_i[3].a_d    = z80r_0_o.dout;
    pr_i[3].a_we   = s_mreq && s_wr && s_ram;
    // B4 palette: A = CPU 3800-38ff RG, 3900-39ff B; B = colour lookup
    pr_i[4].a_addr = {7'd0, ma[8:0]};
    pr_i[4].a_d    = mdo;
    pr_i[4].a_we   = m_wr && sel_pal;
    pr_i[4].b_addr = {7'd0, pal_a};
    // B5 object buffer 12E / 11E: A = DMA writes, B = scanner
    pr_i[5].a_addr = {7'd0, dma_wa};
    pr_i[5].a_d    = pr_o[0].a_q;
    pr_i[5].a_we   = dma_wr;
    pr_i[5].b_addr = (sc == OS_A || sc == OS_B) ? {7'd0, k, 2'd2}
                   : {7'd0, sp_idx, sc == SP_A ? 2'd0 : sc == SP_B ? 2'd1 : sc == SP_C ? 2'd2 : 2'd3};
end

assign hs_data_out = pr_o[0].b_q;

// the item being pushed
capvid_pkg::item_t it_c;
capvid_pkg::raster_t r_c;
capvid_pkg::mode_t [7:0] md_c;
always_comb begin
    it_c = '0;
    case (sc)
        BG_P0, BG_P1: begin
            it_c.mode    = 3'd1;
            it_c.code    = {3'd0, t_col[7:6], t_code};
            it_c.row     = {1'b0, bg_r};
            it_c.col     = {1'b0, (sc == BG_P1) ^ bg_fx};
            it_c.flipx   = bg_fx;
            it_c.x       = bg_x + (sc == BG_P1 ? 11'sd8 : 11'sd0);
            it_c.pal     = {6'd0, t_col[2:0]};
            it_c.layer   = 3'd1;
            it_c.tr_mask = front ? 16'h0041 : 16'h0000;
        end
        SP_P0, SP_P1: begin
            it_c.mode    = 3'd2;
            it_c.code    = {3'd0, o1[7:6], o0};
            it_c.row     = {1'b0, sp_fy ? ~sp_o[3:0] : sp_o[3:0]};
            it_c.col     = {1'b0, (sc == SP_P1) ^ sp_fx};
            it_c.flipx   = sp_fx;
            it_c.x       = sp_x + (sc == SP_P1 ? 11'sd8 : 11'sd0);
            it_c.pal     = {7'd0, o1[5:4]};
            it_c.layer   = 3'd2;
            it_c.tr_mask = 16'h8000;
        end
        default: begin                    // FG_P
            it_c.mode    = 3'd0;
            it_c.code    = {3'd0, t_col[7:6], t_code};
            it_c.row     = {2'b00, fg_fy ? ~y[2:0] : y[2:0]};
            it_c.flipx   = fg_fx;
            it_c.x       = $signed({3'b000, k[4:0], 3'd0});
            it_c.pal     = {5'd0, t_col[3:0]};
            it_c.layer   = 3'd3;
            it_c.tr_mask = 16'h0008;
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
        BG_B: begin t_code <= pr_o[1].b_q; sc <= BG_C; end
        BG_C: begin t_col  <= pr_o[1].b_q; sc <= BG_P0; end
        BG_P0: if (cv_o.it_ready || !bg_push) sc <= BG_P1;
        BG_P1: if (cv_o.it_ready || !bg_push) begin
            k <= (k == 7'd16) ? 7'd0 : k + 7'd1;
            if (k != 7'd16)  sc <= BG_A;
            else if (!front) begin sc <= OS_A; ocnt <= 5'd0; end
            else             sc <= FG_A;
        end
        // object list: objects 0..95 in order, the first 24 on line y
        OS_A: sc <= OS_B;
        OS_B: begin
            if (o_hit && ocnt != 5'd24) begin
                olist[ocnt] <= k;
                ocnt <= ocnt + 5'd1;
            end
            k  <= (k == 7'd95) ? 7'd0 : k + 7'd1;
            sc <= (k == 7'd95) ? OS_C : OS_A;
        end
        OS_C: if (ocnt != 5'd0) begin
            oj <= ocnt - 5'd1;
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
            if (oj != 5'd0) begin
                oj <= oj - 5'd1;
                sc <= SP_A;
            end else begin
                front <= 1'b1;
                sc    <= BG_A;
            end
        end
        FG_A: sc <= FG_B;
        FG_B: begin t_code <= pr_o[2].b_q; sc <= FG_C; end
        FG_C: begin t_col  <= pr_o[2].b_q; sc <= FG_P; end
        FG_P: if (cv_o.it_ready) begin
            k  <= k + 7'd1;
            sc <= (k == 7'd31) ? SC_EOL : FG_A;
        end
        default: sc <= SC_IDLE;           // SC_EOL
    endcase
    if (reset) sc <= SC_IDLE;
end

//--------------------------------------------------------------------------- engine set-up

always_comb begin
    r_c.htot   = 10'd384;
    r_c.hvis   = 10'd256;
    r_c.hs0    = 10'd306;
    r_c.hs1    = 10'd334;
    r_c.vtot   = 9'd262;
    r_c.vs     = 9'd16;
    r_c.ve     = 9'd240;
    r_c.vs0    = 9'd251;
    r_c.vs1    = 9'd254;
    r_c.vmir   = 9'd255;
    r_c.pixdiv = 4'd8;
    md_c       = '0;
    md_c[0].fmt    = capvid_pkg::FMT_C8X2;                   // chars 11E
    md_c[0].base   = {1'b0, rb[3]};
    md_c[1].fmt    = capvid_pkg::FMT_T16X3;                  // scroll: planes {2/3, 1/3, 0} of 3 x 0x8000
    md_c[1].base   = {1'b0, rb[4]} + 25'h0010000;
    md_c[1].stride = 25'h1FF8000;                            // -0x8000
    md_c[2].fmt    = capvid_pkg::FMT_S16X4;                  // objects: 2 x 0x10000
    md_c[2].base   = {1'b0, rb[5]};
    md_c[2].stride = 25'h0010000;
end

//--------------------------------------------------------------------------- colour: palette RAM (2148H x 3, RGBx_444)

// pix = {layer, pal, pen}: 1 scroll 00-3f, 2 objects 40-7f, 3 chars 80-bf
wire  [2:0] p_lay = cv_o.pix[15:13];
wire  [8:0] p_pal = cv_o.pix[12:4];
wire  [3:0] p_pen = cv_o.pix[3:0];
logic [7:0] idx;
always_comb begin
    case (p_lay)
        3'd1:    idx = {2'b00, p_pal[2:0], p_pen[2:0]};
        3'd2:    idx = {2'b01, p_pal[1:0], p_pen};
        default: idx = {2'b10, p_pal[3:0], p_pen[1:0]};
    endcase
end
always_comb pal_a = (cv_o.ph == 4'd3) ? {1'b1, idx} : {1'b0, idx};   // ph 2: RG, ph 3: B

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
