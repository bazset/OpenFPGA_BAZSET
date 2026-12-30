//============================================================================
//
//  wc90_board.sv - Tecmo World Cup '90 board and its bootlegs (TehkanZ80 variants 9 / 10)
//  Copyright (C) 2026 Rodimus
//  Based on MAME wc90.cpp (Ernesto Corvi; BSD-3-Clause)
//  Based on MAME wc90b.cpp (Ernesto Corvi; BSD-3-Clause)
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
//  One board, two modes: wc90 (variant 9, bl = 0; sub-variants 0 twcup90 / a / b / c, 1 twcup90t, 2 pac90) and the
//  bootlegs (variant 10, bl = 1; sub-variants 0 twcup90b1 / ba / b2 / b3 / bb, 1 eurogael).
//
//  wc90: clk 48 MHz. Main / sub Z80 clk / 6, sound Z80 clk / 12, YM2608 clk / 6, pixel clk / 8, 384 x 264.
//    Main: 0000-7fff ROM, 8000-9fff RAM, a000 fg, b000 RAM, c000 bg, d000 RAM, e000 tx, f000-f7ff bank window
//    (+ 0x10000 + 0x800 x (fce0 >> 3), DDR3 rows client 1, the CPU waits per row), f800-fbff shared RAM; fc00 P1,
//    fc02 P2, fc05 SYSTEM, fc06 / fc07 DSW; writes fc02-fc47 scroll, fcc0 sound latch, fcd0 watchdog, fce0 bank.
//    Sub: 0000-bfff ROM, c000 RAM, d000 sprites, d800 RAM, e000 palette, f000 bank window (rows client 2), f800 shared
//    RAM, fc00 bank. Main / sub IRQ at vblank start, held until acknowledged.
//    Sound: 0000-bfff ROM, f000 RAM, f800-f803 YM2608, fc10 latch (NMI while unread); IRQ = YM2608. YM2608 memories:
//    wc90_ymmem (rows client 3). Mix: SSG x 0.75 + FM (L + R) x 0.5, mono.
//  Bootleg: clk 40 MHz. Main / sub Z80 x 63 / 352 (7.159 MHz; eurogael clk / 5), sound Z80 clk / 8, YM2203 clk / 32
//    (eurogael clk / 10), MSM5205 sample every 10000 clocks, pixel clk / 8, 320 x 264 (#unverified: no raw timing).
//    YM2203 #1 = the pool's YM2608 at twice the YM2203 clock, lower bank only (FM x 2, SSG x 1.5 restore YM2203
//    levels); eurogael's clk / 5 works only because it selects prescaler 6.
//    Main: as wc90 without b000 RAM (d000 RAM on eurogael only), fc00 bank; wc90b: fd00 latch, fd04-fd0e scroll,
//    fd00 / fd02 P1 / P2, fd06 / fd08 DSW, fd0c IRQ acknowledge; eurogael: fd0e latch, fd0c acknowledge, scroll in
//    video RAM (fg / tx last 4 bytes, bg df00-df03). Sub: as wc90 plus e800-efff ROM, fd0c acknowledge.
//    Sound: 0000-7fff ROM, 8000-bfff bank (+ 0x8000 + 0x4000 x e000[0], rows client 3), e000 ADPCM control (bank,
//    MSM reset), e400 ADPCM data, e800 / ec00 YM2203, f000 RAM, f800 latch (IRQ until read); NMI every second MSM
//    sample. Mix: YM2203 x 0.40 each, MSM5205 x 0.20.
//  Main and sub share ROM port 0 (the sub's clock enable 2 clocks after the main's).
//  RAM pool: 0 main RAM (B = hiscore), 1 unit cache data, 2 sound RAM + sub RAM, 3 / 11 cache tags, 4 palette,
//  5 sprites, 6 tx, 7 fg (+ wc90 b000), 8 bg (+ d000), 9 / 10 draw lists, 12 / 13 composed lines, 14 composition
//  state, 15 cache way counters, 16 main / sub shared RAM.

module wc90_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    output logic        ce_pix,

    input  logic        bl,             // bootleg board (variant 10)
    input  logic [63:0] in_ports,
    input  logic  [7:0] sub_var,
    input  logic [287:0] rbase,

    output chip_pool_pkg::z80sed_i_t z80_0_i,
    input  chip_pool_pkg::z80sed_o_t z80_0_o,
    output chip_pool_pkg::z80sed_i_t z80_1_i,
    input  chip_pool_pkg::z80sed_o_t z80_1_o,
    output chip_pool_pkg::z80sed_i_t z80_2_i,
    input  chip_pool_pkg::z80sed_o_t z80_2_o,
    output chip_pool_pkg::ym2608_i_t ym2608_0_i,
    input  chip_pool_pkg::ym2608_o_t ym2608_0_o,
    output chip_pool_pkg::ym2203sv_i_t ym2203_1_i,
    input  chip_pool_pkg::ym2203sv_o_t ym2203_1_o,
    output chip_pool_pkg::msm5205_i_t msm5205_0_i,
    input  chip_pool_pkg::msm5205_o_t msm5205_0_o,

    output logic [16:0] rom0_a,
    input  logic  [7:0] rom0_d,
    output logic [16:0] rom1_a,
    input  logic  [7:0] rom1_d,

    output logic  [7:0]       rows_req,
    output logic  [7:0][24:0] rows_addr,
    input  logic  [7:0]       rows_gnt,
    input  logic  [7:0]       rows_rdy,
    input  logic [63:0]       rows_q,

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

