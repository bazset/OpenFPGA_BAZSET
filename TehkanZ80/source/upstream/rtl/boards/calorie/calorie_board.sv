//============================================================================
//
//  calorie_board.sv - Sega Calorie Kun vs Moguranian (TehkanZ80 variant 3)
//  Copyright (C) 2026 Rodimus
//  Based on MAME bombjack.cpp (Mirko Buffoni; Calorie Kun: David Haywood, Pierpaolo Prazzoli; BSD-3-Clause)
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
//  #unverified (no schematic): interrupt timing, mirrors, the sprite clip.
//  clk = 48.384 MHz (clock set 0): the 12 MHz board clock runs at 12.096 MHz, as on Bomb Jack.
//  Pixel 6.048 MHz = clk / 8 (raster as Bomb Jack: 384 x 264); sound Z80 = clk / 16 (X2 / 4); YM2149 = clk / 32
//  (X2 / 8); main CPU (Sega 317-0004, X1 4 MHz) = 125 / 1512 of clk.
//  Main map: 0000-bfff ROM, c000-cfff RAM, d000-d3ff text codes, d400-d7ff text colours, d800-d9ff sprites (32 x 4
//  bytes, mirrored), dc00-ddff palette (128 x {GGGGRRRR, ----BBBB}), de00-dfff background (bit 4 on, bits 3-0
//  picture), f000-f7ff I/O (A2-A0: 0 P1, 1 P2, 2 SYSTEM, 4 SW1 / flip write, 5 SW2), f800-ffff sound latch.
//  No NMI, no watchdog, no sprite-size latch. IRQ: a flip-flop set at vblank start and cleared by the acknowledge
//  cycle (which reads FF); #unverified pulse timing.
//  Decryption: 0000-bfff ROM reads go through pool slot sega_decrypt_0 (one clock): calorie (crypt id 4) = chip 30
//  (317-0004, opcode and data tables, 0000-7fff only); calorieb (sub-variant 1) reads its /M1 fetches of 0000-7fff from
//  the opcode image at region offset 0x10000 (chip 0 = pass-through).
//  Sound: 0000-3fff ROM (mirror 4000), 8000-87ff RAM (mirror to bfff), c000-ffff latch (read clears it); I/O 00 / 10 /
//  80 = YM2149 1 / 2 / 3; IRQ at vblank start (flip-flop as the main CPU), no NMI. Mix: 9 channels at 0.13 each.
//  RAM pool: 0 work RAM (B = hiscore), 2 sound RAM, 4 palette, 5 sprite RAM, 6 video RAM, 7 graphics slot cache,
//  12 line buffer (4 x 256).

module calorie_board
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
    output chip_pool_pkg::z80sed_i_t z80_2_i,
    input  chip_pool_pkg::z80sed_o_t z80_2_o,
    output chip_pool_pkg::ay8910_i_t ay8910_0_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_0_o,
    output chip_pool_pkg::ay8910_i_t ay8910_1_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_1_o,
    output chip_pool_pkg::ay8910_i_t ay8910_2_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_2_o,
    output chip_pool_pkg::sega_decrypt_i_t sega_decrypt_0_i,
    input  chip_pool_pkg::sega_decrypt_o_t sega_decrypt_0_o,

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
wire [23:0] rb_map  = rbase[4*24 +: 24];
wire [23:0] rb_spr  = rbase[5*24 +: 24];
wire        op_img  = sub_var == 8'd1;          // calorieb: separate /M1 opcode image
wire  [4:0] chip_id = crypt_id == 8'd4 ? 5'd30 : 5'd0;

//--------------------------------------------------------------------------- raster

logic [2:0] ph;
logic [8:0] hc, vc;

wire pix_end = ph == 3'd7;
wire vbl_on  = pix_end && hc == 9'd511 && vc == 9'd495;
wire snd_tick = pix_end && !hc[0];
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

