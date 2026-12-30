//============================================================================
//
//  solomon_board.sv - Tecmo Solomon's Key (TehkanZ80 variant 5: solomon, solomonj)
//  Copyright (C) 2026 Rodimus
//  Based on MAME solomon.cpp (Mirko Buffoni; BSD-3-Clause)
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
//  #unverified (no schematic): every clock and the raster (main 4 MHz, sound 3.072 MHz, 3x YM2149 1.5 MHz, sound
//  IRQ twice a frame, 60 Hz).
//  clk = 48.000 MHz (clock set 1). Pixel 6 MHz = clk / 8 with the 6 MHz Tecmo boards' 384 x 264 counters (59.19 Hz;
//  PIX_DIV / the counter loads here and RASTER in tools/gen_mra.py change together); main Z80 4 MHz = clk / 12;
//  sound Z80 3.072 MHz = 8 / 125 of clk; YM2149 1.5 MHz = clk / 32.
//  Main map: 0000-bfff + f000-ffff ROM, c000-cfff RAM, d000-d3ff fg colour, d400-d7ff fg video, d800-dbff bg colour,
//  dc00-dfff bg video, e000-e07f sprites, e400-e5ff palette; reads e600 P1, e601 P2, e602 SYSTEM, e603 protection,
//  e604 DSW1, e605 DSW2; writes e600 NMI enable (bit 0), e604 flip (bit 0), e800 sound latch + sound NMI, e803
//  protection latch. Main NMI: a flip-flop set at vblank start while enabled, cleared by an enable write of 0 (the
//  NMI handler writes 0 then 1).
//  e603 protection read = {4'b0, bit 3 of the last e803 write, 3'b0} (#unverified, inferred from the program: it
//  writes c ^ 08 to e803, keeps it in c1b9 and expects e603 bit 3 == c1b9 bit 3; boot writes b7 to e803).
//  Sound: 0000-3fff ROM, 4000-47ff RAM, 8000 latch read; I/O 10 / 11, 20 / 21, 30 / 31 = YM2149 1-3 address / data.
//  NMI = main e800 write (pulse); IRQ = flip-flop set twice a frame (V 364, V 496), cleared by the acknowledge cycle.
//  Mix: 9 channels x 0.12.
//  RAM pool: 0 work RAM (B = hiscore), 1 row cache data, 2 sound RAM, 4 palette, 5 sprites, 6 fg video, 7 bg video,
//  11 row cache tags, 12 composed lines (4 x 256).

module solomon_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    output logic        ce_pix,

    input  logic [63:0] in_ports,
    input  logic [287:0] rbase,

    output chip_pool_pkg::z80sed_i_t z80_0_i,
    input  chip_pool_pkg::z80sed_o_t z80_0_o,
    output chip_pool_pkg::z80sed_i_t z80_2_i,
    input  chip_pool_pkg::z80sed_o_t z80_2_o,
    output chip_pool_pkg::ay8910_i_t ay8910_0_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_0_o,
    output chip_pool_pkg::ay8910_i_t ay8910_1_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_1_o,
    output chip_pool_pkg::ay8910_i_t ay8910_2_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_2_o,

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

    output ram_pool_pkg::pram_i_t [15:0] pr_i,
    input  ram_pool_pkg::pram_o_t [15:0] pr_o
);

//--------------------------------------------------------------------------- ROM regions (game-ID block)

wire [23:0] rb_main = rbase[0*24 +: 24];
wire [23:0] rb_snd  = rbase[1*24 +: 24];
wire [23:0] rb_fg   = rbase[2*24 +: 24];
wire [23:0] rb_bg   = rbase[3*24 +: 24];
wire [23:0] rb_spr  = rbase[4*24 +: 24];

//--------------------------------------------------------------------------- raster (6 MHz, 384 x 264: unverified)

logic [2:0] ph;
logic [8:0] hc, vc;