//--------------------------------------------------------------------------- mode, sub-variant

wire eg  = bl && sub_var == 8'd1;          // eurogael
wire trk = !bl && sub_var == 8'd1;         // twcup90t
wire pac = !bl && sub_var == 8'd2;         // pac90

//--------------------------------------------------------------------------- ROM regions (game-ID block)

// wc90: main, sub, audio, main bank, sub bank, chars, tiles1_2, tiles3_4, sprites, -, ymsnd, ym2608
// bootleg: main, sub, audio, main bank, sub bank, audio bank, chargfx, tilegfx, spritegfx
wire [23:0] rb_main  = rbase[0*24 +: 24];
wire [23:0] rb_sub   = rbase[1*24 +: 24];
wire [23:0] rb_snd   = rbase[2*24 +: 24];
wire [23:0] rb_mbank = rbase[3*24 +: 24];
wire [23:0] rb_sbank = rbase[4*24 +: 24];
wire [23:0] rb_abank = rbase[5*24 +: 24];              // bootleg
wire [23:0] rb_chr   = bl ? rbase[6*24 +: 24] : rbase[5*24 +: 24];
wire [23:0] rb_t12   = bl ? rbase[7*24 +: 24] : rbase[6*24 +: 24];   // bootleg: tilegfx
wire [23:0] rb_t34   = rbase[7*24 +: 24];
wire [23:0] rb_spr   = rbase[8*24 +: 24];              // wc90: sprites_hi = the MRA's interleave of both halves
wire [23:0] rb_adb   = rbase[10*24 +: 24];             // wc90: ymsnd
wire [23:0] rb_rhy   = rbase[11*24 +: 24];             // wc90: ym2608 (device ROM)

//--------------------------------------------------------------------------- raster (wc90 6 MHz 384 x 264, bootleg 5 MHz 320 x 264)

logic [2:0] ph;
logic [8:0] hc, vc;

wire [8:0] h_first = bl ? 9'd192 : 9'd128;
wire pix_end  = ph == 3'd7;
wire line_end = pix_end && hc == 9'd511;
wire vbl_on   = line_end && vc == 9'd495;