logic [10:0] macc;
logic        m_tick;
logic  [1:0] pause_d;
wire  [11:0] msum = {1'b0, macc} + 12'd125;
wire         run  = !pause && pause_d == 2'b00;
wire         mce  = m_tick && run;
wire         sce  = snd_tick && run;
wire         ace  = ay_tick && run;

always_ff @(posedge clk) begin
    if (msum >= 12'd1512) begin
        macc   <= msum[10:0] - 11'd1512;
        m_tick <= 1'b1;
    end else begin
        macc   <= msum[10:0];
        m_tick <= 1'b0;
    end
    pause_d <= {pause_d[0], pause};
    if (reset) begin
        macc   <= 11'd0;
        m_tick <= 1'b0;
    end
end

//--------------------------------------------------------------------------- main CPU

wire [15:0] ma     = z80_0_o.a;
wire        m_mreq = !z80_0_o.mreq_n;
wire        m_rd   = !z80_0_o.rd_n;
wire        m_wr   = !z80_0_o.wr_n;
wire        m_m1   = !z80_0_o.m1_n;
wire        m_mwr  = m_mreq && m_wr;
wire        m_inta = m_m1 && !z80_0_o.iorq_n;

wire sel_rom  = ma[15:14] != 2'b11;
wire sel_wram = ma[15:12] == 4'hC;
wire sel_vram = ma[15:11] == 5'b11010;
wire sel_spr  = ma[15:9] == 7'b1101100;
wire sel_pal  = ma[15:9] == 7'b1101110;
wire sel_bgr  = ma[15:9] == 7'b1101111;
wire sel_io   = ma[15:11] == 5'b11110;
wire sel_lat  = ma[15:11] == 5'b11111;

// one write per bus cycle, at pixel phase 4 (the video reads palette / line buffer at other phases)
logic mwr_done;
wire  m_wstb = m_mwr && !mwr_done && ph == 3'd4;
always_ff @(posedge clk) begin
    if (!m_mwr) mwr_done <= 1'b0;
    else if (m_wstb) mwr_done <= 1'b1;
end

logic       irq_q, flip_g;
logic [4:0] bgreg;
logic [7:0] snd_latch;

always_ff @(posedge clk) begin
    if (m_wstb) begin
        if (sel_io && ma[2:0] == 3'd4) flip_g <= z80_0_o.dout[0];
        if (sel_bgr) bgreg <= z80_0_o.dout[4:0];
    end
    if (m_inta) irq_q <= 1'b0;
    else if (vbl_on) irq_q <= 1'b1;
    if (reset) begin
        irq_q  <= 1'b0;
        flip_g <= 1'b0;
        bgreg  <= 5'd0;
    end
end

logic [7:0] m_di;
always_comb begin
    m_di = 8'hFF;
    if (m_mreq) begin
        if (sel_rom) m_di = sega_decrypt_0_o.dout;
        else if (sel_wram) m_di = pr_o[0].a_q;
        else if (sel_vram) m_di = pr_o[6].a_q;
        else if (sel_spr) m_di = pr_o[5].a_q;
        else if (sel_pal) m_di = pr_o[4].a_q;
        else if (sel_io) begin
            case (ma[2:0])
                3'd0: m_di = in_ports[7:0];
                3'd1: m_di = in_ports[15:8];
                3'd2: m_di = in_ports[23:16];
                3'd4: m_di = in_ports[31:24];
                3'd5: m_di = in_ports[39:32];
                default: m_di = 8'hFF;
            endcase
        end
    end
end

// calorieb /M1 fetches of 0000-7fff read the opcode image (region + 0x10000)
wire [16:0] m_roff = (op_img && m_m1 && !ma[15]) ? {2'b10, ma[14:0]} : {1'b0, ma};
assign rom0_a = rb_main[16:0] + m_roff;

assign sega_decrypt_0_i.chip = chip_id;
assign sega_decrypt_0_i.op   = m_m1;
assign sega_decrypt_0_i.a    = ma;
assign sega_decrypt_0_i.din  = rom0_d;

assign z80_0_i.reset_n = !reset;
assign z80_0_i.ce      = mce;
assign z80_0_i.wait_n  = 1'b1;
assign z80_0_i.int_n   = !irq_q;
assign z80_0_i.nmi_n   = 1'b1;
assign z80_0_i.di      = m_di;

//--------------------------------------------------------------------------- sound CPU

wire [15:0] sa     = z80_2_o.a;
wire        s_mreq = !z80_2_o.mreq_n;
wire        s_rd   = !z80_2_o.rd_n;
wire        s_wr   = !z80_2_o.wr_n;
wire        s_io   = !z80_2_o.iorq_n && z80_2_o.m1_n;
wire        s_inta = !z80_2_o.iorq_n && !z80_2_o.m1_n;
wire        s_rom  = !sa[15];
wire        s_ram  = sa[15:14] == 2'b10;
wire        s_lat  = sa[15:14] == 2'b11;
wire  [2:0] psg    = {s_io &&  sa[7] && !sa[4], s_io && !sa[7] && sa[4], s_io && !sa[7] && !sa[4]};
wire        lat_rd = s_mreq && s_rd && s_lat;

logic swr_done, lat_rd_d, sirq_q;
wire  s_wstb = s_mreq && s_wr && !swr_done;
always_ff @(posedge clk) begin
    if (!(s_mreq && s_wr)) swr_done <= 1'b0;
    else swr_done <= 1'b1;
    lat_rd_d <= lat_rd;
    if (m_wstb && sel_lat) snd_latch <= z80_0_o.dout;
    else if (lat_rd_d && !lat_rd) snd_latch <= 8'd0;
    if (s_inta) sirq_q <= 1'b0;
    else if (vbl_on) sirq_q <= 1'b1;
    if (reset) begin
        snd_latch <= 8'd0;
        sirq_q    <= 1'b0;
    end
end

logic [7:0] s_di;
always_comb begin
    s_di = 8'hFF;
    if (s_mreq) begin
        if (s_rom) s_di = rom1_d;
        else if (s_ram) s_di = pr_o[2].a_q;
        else s_di = snd_latch;
    end else if (s_io) begin
        if (psg[0]) s_di = ay8910_0_o.dout;
        else if (psg[1]) s_di = ay8910_1_o.dout;
        else if (psg[2]) s_di = ay8910_2_o.dout;
    end
end

assign rom1_a = rb_snd[16:0] + {3'd0, sa[13:0]};

assign z80_2_i.reset_n = !reset;
assign z80_2_i.ce      = sce;
assign z80_2_i.wait_n  = 1'b1;
assign z80_2_i.int_n   = !sirq_q;
assign z80_2_i.nmi_n   = 1'b1;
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

//--------------------------------------------------------------------------- audio: 9 channels x 0.13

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

// gain x 1024: 0.13 = 133
wire signed [24:0] mix_p = mix_v * $signed(9'sd133);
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

logic [10:0] vram_a;
logic  [6:0] spr_a;
logic  [7:0] pal_a;
logic [12:0] sc_wa, sc_ra;
logic  [7:0] sc_wd;
logic        sc_we;
logic  [9:0] lb_wa, lb_ra;
logic  [7:0] lb_wd;
logic        lb_we;

// hiscore: c000-cfff on block 0 port B; d000-d7ff on block 6 port A while the CPUs are held (pause)
wire        hs_vram = hs_address[15:11] == 5'b11010;
wire        a6_hs   = pause;
wire [10:0] a6_addr = a6_hs ? hs_address[10:0] : ma[10:0];
wire  [7:0] a6_d    = a6_hs ? hs_data_in : z80_0_o.dout;
wire        a6_we   = a6_hs ? hs_write && hs_vram : m_wstb && sel_vram;
wire        a5_we   = m_wstb && sel_spr;

assign hs_data_out = hs_vram ? pr_o[6].a_q : pr_o[0].b_q;

always_comb begin
    pr_i = '0;
    pr_i[0].a_addr = {4'd0, ma[11:0]};
    pr_i[0].a_d    = z80_0_o.dout;
    pr_i[0].a_we   = m_wstb && sel_wram;
    pr_i[0].b_addr = {4'd0, hs_address[11:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write && hs_address[15:12] == 4'hC;

    pr_i[2].a_addr = {5'd0, sa[10:0]};
    pr_i[2].a_d    = z80_2_o.dout;
    pr_i[2].a_we   = s_wstb && s_ram;

    pr_i[4].a_addr = {8'd0, ma[7:0]};
    pr_i[4].a_d    = z80_0_o.dout;
    pr_i[4].a_we   = m_wstb && sel_pal;
    pr_i[4].b_addr = {8'd0, pal_a};

    pr_i[5].a_addr = {9'd0, ma[6:0]};
    pr_i[5].a_d    = z80_0_o.dout;
    pr_i[5].a_we   = a5_we;
    pr_i[5].b_addr = {9'd0, spr_a};

    pr_i[6].a_addr = {5'd0, a6_addr};
    pr_i[6].a_d    = a6_d;
    pr_i[6].a_we   = a6_we;
    pr_i[6].b_addr = {5'd0, vram_a};

    pr_i[7].a_addr = {3'd0, sc_wa};
    pr_i[7].a_d    = sc_wd;
    pr_i[7].a_we   = sc_we;
    pr_i[7].b_addr = {3'd0, sc_ra};

    pr_i[12].a_addr = {6'd0, lb_wa};
    pr_i[12].a_d    = lb_wd;
    pr_i[12].a_we   = lb_we;
    pr_i[12].b_addr = {6'd0, lb_ra};
end

assign rows_req[7:1]  = 7'd0;
assign rows_addr[7:1] = '0;

calorie_video #(.LEAD(3)) video
(
    .clk(clk), .reset(reset),
    .ph(ph), .hc(hc), .vc(vc),
    .flip(flip_g ^ crt_flip), .bgreg(bgreg),
    .base_fg(rb_fg[19:0]), .base_bg(rb_bg[19:0]), .base_map(rb_map[19:0]), .base_spr(rb_spr[19:0]),
    .h_adj(h_adj), .v_adj(v_adj),
    .vram_a(vram_a), .vram_q(pr_o[6].b_q), .vram_wwe(a6_we), .vram_wa(a6_addr), .vram_wd(a6_d),
    .spr_a(spr_a), .spr_q(pr_o[5].b_q), .spr_wwe(a5_we), .spr_wa(ma[6:0]), .spr_wd(z80_0_o.dout),
    .pal_a(pal_a), .pal_q(pr_o[4].b_q),
    .sc_wa(sc_wa), .sc_wd(sc_wd), .sc_we(sc_we), .sc_ra(sc_ra), .sc_q(pr_o[7].b_q),
    .lb_wa(lb_wa), .lb_wd(lb_wd), .lb_we(lb_we), .lb_ra(lb_ra), .lb_q(pr_o[12].b_q),
    .row_req(rows_req[0]), .row_addr(rows_addr[0]), .row_gnt(rows_gnt[0]), .row_rdy(rows_rdy[0]), .row_q(rows_q),
    .ce_pix(ce_pix), .video_r(video_r), .video_g(video_g), .video_b(video_b),
    .video_hs(video_hs), .video_vs(video_vs), .video_hblank(video_hblank), .video_vblank(video_vblank)
);

endmodule