wire pix_end  = ph == 3'd7;
wire line_end = pix_end && hc == 9'd511;
wire vbl_on   = line_end && vc == 9'd495;
wire sirq_on  = line_end && (vc == 9'd495 || vc == 9'd363);
wire ay_tick  = pix_end && hc[1:0] == 2'b01;

always_ff @(posedge clk) begin
    ph <= ph + 3'd1;
    if (pix_end) begin
        if (hc == 9'd511) begin
            hc <= 9'd128;
            vc <= vc == 9'd511 ? 9'd248 : vc + 9'd1;
        end else hc <= hc + 9'd1;
    end
    if (reset) begin
        ph <= 3'd0;
        hc <= 9'd128;
        vc <= 9'd248;
    end
end

//--------------------------------------------------------------------------- clocks, pause

logic [3:0] mdiv;
logic [6:0] sacc;
logic       m_tick, s_tick;
logic [1:0] pause_d;
wire  [7:0] ssum = {1'b0, sacc} + 8'd8;
wire        run  = !pause && pause_d == 2'b00;
wire        mce  = m_tick && run;
wire        sce  = s_tick && run;
wire        ace  = ay_tick && run;

always_ff @(posedge clk) begin
    m_tick <= mdiv == 4'd11;
    mdiv   <= mdiv == 4'd11 ? 4'd0 : mdiv + 4'd1;
    if (ssum >= 8'd125) begin
        sacc   <= ssum[6:0] - 7'd125;
        s_tick <= 1'b1;
    end else begin
        sacc   <= ssum[6:0];
        s_tick <= 1'b0;
    end
    pause_d <= {pause_d[0], pause};
    if (reset) begin
        mdiv   <= 4'd0;
        m_tick <= 1'b0;
        sacc   <= 7'd0;
        s_tick <= 1'b0;
    end
end

//--------------------------------------------------------------------------- main CPU

wire [15:0] ma     = z80_0_o.a;
wire        m_mreq = !z80_0_o.mreq_n;
wire        m_wr   = !z80_0_o.wr_n;
wire        m_mwr  = m_mreq && m_wr;

wire sel_rom  = ma[15:14] != 2'b11 || ma[15:12] == 4'hF;
wire sel_wram = ma[15:12] == 4'hC;
wire sel_fg   = ma[15:11] == 5'b11010;
wire sel_bg   = ma[15:11] == 5'b11011;
wire sel_spr  = ma[15:7] == 9'b1110_0000_0;
wire sel_pal  = ma[15:9] == 7'b1110_010;
wire sel_io   = ma[15:3] == 13'h1CC0;           // e600-e607
wire sel_lat  = ma == 16'hE800;
wire sel_prot = ma == 16'hE803;

// one write per bus cycle, at pixel phase 4 (the display reads the palette at phases 1-2)
logic mwr_done;
wire  m_wstb = m_mwr && !mwr_done && ph == 3'd4;
always_ff @(posedge clk) begin
    if (!m_mwr) mwr_done <= 1'b0;
    else if (m_wstb) mwr_done <= 1'b1;
end

logic       nmi_en, nmi_q, flip_g, prot3;
logic [7:0] snd_latch;
logic [5:0] snmi_cnt;

always_ff @(posedge clk) begin
    if (m_wstb) begin
        if (sel_io && ma[2:0] == 3'd0) nmi_en <= z80_0_o.dout[0];
        if (sel_io && ma[2:0] == 3'd4) flip_g <= z80_0_o.dout[0];
        if (sel_prot) prot3 <= z80_0_o.dout[3];
        if (sel_lat) snd_latch <= z80_0_o.dout;
    end
    if (m_wstb && sel_io && ma[2:0] == 3'd0 && !z80_0_o.dout[0]) nmi_q <= 1'b0;
    else if (vbl_on && nmi_en) nmi_q <= 1'b1;
    if (m_wstb && sel_lat) snmi_cnt <= 6'd63;
    else if (snmi_cnt != 6'd0) snmi_cnt <= snmi_cnt - 6'd1;
    if (reset) begin
        nmi_en    <= 1'b0;
        nmi_q     <= 1'b0;
        flip_g    <= 1'b0;
        prot3     <= 1'b0;
        snd_latch <= 8'd0;
        snmi_cnt  <= 6'd0;
    end
end

logic [7:0] m_di;
always_comb begin
    m_di = 8'hFF;
    if (m_mreq) begin
        if (sel_rom) m_di = rom0_d;
        else if (sel_wram) m_di = pr_o[0].a_q;
        else if (sel_fg) m_di = pr_o[6].a_q;
        else if (sel_bg) m_di = pr_o[7].a_q;
        else if (sel_spr) m_di = pr_o[5].a_q;
        else if (sel_pal) m_di = pr_o[4].a_q;
        else if (sel_io) begin
            case (ma[2:0])
                3'd0: m_di = in_ports[7:0];
                3'd1: m_di = in_ports[15:8];
                3'd2: m_di = in_ports[23:16];
                3'd3: m_di = {4'd0, prot3, 3'd0};
                3'd4: m_di = in_ports[31:24];
                3'd5: m_di = in_ports[39:32];
                default: m_di = 8'h00;
            endcase
        end
    end
end

assign rom0_a = rb_main[16:0] + {1'b0, ma};

assign z80_0_i.reset_n = !reset;
assign z80_0_i.ce      = mce;
assign z80_0_i.wait_n  = 1'b1;
assign z80_0_i.int_n   = 1'b1;
assign z80_0_i.nmi_n   = !nmi_q;
assign z80_0_i.di      = m_di;

//--------------------------------------------------------------------------- sound CPU

wire [15:0] sa     = z80_2_o.a;
wire        s_mreq = !z80_2_o.mreq_n;
wire        s_rd   = !z80_2_o.rd_n;
wire        s_wr   = !z80_2_o.wr_n;
wire        s_io   = !z80_2_o.iorq_n && z80_2_o.m1_n;
wire        s_inta = !z80_2_o.iorq_n && !z80_2_o.m1_n;
wire        s_rom  = sa[15:14] == 2'b00;
wire        s_ram  = sa[15:11] == 5'b01000;
wire        s_lat  = sa == 16'h8000;
wire  [2:0] psg    = {s_io && sa[7:1] == 7'h18, s_io && sa[7:1] == 7'h10, s_io && sa[7:1] == 7'h08};

logic swr_done, sirq_q;
wire  s_wstb = s_mreq && s_wr && !swr_done;
always_ff @(posedge clk) begin
    swr_done <= s_mreq && s_wr;
    if (s_inta) sirq_q <= 1'b0;
    else if (sirq_on) sirq_q <= 1'b1;
    if (reset) sirq_q <= 1'b0;
end

logic [7:0] s_di;
always_comb begin
    s_di = 8'hFF;
    if (s_mreq) begin
        if (s_rom) s_di = rom1_d;
        else if (s_ram) s_di = pr_o[2].a_q;
        else if (s_lat) s_di = snd_latch;
    end
end

assign rom1_a = rb_snd[16:0] + {3'd0, sa[13:0]};

assign z80_2_i.reset_n = !reset;
assign z80_2_i.ce      = sce;
assign z80_2_i.wait_n  = 1'b1;
assign z80_2_i.int_n   = !sirq_q;
assign z80_2_i.nmi_n   = snmi_cnt == 6'd0;
assign z80_2_i.di      = s_di;

assign ay8910_0_i.rst    = reset;
assign ay8910_0_i.ce     = ace;
assign ay8910_0_i.sel    = 1'b1;
assign ay8910_0_i.bdir   = s_wr && psg[0];
assign ay8910_0_i.bc2    = sa[0] && psg[0];
assign ay8910_0_i.bc1    = s_rd && psg[0];
assign ay8910_0_i.din    = z80_2_o.dout;
assign ay8910_0_i.ioa_in = 8'hFF;
assign ay8910_0_i.iob_in = 8'hFF;
assign ay8910_0_i.ym     = 1'b1;

assign ay8910_1_i.rst    = reset;
assign ay8910_1_i.ce     = ace;
assign ay8910_1_i.sel    = 1'b1;
assign ay8910_1_i.bdir   = s_wr && psg[1];
assign ay8910_1_i.bc2    = sa[0] && psg[1];
assign ay8910_1_i.bc1    = s_rd && psg[1];
assign ay8910_1_i.din    = z80_2_o.dout;
assign ay8910_1_i.ioa_in = 8'hFF;
assign ay8910_1_i.iob_in = 8'hFF;
assign ay8910_1_i.ym     = 1'b1;

assign ay8910_2_i.rst    = reset;
assign ay8910_2_i.ce     = ace;
assign ay8910_2_i.sel    = 1'b1;
assign ay8910_2_i.bdir   = s_wr && psg[2];
assign ay8910_2_i.bc2    = sa[0] && psg[2];
assign ay8910_2_i.bc1    = s_rd && psg[2];
assign ay8910_2_i.din    = z80_2_o.dout;
assign ay8910_2_i.ioa_in = 8'hFF;
assign ay8910_2_i.iob_in = 8'hFF;
assign ay8910_2_i.ym     = 1'b1;

//--------------------------------------------------------------------------- audio: 9 channels x 0.12

logic  [3:0] mix_i;
logic signed [27:0] mix_acc;
logic signed [15:0] mix_v;

always_comb begin
    case (mix_i)
        4'd0: mix_v = ay8910_0_o.ch_val[15:0];
        4'd1: mix_v = ay8910_0_o.ch_val[31:16];
        4'd2: mix_v = ay8910_0_o.ch_val[47:32];
        4'd3: mix_v = ay8910_1_o.ch_val[15:0];
        4'd4: mix_v = ay8910_1_o.ch_val[31:16];
        4'd5: mix_v = ay8910_1_o.ch_val[47:32];
        4'd6: mix_v = ay8910_2_o.ch_val[15:0];
        4'd7: mix_v = ay8910_2_o.ch_val[31:16];
        default: mix_v = ay8910_2_o.ch_val[47:32];
    endcase
end

// gain x 1024: 0.12 = 123
wire signed [24:0] mix_p = mix_v * $signed(9'sd123);
wire signed [17:0] mix_s = mix_acc[27:10];

always_ff @(posedge clk) begin
    if (ay8910_0_o.sample) begin
        mix_i   <= 4'd0;
        mix_acc <= 28'sd0;
    end else if (mix_i != 4'd9) begin
        mix_acc <= mix_acc + {{3{mix_p[24]}}, mix_p};
        mix_i   <= mix_i + 4'd1;
    end else begin
        if (mix_s > 18'sh07FFF) audio <= 16'sh7FFF;
        else if (mix_s < 18'sh38000) audio <= 16'sh8000;
        else audio <= mix_s[15:0];
    end
    if (reset) begin
        mix_i <= 4'd9;
        audio <= 16'sd0;
    end
end

//--------------------------------------------------------------------------- video

logic [10:0] fv_a, bv_a;
logic  [6:0] spr_a;
logic  [8:0] pal_a;
logic [13:0] cd_ra, cd_wa;
logic  [7:0] cd_wd, ct_wd;
logic        cd_we, ct_we;
logic [10:0] ct_ra, ct_wa;
logic  [9:0] lb_wa, lb_ra;
logic  [7:0] lb_wd;
logic        lb_we;

wire fg_we  = m_wstb && sel_fg;
wire bg_we  = m_wstb && sel_bg;
wire spr_we = m_wstb && sel_spr;

assign hs_data_out = pr_o[0].b_q;

always_comb begin
    pr_i = '0;
    pr_i[0].a_addr = {4'd0, ma[11:0]};
    pr_i[0].a_d    = z80_0_o.dout;
    pr_i[0].a_we   = m_wstb && sel_wram;
    pr_i[0].b_addr = {4'd0, hs_address[11:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write && hs_address[15:12] == 4'hC;

    pr_i[1].a_addr = {2'd0, cd_wa};
    pr_i[1].a_d    = cd_wd;
    pr_i[1].a_we   = cd_we;
    pr_i[1].b_addr = {2'd0, cd_ra};

    pr_i[2].a_addr = {5'd0, sa[10:0]};
    pr_i[2].a_d    = z80_2_o.dout;
    pr_i[2].a_we   = s_wstb && s_ram;

    pr_i[4].a_addr = {7'd0, ma[8:0]};
    pr_i[4].a_d    = z80_0_o.dout;
    pr_i[4].a_we   = m_wstb && sel_pal;
    pr_i[4].b_addr = {7'd0, pal_a};

    pr_i[5].a_addr = {9'd0, ma[6:0]};
    pr_i[5].a_d    = z80_0_o.dout;
    pr_i[5].a_we   = spr_we;
    pr_i[5].b_addr = {9'd0, spr_a};

    pr_i[6].a_addr = {5'd0, ma[10:0]};
    pr_i[6].a_d    = z80_0_o.dout;
    pr_i[6].a_we   = fg_we;
    pr_i[6].b_addr = {5'd0, fv_a};

    pr_i[7].a_addr = {5'd0, ma[10:0]};
    pr_i[7].a_d    = z80_0_o.dout;
    pr_i[7].a_we   = bg_we;
    pr_i[7].b_addr = {5'd0, bv_a};

    pr_i[11].a_addr = {5'd0, ct_wa};
    pr_i[11].a_d    = ct_wd;
    pr_i[11].a_we   = ct_we;
    pr_i[11].b_addr = {5'd0, ct_ra};

    pr_i[12].a_addr = {6'd0, lb_wa};
    pr_i[12].a_d    = lb_wd;
    pr_i[12].a_we   = lb_we;
    pr_i[12].b_addr = {6'd0, lb_ra};
end

assign rows_req[7:1]  = 7'd0;
assign rows_addr[7:1] = '0;

solomon_video #(.LEAD(3)) video
(
    .clk(clk), .reset(reset),
    .ph(ph), .hc(hc), .vc(vc),
    .flip(flip_g ^ crt_flip),
    .base_fg(rb_fg[20:0]), .base_bg(rb_bg[20:0]), .base_spr(rb_spr[20:0]),
    .h_adj(h_adj), .v_adj(v_adj),
    .fv_a(fv_a), .fv_q(pr_o[6].b_q), .fv_wwe(fg_we), .fv_wa(ma[10:0]), .fv_wd(z80_0_o.dout),
    .bv_a(bv_a), .bv_q(pr_o[7].b_q), .bv_wwe(bg_we), .bv_wa(ma[10:0]), .bv_wd(z80_0_o.dout),
    .spr_a(spr_a), .spr_q(pr_o[5].b_q), .spr_wwe(spr_we), .spr_wa(ma[6:0]), .spr_wd(z80_0_o.dout),
    .pal_a(pal_a), .pal_q(pr_o[4].b_q),
    .cd_ra(cd_ra), .cd_q(pr_o[1].b_q), .cd_wa(cd_wa), .cd_wd(cd_wd), .cd_we(cd_we),
    .ct_ra(ct_ra), .ct_q(pr_o[11].b_q), .ct_wa(ct_wa), .ct_wd(ct_wd), .ct_we(ct_we),
    .lb_wa(lb_wa), .lb_wd(lb_wd), .lb_we(lb_we), .lb_ra(lb_ra), .lb_q(pr_o[12].b_q),
    .row_req(rows_req[0]), .row_addr(rows_addr[0]), .row_gnt(rows_gnt[0]), .row_rdy(rows_rdy[0]), .row_q(rows_q),
    .ce_pix(ce_pix), .video_r(video_r), .video_g(video_g), .video_b(video_b),
    .video_hs(video_hs), .video_vs(video_vs), .video_hblank(video_hblank), .video_vblank(video_vblank)
);

endmodule
