//============================================================================
//
//  pbaction_board.sv - Tehkan Pinball Action (TehkanZ80 variant 7: pbaction, pbaction2-4, pbactiont, pbactiont2)
//  Copyright (C) 2026 Rodimus
//  Based on MAME pbaction.cpp (Nicola Salmoria; BSD-3-Clause)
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
//  #unverified (no logic schematic): clocks, raster, interrupt timing.
//  clk = 48.384 MHz (clock set 0): 12 MHz board clock at 12.096, pixel 6.048 MHz = clk / 8, raster as
//  Bomb Jack (384 x 264); main Z80 4 MHz (4 MHz xtal) = 125 / 1512 of clk; sound Z80 + CTC 3.024 MHz = clk / 16;
//  3x AY-3-8910 1.512 MHz = clk / 32.
//  Main map: 0000-bfff ROM (reads past the set's main ROM give 00), c000-cfff RAM, d000-d3ff fg video, d400-d7ff fg
//  colour, d800-dbff bg video, dc00-dfff bg colour, e000-e07f sprites, e400-e5ff palette; reads e600 P1, e601 P2,
//  e602 SYSTEM, e604 DSW1, e605 DSW2 (e603 / e606 / e607 read 00); writes e600 NMI enable (bit 0), e604 flip (bit 0),
//  e606 scroll, e800 sound latch. Main NMI: a flip-flop set at vblank start while enabled, cleared by an enable write
//  of 0. Unmapped main reads 00.
//  Decryption (crypt id 3 = 315-5128: pbaction3 / 4; 6 = pbaction2): every 0000-bfff ROM read goes through pool slot
//  sega_decrypt_0 chip 29 (op = M1); pbaction2 swaps ROM D3 / D1 before it. ROM data = 2 clocks after the address.
//  pbaction2 protection (board logic, inferred from its code, #unverified): the work RAM ignores writes from reset
//  until the first main CPU I/O write to port a8. Its reset path (1540-1555, then ab76) writes 0 to c000, then ~(c000)
//  to c000 and compares the read-back, before any stack use; equal (RAM) = ret with SP = d000 (garbage), different =
//  out (a8) 11 / ff, then the normal start-up (stack, RAM clears).
//  Sound: 0000-1fff ROM, 4000-47ff RAM, 8000 latch read; I/O 00-03 CTC, 10 / 11, 20 / 21, 30 / 31 AY 1-3 address /
//  data (12 / 13 and the set 1 program's ffff write: nothing). IRQ = CTC (IM 2 daisy, CTC on top); the main e800
//  write strobes CTC TRG0 (low pulse).
//  pbactiont (sub-variant 2) display board: Z80 + CTC on the main CPU's 4 MHz (CE 6 clocks after the main CE; its ROM is
//  read through rom0 in the 3 clocks before it), 0000-3fff ROM, 4000-47ff RAM, 8000-8007 74HCT259 (D0; Q0 = serial
//  data, Q1 rising = shift), 8008 column strobe, 8010 main latch read, 8018 write (no receiver); I/O 00-03 CTC. Main
//  I/O port 00 write = latch + CTC TRG1 low pulse; read 00. The display (3 x 7 digits) has no output on MiSTer.
//  Mix: 9 AY channels x 0.25, saturated.
//  RAM pool: 0 work RAM (B = hiscore), 1 sprite band rows, 2 sound RAM, 3 display board RAM, 4 palette, 5 sprites,
//  6 fg video, 7 bg video, 8 tile band rows, 9 tile colours / sprite descriptors, 12 composed lines (4 x 256).

module pbaction_board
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
    output chip_pool_pkg::z80ctc_i_t z80ctc_0_i,
    input  chip_pool_pkg::z80ctc_o_t z80ctc_0_o,
    output chip_pool_pkg::z80ctc_i_t z80ctc_1_i,
    input  chip_pool_pkg::z80ctc_o_t z80ctc_1_o,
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
wire [23:0] rb_disp = rbase[2*24 +: 24];
wire [23:0] rb_fg   = rbase[3*24 +: 24];
wire [23:0] rb_bg   = rbase[4*24 +: 24];
wire [23:0] rb_spr  = rbase[5*24 +: 24];

wire        has_disp = sub_var == 8'd2;
wire        prot     = crypt_id == 8'd6;