always_ff @(posedge clk) begin
    ph <= ph + 3'd1;
    if (pix_end) begin
        if (hc == 9'd511) begin
            hc <= h_first;
            vc <= vc == 9'd511 ? 9'd248 : vc + 9'd1;
        end else hc <= hc + 9'd1;
    end
    if (reset) begin
        ph <= 3'd0;
        hc <= h_first;
        vc <= 9'd248;
    end
end

//--------------------------------------------------------------------------- clocks, pause

logic  [8:0] macc;
logic  [3:0] sdiv;
logic  [4:0] ydiv;
logic [13:0] vdiv;
logic        m_tick, m_tick1, s_tick, a_tick, y_tick, y2_tick, v_tick;
logic  [1:0] pause_d;
wire   [8:0] m_n     = !bl || eg ? 9'd1 : 9'd63;
wire   [8:0] m_d     = !bl ? 9'd6 : eg ? 9'd5 : 9'd352;
wire   [9:0] msum    = {1'b0, macc} + {1'b0, m_n};
wire         pre_tick = msum >= {1'b0, m_d};        // m_tick in the next clock
wire   [3:0] s_per   = bl ? 4'd7 : 4'd11;           // sound CPU: clk / 8, wc90 clk / 12
// YM2203 #2 (bootleg) at y_per; the YM2608 at y_per and y2_per (bootleg: twice the YM2203 clock; wc90 clk / 6)
wire   [4:0] y_per   = !bl ? 5'd5 : eg ? 5'd9 : 5'd31;
wire   [4:0] y2_per  = !bl ? 5'd31 : eg ? 5'd4 : 5'd15;
wire         run     = !pause && pause_d == 2'b00;
wire         mce     = m_tick && run;
wire         bce     = s_tick && run;               // sub CPU
wire         ace     = a_tick && run;               // sound CPU
wire         yce     = y_tick && run;
wire         y2ce    = y2_tick && run;
wire         vce     = v_tick && run;

always_ff @(posedge clk) begin
    macc    <= pre_tick ? msum[8:0] - m_d : msum[8:0];
    m_tick  <= pre_tick;
    m_tick1 <= m_tick;
    s_tick  <= m_tick1;
    a_tick  <= sdiv == s_per;
    sdiv    <= sdiv == s_per ? 4'd0 : sdiv + 4'd1;
    y_tick  <= ydiv == y_per;
    y2_tick <= ydiv == y_per || ydiv == y2_per;
    ydiv    <= ydiv == y_per ? 5'd0 : ydiv + 5'd1;
    if (run && bl) begin
        v_tick <= vdiv == 14'd9999;
        vdiv   <= vdiv == 14'd9999 ? 14'd0 : vdiv + 14'd1;
    end else v_tick <= 1'b0;
    pause_d <= {pause_d[0], pause};
    if (reset) begin
        macc    <= 9'd0;
        m_tick  <= 1'b0;
        m_tick1 <= 1'b0;
        s_tick  <= 1'b0;
        sdiv    <= 4'd0;
        a_tick  <= 1'b0;
        ydiv    <= 5'd0;
        y_tick  <= 1'b0;
        y2_tick <= 1'b0;
        vdiv    <= 14'd0;
        v_tick  <= 1'b0;
    end
end

//--------------------------------------------------------------------------- main CPU

wire [15:0] ma     = z80_0_o.a;
wire        m_mreq = !z80_0_o.mreq_n;
wire        m_rd   = !z80_0_o.rd_n;
wire        m_wr   = !z80_0_o.wr_n;
wire        m_mwr  = m_mreq && m_wr;

wire sel_rom  = !ma[15];
wire sel_wram = ma[15:13] == 3'b100;
wire sel_fg   = ma[15:12] == 4'hA;
wire sel_fgr  = ma[15:12] == 4'hB && !bl;      // wc90 RAM in block 7's upper half
wire sel_bg   = ma[15:12] == 4'hC;
wire sel_bgr  = ma[15:12] == 4'hD && (!bl || eg);   // RAM in block 8's upper half
wire sel_tx   = ma[15:12] == 4'hE;
wire sel_bank = ma[15:11] == 5'b11110;
wire sel_shm  = ma[15:10] == 6'b111110;
wire sel_fc   = ma == 16'hFC00 && bl;          // bootleg bank
wire sel_io   = bl ? ma[15:4] == 12'hFD0 : ma[15:8] == 8'hFC;

// write strobe: once per bus cycle, held while a video read of the same address is under way (wc90_video m_hold) or
// while the sub CPU's read of the shared RAM is registered (the clock before its clock enable)
logic mwr_done;
logic m_vhold;
wire  m_hold = m_vhold || (sel_shm && m_tick1);
wire  m_want = m_mwr && !mwr_done && run;
wire  m_wstb = m_want && !m_hold;
always_ff @(posedge clk) begin
    if (!m_mwr) mwr_done <= 1'b0;
    else if (m_wstb) mwr_done <= 1'b1;
end

// main CPU reads: the read strobe's first clock (IRQ acknowledge on wc90b)
logic mrd_q;
always_ff @(posedge clk) mrd_q <= m_mreq && m_rd;
wire  m_rstb = m_mreq && m_rd && !mrd_q;

logic       m_irq, b_irq, latch_pend;
logic [7:0] sx1, sy1, sx2, sy2, slo, snd_latch;
logic [4:0] m_bank, b_bank;
logic       a_bank;
logic [7:0] fs_x0, fs_x1, fs_y0, fs_y1, bs_x0, bs_x1, bs_y0, bs_y1, ts_x0, ts_x1, ts_y0, ts_y1;
logic       s_latch_rd, s_inta;

wire m_inta     = !z80_0_o.iorq_n && !z80_0_o.m1_n;
wire m_latch_wr = m_wstb && sel_io && (bl ? ma[3:0] == (eg ? 4'hE : 4'h0) : ma[7:0] == 8'hC0);
wire m_ack      = !bl ? m_inta :
                  eg  ? (m_wstb && sel_io && ma[3:0] == 4'hC) : (m_rstb && sel_io && ma[3:0] == 4'hC);

always_ff @(posedge clk) begin
    if (m_wstb && sel_io && bl && !eg) begin
        case (ma[3:0])
            4'h4: sy1 <= z80_0_o.dout;
            4'h6: sx1 <= z80_0_o.dout;
            4'h8: sy2 <= z80_0_o.dout;
            4'hA: sx2 <= z80_0_o.dout;
            4'hE: slo <= z80_0_o.dout;
            default: ;
        endcase
    end
    // wc90 scroll registers (fc02-fc47) into the same holders as eurogael's {x0, x1, y0, y1}
    if (m_wstb && sel_io && !bl) begin
        case (ma[7:0])
            8'h02: ts_y0 <= z80_0_o.dout;
            8'h06: ts_x0 <= z80_0_o.dout;
            8'h07: ts_x1 <= z80_0_o.dout;
            8'h22: fs_y0 <= z80_0_o.dout;
            8'h23: fs_y1 <= z80_0_o.dout;
            8'h26: fs_x0 <= z80_0_o.dout;
            8'h27: fs_x1 <= z80_0_o.dout;
            8'h42: bs_y0 <= z80_0_o.dout;
            8'h43: bs_y1 <= z80_0_o.dout;
            8'h46: bs_x0 <= z80_0_o.dout;
            8'h47: bs_x1 <= z80_0_o.dout;
            8'hE0: m_bank <= z80_0_o.dout[7:3];
            default: ;
        endcase
    end
    if (m_latch_wr) snd_latch <= z80_0_o.dout;
    if (m_wstb && sel_fc) m_bank <= z80_0_o.dout[7:3];
    // eurogael scroll registers: fg / tx video RAM bytes ffc-fff, bg RAM df00-df03
    if (m_wstb && eg && sel_fg && ma[11:2] == 10'h3FF) begin
        case (ma[1:0])
            2'd0: fs_x0 <= z80_0_o.dout;
            2'd1: fs_x1 <= z80_0_o.dout;
            2'd2: fs_y0 <= z80_0_o.dout;
            default: fs_y1 <= z80_0_o.dout;
        endcase
    end
    if (m_wstb && eg && sel_tx && ma[11:2] == 10'h3FF) begin
        case (ma[1:0])
            2'd0: ts_x0 <= z80_0_o.dout;
            2'd1: ts_x1 <= z80_0_o.dout;
            2'd2: ts_y0 <= z80_0_o.dout;
            default: ts_y1 <= z80_0_o.dout;
        endcase
    end
    if (m_wstb && eg && sel_bgr && ma[11:2] == 10'h3C0) begin
        case (ma[1:0])
            2'd0: bs_x0 <= z80_0_o.dout;
            2'd1: bs_x1 <= z80_0_o.dout;
            2'd2: bs_y0 <= z80_0_o.dout;
            default: bs_y1 <= z80_0_o.dout;
        endcase
    end
    if (m_ack) m_irq <= 1'b0;
    else if (vbl_on) m_irq <= 1'b1;
    if (m_latch_wr) latch_pend <= 1'b1;
    else if (s_latch_rd || (bl && s_inta)) latch_pend <= 1'b0;
    if (reset) begin
        m_irq      <= 1'b0;
        latch_pend <= 1'b0;
        sx1        <= 8'd0;
        sy1        <= 8'd0;
        sx2        <= 8'd0;
        sy2        <= 8'd0;
        slo        <= 8'd0;
        snd_latch  <= 8'd0;
        m_bank     <= 5'd0;
        {fs_x0, fs_x1, fs_y0, fs_y1} <= 32'd0;
        {bs_x0, bs_x1, bs_y0, bs_y1} <= 32'd0;
        {ts_x0, ts_x1, ts_y0, ts_y1} <= 32'd0;
    end
end

// inputs (port bytes in MRA order: wc90 P1, P2, SYSTEM, DSW1, DSW2; bootleg P1, P2, DSW1, DSW2)
wire [7:0] p_p1 = in_ports[7:0], p_p2 = in_ports[15:8];
wire [7:0] p_sys  = in_ports[23:16];
wire [7:0] p_dsw1 = bl ? in_ports[23:16] : in_ports[31:24];
wire [7:0] p_dsw2 = bl ? in_ports[31:24] : in_ports[39:32];

logic        rows_req_v;
logic [24:0] rows_addr_v;
logic        b_req1, b_req2, b_req3, y_req3;
logic [24:0] b_addr1, b_addr2, b_addr3, y_addr3;

wire  [7:0] mbw_q;
wire        m_wait;
wire        m_babs    = rb_mbank == 24'hFFFFFF;          // pac90: no bank ROM (reads 0)
wire        m_bank_rd = m_mreq && m_rd && sel_bank && !m_babs;
wc90_bank mbw
(
    .clk(clk), .reset(reset), .rd(m_bank_rd),
    .addr(rb_mbank + 24'h008000 + {8'd0, m_bank, ma[10:0]}), .wait_o(m_wait), .q(mbw_q),
    .row_req(b_req1), .row_addr(b_addr1), .row_gnt(rows_gnt[1]), .row_rdy(rows_rdy[1]), .row_q(rows_q)
);

logic [7:0] m_di;
always_comb begin
    m_di = 8'hFF;
    if (m_mreq) begin
        if (sel_rom) m_di = rom0_d;
        else if (sel_wram) m_di = pr_o[0].a_q;
        else if (sel_fg || sel_fgr) m_di = pr_o[7].a_q;
        else if (sel_bg || sel_bgr) m_di = pr_o[8].a_q;
        else if (sel_tx) m_di = pr_o[6].a_q;
        else if (sel_bank) m_di = m_babs ? 8'h00 : mbw_q;
        else if (sel_shm) m_di = pr_o[16].a_q;
        else if (sel_io && bl) begin
            case (ma[3:0])
                4'h0: m_di = p_p1;
                4'h2: m_di = p_p2;
                4'h6: m_di = p_dsw1;
                4'h8: m_di = p_dsw2;
                default: m_di = 8'hFF;
            endcase
        end else if (sel_io) begin
            case (ma[7:0])
                8'h00: m_di = p_p1;
                8'h02: m_di = p_p2;
                8'h05: m_di = p_sys;
                8'h06: m_di = p_dsw1;
                8'h07: m_di = p_dsw2;
                default: m_di = 8'hFF;
            endcase
        end
    end
end

assign z80_0_i.reset_n = !reset;
assign z80_0_i.ce      = mce;
assign z80_0_i.wait_n  = !m_wait;
assign z80_0_i.int_n   = !m_irq;
assign z80_0_i.nmi_n   = 1'b1;
assign z80_0_i.di      = m_di;

//--------------------------------------------------------------------------- sub CPU

wire [15:0] ba     = z80_1_o.a;
wire        b_mreq = !z80_1_o.mreq_n;
wire        b_rd   = !z80_1_o.rd_n;
wire        b_wr   = !z80_1_o.wr_n;
wire        b_mwr  = b_mreq && b_wr;

wire b_rom  = ba[15:14] != 2'b11 || (bl && ba[15:11] == 5'b11101);   // 0000-bfff (bootleg: + e800-efff)
wire b_ramc = ba[15:12] == 4'hC;
wire b_spr  = ba[15:11] == 5'b11010;
wire b_ramd = ba[15:11] == 5'b11011;
wire b_pal  = ba[15:11] == 5'b11100;
wire b_win  = ba[15:11] == 5'b11110;
wire b_shm  = ba[15:10] == 6'b111110;
wire b_fc   = ba == 16'hFC00;
wire b_ackw = ba == 16'hFD0C && bl;

logic bwr_done;
logic s_vhold;
wire  b_hold = s_vhold || (b_shm && pre_tick);
wire  b_want = b_mwr && !bwr_done && run;
wire  b_wstb = b_want && !b_hold;
always_ff @(posedge clk) begin
    if (!b_mwr) bwr_done <= 1'b0;
    else if (b_wstb) bwr_done <= 1'b1;
end

wire b_inta = !z80_1_o.iorq_n && !z80_1_o.m1_n;

always_ff @(posedge clk) begin
    if (b_wstb && b_fc) b_bank <= z80_1_o.dout[7:3];
    if (bl ? b_wstb && b_ackw : b_inta) b_irq <= 1'b0;
    else if (vbl_on) b_irq <= 1'b1;
    if (reset) begin
        b_bank <= 5'd0;
        b_irq  <= 1'b0;
    end
end

wire  [7:0] sbw_q;
wire        b_wait;
wire        b_bank_rd = b_mreq && b_rd && b_win;
wc90_bank sbw
(
    .clk(clk), .reset(reset), .rd(b_bank_rd),
    .addr(rb_sbank + (bl ? 24'h000000 : 24'h004000) + {8'd0, b_bank, ba[10:0]}), .wait_o(b_wait), .q(sbw_q),
    .row_req(b_req2), .row_addr(b_addr2), .row_gnt(rows_gnt[2]), .row_rdy(rows_rdy[2]), .row_q(rows_q)
);

logic [7:0] b_di;
always_comb begin
    b_di = 8'hFF;
    if (b_mreq) begin
        if (b_rom) b_di = rom0_d;
        else if (b_ramc || b_ramd) b_di = pr_o[2].b_q;
        else if (b_spr) b_di = pr_o[5].a_q;
        else if (b_pal) b_di = pr_o[4].a_q;
        else if (b_win) b_di = sbw_q;
        else if (b_shm) b_di = pr_o[16].b_q;
    end
end

// ROM read port 0: the sub CPU's address in the clock after the main CPU's clock enable (its own comes a clock later)
assign rom0_a = m_tick1 ? rb_sub[16:0] + {1'b0, ba} : rb_main[16:0] + {2'd0, ma[14:0]};

assign z80_1_i.reset_n = !reset;
assign z80_1_i.ce      = bce;
assign z80_1_i.wait_n  = !b_wait;
assign z80_1_i.int_n   = !b_irq;
assign z80_1_i.nmi_n   = 1'b1;
assign z80_1_i.di      = b_di;

//--------------------------------------------------------------------------- sound CPU

wire [15:0] sa     = z80_2_o.a;
wire        s_mreq = !z80_2_o.mreq_n;
wire        s_rd   = !z80_2_o.rd_n;
wire        s_wr   = !z80_2_o.wr_n;
// bootleg
wire        s_rom  = bl ? !sa[15] : sa[15:14] != 2'b11;   // wc90: 0000-bfff
wire        s_bank = bl && sa[15:14] == 2'b10;
wire        s_ctl  = bl && sa == 16'hE000;
wire        s_dat  = bl && sa == 16'hE400;
wire        s_ym1  = bl ? sa[15:1] == 15'h7400 : sa[15:2] == 14'h3E00;   // wc90: the YM2608 at f800-f803
wire        s_ym2  = bl && sa[15:1] == 15'h7600;
wire        s_ram  = sa[15:11] == 5'b11110;
wire        s_lat  = sa == (bl ? 16'hF800 : 16'hFC10);

logic swr_done, srd_q;
wire  s_wstb = s_mreq && s_wr && !swr_done;
wire  s_rstb = s_mreq && s_rd && !srd_q;
always_ff @(posedge clk) begin
    swr_done <= s_mreq && s_wr;
    srd_q    <= s_mreq && s_rd;
end

assign s_latch_rd = s_rstb && s_lat;
assign s_inta     = !z80_2_o.iorq_n && !z80_2_o.m1_n;

wire  [7:0] abw_q;
wire        a_wait;
wire        s_bank_rd = s_mreq && s_rd && s_bank;
wc90_bank abw
(
    .clk(clk), .reset(reset), .rd(s_bank_rd),
    .addr(rb_abank + {9'd0, a_bank, sa[13:0]}), .wait_o(a_wait), .q(abw_q),
    .row_req(b_req3), .row_addr(b_addr3), .row_gnt(rows_gnt[3]), .row_rdy(rows_rdy[3]), .row_q(rows_q)
);

logic [7:0] s_di;
always_comb begin
    s_di = 8'hFF;
    if (s_mreq) begin
        if (s_rom) s_di = rom1_d;
        else if (s_bank) s_di = abw_q;
        else if (s_ym1) s_di = ym2608_0_o.dout;
        else if (s_ym2) s_di = ym2203_1_o.dout;
        else if (s_ram) s_di = pr_o[2].a_q;
        else if (s_lat) s_di = snd_latch;
    end
end

assign rom1_a = rb_snd[16:0] + {1'b0, bl ? {1'b0, sa[14:0]} : sa};

// bootleg ADPCM: e000 control, e400 data; NMI on every second sample
logic [7:0] a_next;
logic [3:0] a_data;
logic       a_tog, a_rst, a_step;
logic [4:0] nmi_cnt;

always_ff @(posedge clk) begin
    a_step <= 1'b0;
    if (s_wstb && s_ctl) begin
        a_bank <= z80_2_o.dout[0];
        // MSM reset: bit 3 (eurogael: bit 7, set by its sound program while ADPCM is idle; #unverified)
        a_rst  <= eg ? z80_2_o.dout[7] : z80_2_o.dout[3];
    end
    if (s_wstb && s_dat) a_next <= z80_2_o.dout;
    if (nmi_cnt != 5'd0) nmi_cnt <= nmi_cnt - 5'd1;
    if (vce) begin
        a_step <= 1'b1;
        a_tog  <= !a_tog;
        if (!a_tog) begin
            a_data  <= a_next[7:4];
            nmi_cnt <= 5'd20;
        end else a_data <= a_next[3:0];
    end
    if (reset) begin
        a_bank  <= 1'b0;
        a_rst   <= 1'b0;
        a_next  <= 8'd0;
        a_data  <= 4'd0;
        a_tog   <= 1'b0;
        a_step  <= 1'b0;
        nmi_cnt <= 5'd0;
    end
end

assign msm5205_0_i.step = a_step;
assign msm5205_0_i.rst  = a_rst;
assign msm5205_0_i.data = a_data;

assign z80_2_i.reset_n = !reset;
assign z80_2_i.ce      = ace;
assign z80_2_i.wait_n  = !a_wait;
assign z80_2_i.int_n   = bl ? !latch_pend : ym2608_0_o.irq_n;
assign z80_2_i.nmi_n   = bl ? nmi_cnt == 5'd0 : !latch_pend;
assign z80_2_i.di      = s_di;

// YM2608 memories (wc90; the bootleg's YM2203 #1 never reads them: answered with 0 there)
logic        ra_ack, mb_ack;
logic  [7:0] ra_data, mb_rdata;

wc90_ymmem ymmem
(
    .clk(clk), .reset(reset || bl),
    .rb_rhy(rb_rhy), .rb_adb(rb_adb),
    .ra_req(ym2608_0_o.ra_req), .ra_addr(ym2608_0_o.ra_addr), .ra_ack(ra_ack), .ra_data(ra_data),
    .mb_req(ym2608_0_o.mb_req), .mb_we(ym2608_0_o.mb_we), .mb_addr(ym2608_0_o.mb_addr), .mb_ack(mb_ack),
    .mb_rdata(mb_rdata),
    .row_req(y_req3), .row_addr(y_addr3), .row_gnt(rows_gnt[3]), .row_rdy(rows_rdy[3]), .row_q(rows_q)
);

assign ym2608_0_i.rst      = reset;
assign ym2608_0_i.ce       = y2ce;
assign ym2608_0_i.ic_n     = 1'b1;
assign ym2608_0_i.cs_n     = !(s_mreq && s_ym1);
assign ym2608_0_i.we_n     = !s_wr;
assign ym2608_0_i.rd_n     = !s_rd;
assign ym2608_0_i.a0       = sa[0];
assign ym2608_0_i.a1       = !bl && sa[1];                   // bootleg: lower bank only (the YM2203's registers)
assign ym2608_0_i.din      = z80_2_o.dout;
assign ym2608_0_i.ioa_in   = 8'hFF;
assign ym2608_0_i.iob_in   = 8'hFF;
assign ym2608_0_i.ra_ack   = bl ? ym2608_0_o.ra_req : ra_ack;
assign ym2608_0_i.ra_data  = bl ? 8'h00 : ra_data;
assign ym2608_0_i.mb_ack   = bl ? ym2608_0_o.mb_req : mb_ack;
assign ym2608_0_i.mb_rdata = bl ? 8'h00 : mb_rdata;
`ifdef VERILATOR
int ovf_n = 0;
always_ff @(posedge clk) if (ym2608_0_o.ovf && ovf_n < 20) begin
    ovf_n <= ovf_n + 1;
    $display("WCBYMOVF YM2608 overflow");
end
`endif

assign ym2203_1_i.rst    = reset;
assign ym2203_1_i.ce     = yce && bl;
assign ym2203_1_i.ic_n   = 1'b1;
assign ym2203_1_i.cs_n   = !(s_mreq && s_ym2);
assign ym2203_1_i.we_n   = !s_wr;
assign ym2203_1_i.rd_n   = !s_rd;
assign ym2203_1_i.a0     = sa[0];
assign ym2203_1_i.din    = z80_2_o.dout;
assign ym2203_1_i.ioa_in = 8'hFF;
assign ym2203_1_i.iob_in = 8'hFF;

//--------------------------------------------------------------------------- audio

// bootleg: YM2203: FM + the 3 SSG channels, x 0.40 (x 4096: 1638); MSM5205: (signal with the 2 low DAC bits dropped)
// x 8, x 0.20 (x 4096: 819)
wire        [17:0] ssg15 = {2'd0, ym2608_0_o.ssg} + {3'd0, ym2608_0_o.ssg[15:1]};    // YM2608 SSG x 1.5
wire signed [18:0] ym0_s = {{2{ym2608_0_o.fm_l[15]}}, ym2608_0_o.fm_l, 1'b0} + $signed({1'b0, ssg15});
wire signed [18:0] ym1_s = {{3{ym2203_1_o.fm[15]}}, ym2203_1_o.fm} + $signed({5'd0, ym2203_1_o.ssg_a}) +
                           $signed({5'd0, ym2203_1_o.ssg_b}) + $signed({5'd0, ym2203_1_o.ssg_c});
wire signed [19:0] ym_s  = {ym0_s[18], ym0_s} + {ym1_s[18], ym1_s};
wire signed [31:0] ym_p  = ym_s * $signed(12'sd1638);
wire signed [14:0] msm_s = {msm5205_0_o.signal[11:2], 5'b00000};
wire signed [26:0] msm_p = msm_s * $signed(11'sd819);
wire signed [19:0] b_mix = ym_p[31:12] + {{5{msm_p[26]}}, msm_p[26:12]};
// wc90: SSG (0..32764) x 0.75 + (FM left + FM right) x 0.5
wire        [17:0] ssg_p = {3'd0, ym2608_0_o.ssg[15:1]} + {4'd0, ym2608_0_o.ssg[15:2]};
wire signed [17:0] fm_s  = $signed({{2{ym2608_0_o.fm_l[15]}}, ym2608_0_o.fm_l}) +
                           $signed({{2{ym2608_0_o.fm_r[15]}}, ym2608_0_o.fm_r});
wire signed [17:0] fm_p  = fm_s >>> 1;                   // signed operand: an arithmetic shift
wire signed [19:0] w_mix = {{2{fm_p[17]}}, fm_p} + $signed({2'b00, ssg_p});
wire signed [19:0] mix_s = bl ? b_mix : w_mix;

always_ff @(posedge clk) begin
    if (mix_s > 20'sh07FFF) audio <= 16'sh7FFF;
    else if (mix_s < 20'shF8000) audio <= 16'sh8000;
    else audio <= mix_s[15:0];
    if (reset) audio <= 16'sd0;
end

//--------------------------------------------------------------------------- video + RAM pool

ram_pool_pkg::pram_i_t [16:0] vpr;

wire        tx_want  = m_want && sel_tx;
wire        fg_want  = m_want && sel_fg;
wire        bg_want  = m_want && sel_bg;
wire        spr_want = b_want && b_spr;
wire        pal_want = b_want && b_pal;

// hiscore: main RAM on block 0 port B
wire        hs_ram  = hs_address[15:13] == 3'b100;
assign hs_data_out = pr_o[0].b_q;

always_comb begin
    pr_i = vpr;

    pr_i[0].a_addr  = {3'd0, ma[12:0]};
    pr_i[0].a_d     = z80_0_o.dout;
    pr_i[0].a_we    = m_wstb && sel_wram;
    pr_i[0].b_addr  = {3'd0, hs_address[12:0]};
    pr_i[0].b_d     = hs_data_in;
    pr_i[0].b_we    = hs_write && hs_ram;

    pr_i[2].a_addr  = {5'd0, sa[10:0]};
    pr_i[2].a_d     = z80_2_o.dout;
    pr_i[2].a_we    = s_wstb && s_ram;
    pr_i[2].b_addr  = b_ramc ? {3'd0, 1'b1, ba[11:0]} : {4'd0, 1'b1, ba[10:0]};
    pr_i[2].b_d     = z80_1_o.dout;
    pr_i[2].b_we    = b_wstb && (b_ramc || b_ramd);

    pr_i[4].a_addr  = {5'd0, ba[10:0]};
    pr_i[4].a_d     = z80_1_o.dout;
    pr_i[4].a_we    = b_wstb && b_pal;

    pr_i[5].a_addr  = {5'd0, ba[10:0]};
    pr_i[5].a_d     = z80_1_o.dout;
    pr_i[5].a_we    = b_wstb && b_spr;

    pr_i[6].a_addr  = {4'd0, ma[11:0]};
    pr_i[6].a_d     = z80_0_o.dout;
    pr_i[6].a_we    = m_wstb && sel_tx;

    pr_i[7].a_addr  = {3'd0, ma[12:0]};                    // a000 fg at 0, wc90 b000 RAM at 0x1000
    pr_i[7].a_d     = z80_0_o.dout;
    pr_i[7].a_we    = m_wstb && (sel_fg || sel_fgr);

    pr_i[8].a_addr  = {3'd0, ma[12:0]};                    // c000 bg at 0, d000 RAM at 0x1000
    pr_i[8].a_d     = z80_0_o.dout;
    pr_i[8].a_we    = m_wstb && (sel_bg || sel_bgr);

    pr_i[16].a_addr = {6'd0, ma[9:0]};
    pr_i[16].a_d    = z80_0_o.dout;
    pr_i[16].a_we   = m_wstb && sel_shm;
    pr_i[16].b_addr = {6'd0, ba[9:0]};
    pr_i[16].b_d    = z80_1_o.dout;
    pr_i[16].b_we   = b_wstb && b_shm;
end

// scroll. wc90: low byte + 256 x high byte, wrapped to each map; wc90b: fd04-fd0e registers; eurogael: RAM bytes
wire [9:0] w_bg_sx = {sx2[6:0], 3'd0} + 10'd252 + {7'd0, slo[2:0]};
wire [8:0] w_bg_sy = {sx2[7], sy2} + 9'd1;
wire [9:0] w_fg_sx = {sx1[6:0], 3'd0} + 10'd250 + {7'd0, slo[5:3]};
wire [8:0] w_fg_sy = {sx1[7], sy1} + 9'd1;
wire [9:0] r_bg_sx = {bs_x1[1:0], bs_x0} + (eg ? 10'd33 : 10'd0);
wire [8:0] r_bg_sy = {bs_y1[0], bs_y0} + {8'd0, eg};
wire [9:0] r_fg_sx = {fs_x1[1:0], fs_x0} + (eg ? 10'd33 : 10'd0);
wire [8:0] r_fg_sy = {fs_y1[0], fs_y0} + {8'd0, eg};
wire [8:0] r_tx_sx = {ts_x1[0], ts_x0} + (eg ? 9'd33 : 9'd0);
wire [7:0] r_tx_sy = ts_y0 + {7'd0, eg};
wire       w_regs  = bl && !eg;

assign rows_req  = {4'd0, bl ? b_req3 : y_req3, b_req2, b_req1, rows_req_v};
assign rows_addr = {{4{25'd0}}, bl ? b_addr3 : y_addr3, b_addr2, b_addr1, rows_addr_v};

wc90_video #(.LEAD(3), .LOOK(8)) video
(
    .clk(clk), .reset(reset),
    .ph(ph), .hc(hc), .vc(vc),
    .crt_flip(crt_flip), .bl(bl), .eg(eg), .inv(eg ? 3'b111 : 3'b100), .trk(trk), .pac(pac),
    .fg_sx(w_regs ? w_fg_sx : r_fg_sx), .fg_sy(w_regs ? w_fg_sy : r_fg_sy),
    .bg_sx(w_regs ? w_bg_sx : r_bg_sx), .bg_sy(w_regs ? w_bg_sy : r_bg_sy),
    .tx_sx(w_regs ? 9'd0 : r_tx_sx), .tx_sy(w_regs ? 8'd0 : r_tx_sy),
    .rb_chr(rb_chr), .rb_t12(rb_t12), .rb_t34(rb_t34), .rb_spr(rb_spr),
    .h_adj(h_adj), .v_adj(v_adj),
    .m_hold(m_vhold), .s_hold(s_vhold),
    .tx_we(tx_want), .fg_we(fg_want), .bg_we(bg_want), .m_a(ma[11:0]),
    .spr_we(spr_want), .pal_we(pal_want), .s_a(ba[10:0]),
    .vpr(vpr), .pr_o(pr_o),
    .row_req(rows_req_v), .row_addr(rows_addr_v), .row_gnt(rows_gnt[0]), .row_rdy(rows_rdy[0]), .row_q(rows_q),
    .ce_pix(ce_pix), .video_r(video_r), .video_g(video_g), .video_b(video_b),
    .video_hs(video_hs), .video_vs(video_vs), .video_hblank(video_hblank), .video_vblank(video_vblank)
);

endmodule