//--------------------------------------------------------------------------- raster (6.048 MHz, 384 x 264: unverified)

logic [2:0] ph;
logic [8:0] hc, vc;

wire pix_end  = ph == 3'd7;
wire line_end = pix_end && hc == 9'd511;
wire vbl_on   = line_end && vc == 9'd495;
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
logic  [5:0] md;
logic  [1:0] pause_d;
wire  [11:0] msum = {1'b0, macc} + 12'd125;
wire         run  = !pause && pause_d == 2'b00;
wire         mce  = m_tick && run;
wire         xce  = md[5] && run;
wire         sce  = snd_tick && run;
wire         ace  = ay_tick && run;
// rom0 carries the display board CPU's address in the 3 clocks before its CE
wire         xwin = has_disp && (md[2] || md[3] || md[4]);

always_ff @(posedge clk) begin
    if (msum >= 12'd1512) begin
        macc   <= msum[10:0] - 11'd1512;
        m_tick <= 1'b1;
    end else begin
        macc   <= msum[10:0];
        m_tick <= 1'b0;
    end
    md      <= {md[4:0], m_tick};
    pause_d <= {pause_d[0], pause};
    if (reset) begin
        macc   <= 11'd0;
        m_tick <= 1'b0;
        md     <= 6'd0;
    end
end

//--------------------------------------------------------------------------- main CPU

wire [15:0] ma     = z80_0_o.a;
wire        m_mreq = !z80_0_o.mreq_n;
wire        m_wr   = !z80_0_o.wr_n;
wire        m_m1   = !z80_0_o.m1_n;
wire        m_io   = !z80_0_o.iorq_n && z80_0_o.m1_n;
wire        m_mwr  = m_mreq && m_wr;

wire sel_rom  = ma[15:14] != 2'b11;
wire sel_wram = ma[15:12] == 4'hC;
wire sel_fg   = ma[15:11] == 5'b11010;
wire sel_bg   = ma[15:11] == 5'b11011;
wire sel_spr  = ma[15:7] == 9'b1110_0000_0;
wire sel_pal  = ma[15:9] == 7'b1110_010;
wire sel_io   = ma[15:3] == 13'h1CC0;           // e600-e607
wire sel_lat  = ma == 16'hE800;

// reads past the set's main ROM (packed store: the sound ROM follows it) give 00
wire [16:0] main_len = rb_snd[16:0] - rb_main[16:0];
wire        rom_in   = {1'b0, ma} < main_len;

// one write per bus cycle; palette writes stay off the display's read clocks (ph 1-2), video RAM writes wait while
// the scanner reads the same address (cpu_hold)
logic mwr_done, cpu_hold;
wire  m_wstb = m_mwr && !mwr_done && !cpu_hold && !(sel_pal && (ph == 3'd1 || ph == 3'd2));
always_ff @(posedge clk) begin
    if (!m_mwr) mwr_done <= 1'b0;
    else if (m_wstb) mwr_done <= 1'b1;
end

logic iow_done;
wire  m_iowstb = m_io && m_wr && !iow_done;
always_ff @(posedge clk) iow_done <= m_io && m_wr;

logic       nmi_en, nmi_q, flip_g, wram_en;
logic [7:0] snd_latch, scroll, disp_latch;
logic [4:0] strg_cnt, xtrg_cnt;

always_ff @(posedge clk) begin
    if (m_wstb) begin
        if (sel_io && ma[2:0] == 3'd0) nmi_en <= z80_0_o.dout[0];
        if (sel_io && ma[2:0] == 3'd4) flip_g <= z80_0_o.dout[0];
        if (sel_io && ma[2:0] == 3'd6) scroll <= z80_0_o.dout;
        if (sel_lat) snd_latch <= z80_0_o.dout;
    end
    if (m_wstb && sel_io && ma[2:0] == 3'd0 && !z80_0_o.dout[0]) nmi_q <= 1'b0;
    else if (vbl_on && nmi_en) nmi_q <= 1'b1;
    if (m_wstb && sel_lat) strg_cnt <= 5'd16;
    else if (strg_cnt != 5'd0) strg_cnt <= strg_cnt - 5'd1;
    if (m_iowstb && has_disp && ma[7:0] == 8'h00) begin
        disp_latch <= z80_0_o.dout;
        xtrg_cnt   <= 5'd16;
    end else if (xtrg_cnt != 5'd0) xtrg_cnt <= xtrg_cnt - 5'd1;
    if (m_iowstb && ma[7:0] == 8'hA8) wram_en <= 1'b1;
    if (reset) begin
        nmi_en     <= 1'b0;
        nmi_q      <= 1'b0;
        flip_g     <= 1'b0;
        scroll     <= 8'd0;
        snd_latch  <= 8'd0;
        disp_latch <= 8'd0;
        strg_cnt   <= 5'd0;
        xtrg_cnt   <= 5'd0;
        wram_en    <= !prot;
    end
end

logic [7:0] m_di;
always_comb begin
    m_di = 8'hFF;                               // no main interrupt acknowledge (no IRQ)
    if (m_mreq) begin
        m_di = 8'h00;
        if (sel_rom) m_di = rom_in ? sega_decrypt_0_o.dout : 8'h00;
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
                3'd4: m_di = in_ports[31:24];
                3'd5: m_di = in_ports[39:32];
                default: m_di = 8'h00;
            endcase
        end
    end else if (m_io) m_di = 8'h00;
end

// pbaction2: ROM D3 <-> D1 before the 315-5128
wire [7:0] rom_sw = prot ? {rom0_d[7:4], rom0_d[1], rom0_d[2], rom0_d[3], rom0_d[0]} : rom0_d;

assign sega_decrypt_0_i.chip = (crypt_id == 8'd3 || prot) ? 5'd29 : 5'd0;
assign sega_decrypt_0_i.op   = m_m1;
assign sega_decrypt_0_i.a    = ma;
assign sega_decrypt_0_i.din  = rom_sw;

assign z80_0_i.reset_n = !reset;
assign z80_0_i.ce      = mce;
assign z80_0_i.wait_n  = 1'b1;
assign z80_0_i.int_n   = 1'b1;
assign z80_0_i.nmi_n   = !nmi_q;
assign z80_0_i.di      = m_di;

//--------------------------------------------------------------------------- sound CPU

wire [15:0] sa     = z80_2_o.a;
wire        s_mreq = !z80_2_o.mreq_n;
wire        s_wr   = !z80_2_o.wr_n;
wire        s_io   = !z80_2_o.iorq_n && z80_2_o.m1_n;
wire        s_ack  = !z80_2_o.iorq_n && !z80_2_o.m1_n;
wire        s_rom  = sa[15:13] == 3'b000;
wire        s_ram  = sa[15:11] == 5'b01000;
wire        s_lat  = sa == 16'h8000;
wire        s_ctc  = s_io && sa[7:2] == 6'd0;
wire  [2:0] psg    = {s_io && sa[7:1] == 7'h18, s_io && sa[7:1] == 7'h10, s_io && sa[7:1] == 7'h08};

logic swr_done, siow_done, s_inta, s_reti;
wire  s_wstb   = s_mreq && s_wr && !swr_done;
wire  s_iowstb = s_io && s_wr && !siow_done;
always_ff @(posedge clk) begin
    swr_done  <= s_mreq && s_wr;
    siow_done <= s_io && s_wr;
end

logic [7:0] s_di;
always_comb begin
    s_di = 8'hFF;
    if (s_mreq) begin
        s_di = 8'h00;
        if (s_rom) s_di = rom1_d;
        else if (s_ram) s_di = pr_o[2].a_q;
        else if (s_lat) s_di = snd_latch;
    end else if (s_ack) begin
        if (z80ctc_0_o.ack_oe) s_di = z80ctc_0_o.ack_vector;
    end else if (s_ctc) s_di = z80ctc_0_o.dout;
    else if (s_io) s_di = 8'h00;
end

pbaction_snoop s_snoop
(
    .clk(clk), .reset(reset), .m1_n(z80_2_o.m1_n), .mreq_n(z80_2_o.mreq_n), .iorq_n(z80_2_o.iorq_n),
    .rd_n(z80_2_o.rd_n), .di(s_di), .inta(s_inta), .reti(s_reti)
);

assign rom1_a = rb_snd[16:0] + {4'd0, sa[12:0]};

assign z80_2_i.reset_n = !reset;
assign z80_2_i.ce      = sce;
assign z80_2_i.wait_n  = 1'b1;
assign z80_2_i.int_n   = z80ctc_0_o.int_n;
assign z80_2_i.nmi_n   = 1'b1;
assign z80_2_i.di      = s_di;

assign z80ctc_0_i.reset_n = !reset;
assign z80ctc_0_i.ce      = sce;
assign z80ctc_0_i.wr_stb  = s_iowstb && s_ctc;
assign z80ctc_0_i.wsel    = sa[1:0];
assign z80ctc_0_i.wdata   = z80_2_o.dout;
assign z80ctc_0_i.rsel    = sa[1:0];
assign z80ctc_0_i.trg     = {3'b000, strg_cnt == 5'd0};
assign z80ctc_0_i.trg_en  = run;
assign z80ctc_0_i.inta    = s_inta;
assign z80ctc_0_i.reti    = s_reti;
assign z80ctc_0_i.iei_n   = 1'b0;               // top of the chain

assign ay8910_0_i.rst    = reset;
assign ay8910_0_i.ce     = ace;
assign ay8910_0_i.sel    = 1'b1;
assign ay8910_0_i.bdir   = s_wr && psg[0];
assign ay8910_0_i.bc2    = sa[0] && psg[0];
assign ay8910_0_i.bc1    = 1'b0;
assign ay8910_0_i.din    = z80_2_o.dout;
assign ay8910_0_i.ioa_in = 8'hFF;
assign ay8910_0_i.iob_in = 8'hFF;
assign ay8910_0_i.ym     = 1'b0;

assign ay8910_1_i.rst    = reset;
assign ay8910_1_i.ce     = ace;
assign ay8910_1_i.sel    = 1'b1;
assign ay8910_1_i.bdir   = s_wr && psg[1];
assign ay8910_1_i.bc2    = sa[0] && psg[1];
assign ay8910_1_i.bc1    = 1'b0;
assign ay8910_1_i.din    = z80_2_o.dout;
assign ay8910_1_i.ioa_in = 8'hFF;
assign ay8910_1_i.iob_in = 8'hFF;
assign ay8910_1_i.ym     = 1'b0;

assign ay8910_2_i.rst    = reset;
assign ay8910_2_i.ce     = ace;
assign ay8910_2_i.sel    = 1'b1;
assign ay8910_2_i.bdir   = s_wr && psg[2];
assign ay8910_2_i.bc2    = sa[0] && psg[2];
assign ay8910_2_i.bc1    = 1'b0;
assign ay8910_2_i.din    = z80_2_o.dout;
assign ay8910_2_i.ioa_in = 8'hFF;
assign ay8910_2_i.iob_in = 8'hFF;
assign ay8910_2_i.ym     = 1'b0;

//--------------------------------------------------------------------------- display board CPU (pbactiont)

wire [15:0] xa     = z80_1_o.a;
wire        x_mreq = !z80_1_o.mreq_n;
wire        x_wr   = !z80_1_o.wr_n;
wire        x_io   = !z80_1_o.iorq_n && z80_1_o.m1_n;
wire        x_ack  = !z80_1_o.iorq_n && !z80_1_o.m1_n;
wire        x_rom  = xa[15:14] == 2'b00;
wire        x_ram  = xa[15:11] == 5'b01000;
wire        x_out  = xa[15:3] == 13'h1000;      // 8000-8007 74HCT259
wire        x_col  = xa == 16'h8008;
wire        x_lat  = xa == 16'h8010;
wire        x_ctc  = x_io && xa[7:2] == 6'd0;
wire        x_rst  = reset || !has_disp;

logic xwr_done, xiow_done, x_inta, x_reti;
wire  x_wstb   = x_mreq && x_wr && !xwr_done;
wire  x_iowstb = x_io && x_wr && !xiow_done;
always_ff @(posedge clk) begin
    xwr_done  <= x_mreq && x_wr;
    xiow_done <= x_io && x_wr;
end

logic [7:0] x_di;
always_comb begin
    x_di = 8'hFF;
    if (x_mreq) begin
        x_di = 8'h00;
        if (x_rom) x_di = rom0_d;
        else if (x_ram) x_di = pr_o[3].a_q;
        else if (x_lat) x_di = disp_latch;
    end else if (x_ack) begin
        if (z80ctc_1_o.ack_oe) x_di = z80ctc_1_o.ack_vector;
    end else if (x_ctc) x_di = z80ctc_1_o.dout;
    else if (x_io) x_di = 8'h00;
end

pbaction_snoop x_snoop
(
    .clk(clk), .reset(x_rst), .m1_n(z80_1_o.m1_n), .mreq_n(z80_1_o.mreq_n), .iorq_n(z80_1_o.iorq_n),
    .rd_n(z80_1_o.rd_n), .di(x_di), .inta(x_inta), .reti(x_reti)
);

// 74HCT259 Q0 (serial data) / Q1 (shift clock) into the display's 24-bit shift chain; a column strobe write latches
// the chain into the struck columns (digits ~chain[7:0] / [15:8] / [23:16] of the three displays), 0 clears it
logic [1:0]  q259;
logic [23:0] chain;
logic [7:0]  dig_a [7];
logic [7:0]  dig_b [7];
logic [7:0]  dig_c [7];

always_ff @(posedge clk) begin
    if (x_wstb && x_out && xa[2:1] == 2'b00) begin
        q259[xa[0]] <= z80_1_o.dout[0];
        if (xa[0] && z80_1_o.dout[0] && !q259[1]) chain <= {chain[22:0], q259[0]};
    end
    if (x_wstb && x_col) begin
        if (z80_1_o.dout == 8'd0) chain <= 24'd0;
        for (int k = 0; k < 7; k = k + 1)
            if (z80_1_o.dout[6 - k]) begin
                dig_a[k] <= ~chain[7:0];
                dig_b[k] <= ~chain[15:8];
                dig_c[k] <= ~chain[23:16];
            end
    end
    if (x_rst) begin
        q259  <= 2'b00;
        chain <= 24'd0;
    end
end

assign z80_1_i.reset_n = !x_rst;
assign z80_1_i.ce      = xce;
assign z80_1_i.wait_n  = 1'b1;
assign z80_1_i.int_n   = z80ctc_1_o.int_n;
assign z80_1_i.nmi_n   = 1'b1;
assign z80_1_i.di      = x_di;

assign z80ctc_1_i.reset_n = !x_rst;
assign z80ctc_1_i.ce      = xce;
assign z80ctc_1_i.wr_stb  = x_iowstb && x_ctc;
assign z80ctc_1_i.wsel    = xa[1:0];
assign z80ctc_1_i.wdata   = z80_1_o.dout;
assign z80ctc_1_i.rsel    = xa[1:0];
assign z80ctc_1_i.trg     = {2'b00, xtrg_cnt == 5'd0, 1'b0};
assign z80ctc_1_i.trg_en  = run;
assign z80ctc_1_i.inta    = x_inta;
assign z80ctc_1_i.reti    = x_reti;
assign z80ctc_1_i.iei_n   = 1'b0;               // top of the chain

assign rom0_a = xwin ? rb_disp[16:0] + {3'd0, xa[13:0]} : rb_main[16:0] + {1'b0, ma};

//--------------------------------------------------------------------------- audio: 9 channels x 0.25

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

// gain x 1024: 0.25 = 256
wire signed [25:0] mix_p = mix_v * $signed(10'sd256);
wire signed [17:0] mix_s = mix_acc[27:10];

always_ff @(posedge clk) begin
    if (ay8910_0_o.sample) begin
        mix_i   <= 4'd0;
        mix_acc <= 28'sd0;
    end else if (mix_i != 4'd9) begin
        mix_acc <= mix_acc + {{2{mix_p[25]}}, mix_p};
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

//--------------------------------------------------------------------------- video, RAM pool

ram_pool_pkg::pram_i_t [15:0] vpr;

wire fg_we  = m_wstb && sel_fg;
wire bg_we  = m_wstb && sel_bg;
wire spr_we = m_wstb && sel_spr;
// the scanner's port-B reads: the hold uses the request, not the strobe
wire fg_rq  = m_mwr && !mwr_done && sel_fg;
wire bg_rq  = m_mwr && !mwr_done && sel_bg;
wire spr_rq = m_mwr && !mwr_done && sel_spr;

assign hs_data_out = pr_o[0].b_q;

always_comb begin
    pr_i = vpr;
    pr_i[0].a_addr = {4'd0, ma[11:0]};
    pr_i[0].a_d    = z80_0_o.dout;
    pr_i[0].a_we   = m_wstb && sel_wram && wram_en;
    pr_i[0].b_addr = {4'd0, hs_address[11:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write && hs_address[15:12] == 4'hC;

    pr_i[2].a_addr = {5'd0, sa[10:0]};
    pr_i[2].a_d    = z80_2_o.dout;
    pr_i[2].a_we   = s_wstb && s_ram;

    pr_i[3].a_addr = {5'd0, xa[10:0]};
    pr_i[3].a_d    = z80_1_o.dout;
    pr_i[3].a_we   = x_wstb && x_ram;

    pr_i[4].a_addr = {7'd0, ma[8:0]};
    pr_i[4].a_d    = z80_0_o.dout;
    pr_i[4].a_we   = m_wstb && sel_pal;

    pr_i[5].a_addr = {9'd0, ma[6:0]};
    pr_i[5].a_d    = z80_0_o.dout;
    pr_i[5].a_we   = spr_we;

    pr_i[6].a_addr = {5'd0, ma[10:0]};
    pr_i[6].a_d    = z80_0_o.dout;
    pr_i[6].a_we   = fg_we;

    pr_i[7].a_addr = {5'd0, ma[10:0]};
    pr_i[7].a_d    = z80_0_o.dout;
    pr_i[7].a_we   = bg_we;
end

assign rows_req[7:1]  = 7'd0;
assign rows_addr[7:1] = '0;

pbaction_video #(.LEAD(3), .LOOK(24)) video
(
    .clk(clk), .reset(reset),
    .ph(ph), .hc(hc), .vc(vc),
    .gflip(flip_g), .crt_flip(crt_flip), .scroll(scroll),
    .base_fg(rb_fg[20:0]), .base_bg(rb_bg[20:0]), .base_spr(rb_spr[20:0]),
    .h_adj(h_adj), .v_adj(v_adj),
    .cpu_hold(cpu_hold), .fg_we(fg_rq), .bg_we(bg_rq), .spr_we(spr_rq), .cpu_a(ma[10:0]),
    .vpr(vpr), .pr_o(pr_o),
    .row_req(rows_req[0]), .row_addr(rows_addr[0]), .row_gnt(rows_gnt[0]), .row_rdy(rows_rdy[0]), .row_q(rows_q),
    .ce_pix(ce_pix), .video_r(video_r), .video_g(video_g), .video_b(video_b),
    .video_hs(video_hs), .video_vs(video_vs), .video_hblank(video_hblank), .video_vblank(video_vblank)
);

//--------------------------------------------------------------------------- simulation-only traces
`ifdef VERILATOR
// +pbtrace=N: the first N main CPU opcode fetches (address, byte the CPU takes) and every main CPU memory / I/O write
// among them (RAM writes with the pbaction2 write gate). +pbdig: the display board's digits after each column strobe.
// +pbhs: frames with main CPU writes to the hiscore.dat areas (c093-c0e3, c12f-c155), one line per frame.
int   tr_n = 0, tr_max = 0, dig_on = 0, hs_on = 0, hs_fr = 0, hs_last = -1;
initial begin
    if (!$value$plusargs("pbtrace=%d", tr_max)) tr_max = 0;
    dig_on = $test$plusargs("pbdig");
    hs_on  = $test$plusargs("pbhs");
end
always_ff @(posedge clk) begin
    if (vbl_on) hs_fr <= hs_fr + 1;
    if (hs_on != 0 && m_wstb && sel_wram && wram_en && hs_last != hs_fr &&
        ((ma >= 16'hC093 && ma <= 16'hC0E3) || (ma >= 16'hC12F && ma <= 16'hC155))) begin
        hs_last <= hs_fr;
        $display("PBHS f=%0d %04x %02x", hs_fr, ma, z80_0_o.dout);
    end
    if (tr_n < tr_max && mce && m_m1 && m_mreq && !z80_0_o.rd_n) begin
        tr_n <= tr_n + 1;
        $display("PBTR %04x %02x", ma, m_di);
    end
    if (tr_n < tr_max && m_wstb) $display("PBWR %04x %02x%s", ma, z80_0_o.dout, sel_wram && !wram_en ? " (gated)" : "");
    if (tr_n < tr_max && m_iowstb) $display("PBIO %02x %02x", ma[7:0], z80_0_o.dout);
    if (dig_on != 0 && x_wstb && x_col && z80_1_o.dout != 8'd0)
        $display("PBDIG col %02x chain %06x", z80_1_o.dout, chain);
end
`endif

endmodule
