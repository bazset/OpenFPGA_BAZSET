//============================================================================
//
//  tecmo_board.sv - Tecmo 6002 / 6217 boards: Rygar, Gemini Wing, Silk Worm, Back Fire (TehkanZ80 variant 6)
//  Copyright (C) 2026 Rodimus
//  Based on MAME tecmo.cpp (Nicola Salmoria; BSD-3-Clause)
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
//  PCB 6002-A (rygar) / 6217A.
//  Sub-variants (tools/gen_mra.py): 0 rygar (all 5 sets), 1 gemini / geminij / backfirt / silkwormg, 2 geminib,
//  3 silkworm, 4 silkwormj, 5 silkwormp / silkwormb / silkwormb2, 6 backfirtb.
//  clk = 48.000 MHz (clock set 1; geminib: set 0 = 48.384 MHz). Pixel 6 MHz = clk / 8 (384 x 264, 59.18 Hz); main Z80
//  6 MHz = clk / 8 (rygar) or 8 MHz = clk / 6 (6217 boards; geminib: its own 8 MHz crystal = 125 / 756 of 48.384);
//  sound Z80 and YM3526 / YM3812 4 MHz = clk / 12; MSM5205 400 kHz (rygar) / 384 kHz with /48: a sample every 5760 /
//  6000 clocks.
//  Main map: 0000-bfff ROM (on chip), f000-f7ff 2K bank window (ROM + 0x10000 + 0x800 x (f808 >> 3), DDR3 through rows
//  client 1, the CPU waits while a row is fetched), f800-f80f I/O. rygar / gemini: c000-cfff RAM, d000-d7ff tx,
//  d800-dbff fg, dc00-dfff bg, e000 / e800 sprites + palette (rygar) or palette + sprites (gemini); silkworm: c000 bg,
//  c400 fg, c800-cfff tx, d000-dfff RAM, e000 sprites, e800 palette. Reads f800 / f801 / f802 / f803 / f804 / f805 /
//  f80f / f80e = JOY1 / BUTTONS1 / JOY2 / BUTTONS2 / SYS_0 / SYS_1 / SYS_2 / SYS_3, f806-f809 = DSW A / B low / high
//  nibbles; writes f800-f802 fg scroll x lo / hi / y, f803-f805 bg scroll, f806 sound latch, f807 flip, f808 bank,
//  f80b watchdog (not built, #unverified). IRQ at vblank start, held to INTA.
//  Sound: rygar 0000-3fff ROM, 4000-47ff RAM, 8000-8001 YM3526, c000 latch read / ADPCM start, d000 ADPCM end, e000
//  ADPCM volume, f000 latch acknowledge; 6217: 0000-7fff ROM, 8000-87ff RAM, a000-a001 YM3812, c000 / c400 / c800 /
//  cc00 as rygar's c000-f000 (geminib, silkwormp / b / b2, backfirtb: no MSM5205); silkwormj and the MSM-less sets
//  except geminib: 2000-207f RAM. NMI = latch data pending (until the acknowledge write); IRQ = YM.
//  ADPCM: start = data << 8, 2 nibbles a byte (high first), stops after the byte whose
//  address high byte = end and low byte = ff; samples from DDR3 through the byte port.
//  Mix: rygar YM x 1.0 + MSM x 0.5 x volume / 15; 6217 YM x 0.33 + MSM x 0.5 x volume / 15.
//  RAM pool: 0 work RAM (B = hiscore), 1 row cache data, 2 sound RAM (+ 2000-207f at 0x800), 3 cache tags (drawer),
//  4 palette, 5 sprites, 6 tx (A = CPU, or hiscore while paused), 7 fg, 8 bg, 9 / 10 draw lists, 11 cache tags
//  (scanner), 12 / 13 composed lines, 14 composition state, 15 cache way to replace.

module tecmo_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    output logic        ce_pix,

    input  logic [63:0] in_ports,
    input  logic  [7:0] sub_var,
    input  logic [287:0] rbase,

    output chip_pool_pkg::z80sed_i_t z80_0_i,
    input  chip_pool_pkg::z80sed_o_t z80_0_o,
    output chip_pool_pkg::z80sed_i_t z80_2_i,
    input  chip_pool_pkg::z80sed_o_t z80_2_o,
    output chip_pool_pkg::ym3526_i_t ym3526_0_i,
    input  chip_pool_pkg::ym3526_o_t ym3526_0_o,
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

    output ram_pool_pkg::pram_i_t [15:0] pr_i,
    input  ram_pool_pkg::pram_o_t [15:0] pr_o
);

//--------------------------------------------------------------------------- sub-variant

wire       sv_ryg  = sub_var == 8'd0;
wire       sv_silk = sub_var == 8'd3 || sub_var == 8'd4 || sub_var == 8'd5;
wire       sv_gemb = sub_var == 8'd2;
wire [1:0] vt      = sv_ryg ? 2'd0 : sv_silk ? 2'd1 : 2'd2;       // video layout: 0 rygar, 1 silkworm, 2 gemini
wire       has_msm = sub_var == 8'd0 || sub_var == 8'd1 || sub_var == 8'd3 || sub_var == 8'd4;
wire       ram2k   = sub_var == 8'd4 || sub_var == 8'd5 || sub_var == 8'd6;   // sound 2000-207f RAM
wire       sys3p   = sub_var == 8'd5;                               // port 5 = SYS_3, DSWs at ports 6 / 7

//--------------------------------------------------------------------------- ROM regions (game-ID block)

wire [23:0] rb_main = rbase[0*24 +: 24];
wire [23:0] rb_snd  = rbase[1*24 +: 24];
wire [23:0] rb_bank = rbase[2*24 +: 24];
wire [23:0] rb_tx   = rbase[3*24 +: 24];
wire [23:0] rb_fg   = rbase[4*24 +: 24];
wire [23:0] rb_bg   = rbase[5*24 +: 24];
wire [23:0] rb_spr  = rbase[6*24 +: 24];
wire [23:0] rb_adp  = rbase[7*24 +: 24];

// cache row numbers: (index-0 byte address - 0x80000) >> 3
wire [23:0] ro_tx  = rb_tx  - 24'h080000;
wire [23:0] ro_fg  = rb_fg  - 24'h080000;
wire [23:0] ro_bg  = rb_bg  - 24'h080000;
wire [23:0] ro_spr = rb_spr - 24'h080000;

//--------------------------------------------------------------------------- raster (6 MHz, 384 x 264)

logic [2:0] ph;
logic [8:0] hc, vc;

wire pix_end  = ph == 3'd7;
wire line_end = pix_end && hc == 9'd511;
wire vbl_on   = line_end && vc == 9'd495;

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

logic [9:0] macc;
logic [3:0] sdiv;
logic [12:0] vdiv;
logic       m_tick, s_tick, v_tick;
logic [1:0] pause_d;
wire  [9:0] m_n    = sv_gemb ? 10'd125 : 10'd1;
wire  [9:0] m_d    = sv_gemb ? 10'd756 : sv_ryg ? 10'd8 : 10'd6;
wire [10:0] msum   = {1'b0, macc} + {1'b0, m_n};
wire [12:0] v_per  = sv_ryg ? 13'd5759 : 13'd5999;
wire        run    = !pause && pause_d == 2'b00;
wire        mce    = m_tick && run;
wire        sce    = s_tick && run;
wire        vce    = v_tick && run;

always_ff @(posedge clk) begin
    if (msum >= {1'b0, m_d}) begin
        macc   <= msum[9:0] - m_d;
        m_tick <= 1'b1;
    end else begin
        macc   <= msum[9:0];
        m_tick <= 1'b0;
    end
    s_tick <= sdiv == 4'd11;
    sdiv   <= sdiv == 4'd11 ? 4'd0 : sdiv + 4'd1;
    if (run) begin
        v_tick <= vdiv == v_per;
        vdiv   <= vdiv == v_per ? 13'd0 : vdiv + 13'd1;
    end else v_tick <= 1'b0;
    pause_d <= {pause_d[0], pause};
    if (reset) begin
        macc   <= 10'd0;
        m_tick <= 1'b0;
        sdiv   <= 4'd0;
        s_tick <= 1'b0;
        vdiv   <= 13'd0;
        v_tick <= 1'b0;
    end
end

//--------------------------------------------------------------------------- main CPU

wire [15:0] ma     = z80_0_o.a;
wire        m_mreq = !z80_0_o.mreq_n;
wire        m_rd   = !z80_0_o.rd_n;
wire        m_wr   = !z80_0_o.wr_n;
wire        m_mwr  = m_mreq && m_wr;
wire        m_inta = !z80_0_o.iorq_n && !z80_0_o.m1_n;

wire sel_rom  = ma[15:14] != 2'b11;
wire sel_wram = sv_silk ? ma[15:12] == 4'hD : ma[15:12] == 4'hC;
wire sel_tx   = sv_silk ? ma[15:11] == 5'b11001 : ma[15:11] == 5'b11010;
wire sel_fg   = sv_silk ? ma[15:10] == 6'b110001 : ma[15:10] == 6'b110110;
wire sel_bg   = sv_silk ? ma[15:10] == 6'b110000 : ma[15:10] == 6'b110111;
wire sel_e0   = ma[15:11] == 5'b11100;
wire sel_e8   = ma[15:11] == 5'b11101;
wire sel_spr  = vt == 2'd2 ? sel_e8 : sel_e0;
wire sel_pal  = vt == 2'd2 ? sel_e0 : sel_e8;
wire sel_bank = ma[15:11] == 5'b11110;
wire sel_io   = ma[15:4] == 12'hF80;

// write strobe: once per bus cycle, held while a video read of the same address is under way (tecmo_video cpu_hold)
logic mwr_done;
logic cpu_hold;
wire  m_want = m_mwr && !mwr_done && run;
wire  m_wstb = m_want && !cpu_hold;
always_ff @(posedge clk) begin
    if (!m_mwr) mwr_done <= 1'b0;
    else if (m_wstb) mwr_done <= 1'b1;
end

logic       irq_q, gflip;
logic [7:0] fsx_l, fsx_h, fsy, bsx_l, bsx_h, bsy, snd_latch;
logic [4:0] bank;
logic       latch_pend;
logic       s_ack;

always_ff @(posedge clk) begin
    if (m_wstb && sel_io) begin
        case (ma[3:0])
            4'h0: fsx_l <= z80_0_o.dout;
            4'h1: fsx_h <= z80_0_o.dout;
            4'h2: fsy   <= z80_0_o.dout;
            4'h3: bsx_l <= z80_0_o.dout;
            4'h4: bsx_h <= z80_0_o.dout;
            4'h5: bsy   <= z80_0_o.dout;
            4'h6: snd_latch <= z80_0_o.dout;
            4'h7: gflip <= z80_0_o.dout[0];
            4'h8: bank  <= z80_0_o.dout[7:3];
            default: ;
        endcase
    end
    if (m_wstb && sel_io && ma[3:0] == 4'h6) latch_pend <= 1'b1;
    else if (s_ack) latch_pend <= 1'b0;
    if (m_inta) irq_q <= 1'b0;
    else if (vbl_on) irq_q <= 1'b1;
    if (reset) begin
        irq_q      <= 1'b0;
        gflip      <= 1'b0;
        fsx_l      <= 8'd0;
        fsx_h      <= 8'd0;
        fsy        <= 8'd0;
        bsx_l      <= 8'd0;
        bsx_h      <= 8'd0;
        bsy        <= 8'd0;
        snd_latch  <= 8'd0;
        bank       <= 5'd0;
        latch_pend <= 1'b0;
    end
end

// inputs (port bytes in MRA order: JOY1, BUTTONS1, JOY2, BUTTONS2, the set's SYS port(s), DSWA, DSWB)
wire [7:0] p0 = in_ports[7:0],   p1 = in_ports[15:8],  p2 = in_ports[23:16], p3 = in_ports[31:24];
wire [7:0] p4 = in_ports[39:32], p5 = in_ports[47:40], p6 = in_ports[55:48], p7 = in_ports[63:56];
wire [7:0] dswa = sys3p ? p6 : p5;
wire [7:0] dswb = sys3p ? p7 : p6;
wire [7:0] sys0 = sv_ryg ? p4 : 8'hF0;
wire [7:0] sys1 = (!sv_ryg && !sv_silk) ? p4 : 8'hF0;
wire [7:0] sys2 = sv_silk ? p4 : 8'hF0;
wire [7:0] sys3 = sys3p ? p5 : 8'hF0;

// bank window: one 8-byte row buffer, filled through rows client 1
wire [23:0] bk_addr = rb_bank + 24'h004000 + {8'd0, bank, ma[10:0]};
logic        bw_v;
logic [20:0] bw_ra;
logic [63:0] bw_q;
logic  [1:0] bst;
wire         bw_hit  = bw_v && bw_ra == bk_addr[23:3];
wire         m_bank  = m_mreq && m_rd && sel_bank;
wire   [7:0] bw_byte = bw_q[{bk_addr[2:0], 3'b000} +: 8];

logic        b_req;
logic [24:0] b_addr;
always_ff @(posedge clk) begin
    b_req <= 1'b0;
    case (bst)
        2'd0:
            if (m_bank && !bw_hit) begin
                b_req        <= 1'b1;
                b_addr       <= {1'b0, bk_addr[23:3], 3'd0};
                bw_ra        <= bk_addr[23:3];
                bw_v         <= 1'b0;
                bst          <= 2'd1;
            end
        2'd1: if (rows_gnt[1]) bst <= 2'd2;
        default:
            if (rows_rdy[1]) begin
                bw_q <= rows_q;
                bw_v <= 1'b1;
                bst  <= 2'd0;
            end
    endcase
    if (reset) begin
        bst  <= 2'd0;
        bw_v <= 1'b0;
    end
end

logic [7:0] m_di;
always_comb begin
    m_di = 8'hFF;
    if (m_mreq) begin
        if (sel_rom) m_di = rom0_d;
        else if (sel_wram) m_di = pr_o[0].a_q;
        else if (sel_tx) m_di = pr_o[6].a_q;
        else if (sel_fg) m_di = pr_o[7].a_q;
        else if (sel_bg) m_di = pr_o[8].a_q;
        else if (sel_spr) m_di = pr_o[5].a_q;
        else if (sel_pal) m_di = pr_o[4].a_q;
        else if (sel_bank) m_di = bw_byte;
        else if (sel_io) begin
            case (ma[3:0])
                4'h0: m_di = p0;
                4'h1: m_di = p1;
                4'h2: m_di = p2;
                4'h3: m_di = p3;
                4'h4: m_di = sys0;
                4'h5: m_di = sys1;
                4'h6: m_di = {4'd0, dswa[3:0]};
                4'h7: m_di = {4'd0, dswa[7:4]};
                4'h8: m_di = {4'd0, dswb[3:0]};
                4'h9: m_di = {4'd0, dswb[7:4]};
                4'hE: m_di = sv_silk ? sys3 : 8'hFF;
                4'hF: m_di = sys2;
                default: m_di = 8'hFF;
            endcase
        end
    end
end

assign rom0_a = rb_main[16:0] + {1'b0, ma};

assign z80_0_i.reset_n = !reset;
assign z80_0_i.ce      = mce;
assign z80_0_i.wait_n  = !(m_bank && !bw_hit);
assign z80_0_i.int_n   = !irq_q;
assign z80_0_i.nmi_n   = 1'b1;
assign z80_0_i.di      = m_di;

//--------------------------------------------------------------------------- sound CPU

wire [15:0] sa     = z80_2_o.a;
wire        s_mreq = !z80_2_o.mreq_n;
wire        s_rd   = !z80_2_o.rd_n;
wire        s_wr   = !z80_2_o.wr_n;
wire        s_r2k  = ram2k && sa[15:7] == 9'b0010_0000_0;
wire        s_rom  = (sv_ryg ? sa[15:14] == 2'b00 : sa[15] == 1'b0) && !s_r2k;
wire        s_ram  = sv_ryg ? sa[15:11] == 5'b01000 : sa[15:11] == 5'b10000;
wire        s_ym   = sv_ryg ? sa[15:1] == 15'h4000 : sa[15:1] == 15'h5000;
// rygar c000 / d000 / e000 / f000, 6217 c000 / c400 / c800 / cc00: 0 latch / start, 1 end, 2 volume, 3 acknowledge
wire        s_io   = sv_ryg ? sa[15:14] == 2'b11 && sa[11:0] == 12'h000 : sa[15:12] == 4'hC && sa[9:0] == 10'h000;
wire  [1:0] s_iof  = sv_ryg ? sa[13:12] : sa[11:10];

logic swr_done;
wire  s_wstb = s_mreq && s_wr && !swr_done;
always_ff @(posedge clk) swr_done <= s_mreq && s_wr;

assign s_ack = s_wstb && s_io && s_iof == 2'd3;

logic [7:0] s_di;
always_comb begin
    s_di = 8'hFF;
    if (s_mreq) begin
        if (s_rom) s_di = rom1_d;
        else if (s_ram || s_r2k) s_di = pr_o[2].a_q;
        else if (s_io && s_iof == 2'd0) s_di = snd_latch;
    end
end

assign rom1_a = rb_snd[16:0] + {2'd0, sa[14:0]};

assign z80_2_i.reset_n = !reset;
assign z80_2_i.ce      = sce;
assign z80_2_i.wait_n  = 1'b1;
assign z80_2_i.int_n   = ym3526_0_o.irq_n;
assign z80_2_i.nmi_n   = !latch_pend;
assign z80_2_i.di      = s_di;

assign ym3526_0_i.rst  = reset;
assign ym3526_0_i.ce   = sce;
assign ym3526_0_i.cs_n = !(s_mreq && s_ym);
assign ym3526_0_i.we_n = !s_wr;
assign ym3526_0_i.rd_n = !s_rd;
assign ym3526_0_i.a0   = sa[0];
assign ym3526_0_i.din  = z80_2_o.dout;
assign ym3526_0_i.ic_n = 1'b1;
assign ym3526_0_i.opl2 = 1'b0;                 // the dispatcher sets it (YM3526 for sub-variant 0)

//--------------------------------------------------------------------------- ADPCM (MSM5205)

logic [15:0] a_pos;
logic  [7:0] a_end, a_byte;
logic  [3:0] a_vol, a_data;
logic        a_en, a_tog, a_rst, a_step;
wire  [15:0] a_mask = sv_ryg ? 16'h3FFF : 16'h7FFF;
wire  [23:0] a_addr = rb_adp + {8'd0, a_pos & a_mask};
wire   [7:0] a_cur  = ddr_byte_rdy ? ddr_byte_q : a_byte;
wire  [15:0] a_nxt  = a_pos + 16'd1;

assign ddr_byte_en   = has_msm && a_en;
assign ddr_byte_addr = {1'b0, a_addr};

always_ff @(posedge clk) begin
    a_step <= 1'b0;
    if (ddr_byte_rdy) a_byte <= ddr_byte_q;
    if (s_wstb && s_io && has_msm) begin
        case (s_iof)
            2'd0: begin
                a_pos <= {z80_2_o.dout, 8'd0};
                a_tog <= 1'b0;
                a_en  <= 1'b1;
                a_rst <= 1'b0;
            end
            2'd1: a_end <= z80_2_o.dout;
            2'd2: a_vol <= z80_2_o.dout[3:0];
            default: ;
        endcase
    end else if (vce) begin
        a_step <= 1'b1;
        if (a_en) begin
            if (a_tog) begin
                a_data <= a_cur[3:0];
                a_pos  <= a_nxt;
                if (a_nxt[7:0] == 8'd0 && a_pos[15:8] == a_end) begin
                    a_en  <= 1'b0;
                    a_rst <= 1'b1;
                end
            end else a_data <= a_cur[7:4];
            a_tog <= !a_tog;
        end
    end
    if (reset) begin
        a_pos  <= 16'd0;
        a_end  <= 8'd0;
        a_vol  <= 4'd15;
        a_en   <= 1'b0;
        a_tog  <= 1'b0;
        a_rst  <= 1'b1;
        a_data <= 4'd0;
        a_step <= 1'b0;
    end
end

assign msm5205_0_i.step = a_step && has_msm;
assign msm5205_0_i.rst  = a_rst;
assign msm5205_0_i.data = a_data;

//--------------------------------------------------------------------------- audio

// MSM: (signal with the 2 low DAC bits dropped) x 8 x 0.5 x volume / 15 = signal x volume x 4 / 15 (x 4096: 1092)
wire signed [11:0] msm_s   = {msm5205_0_o.signal[11:2], 2'b00};
wire        [13:0] msm_kp  = {10'd0, a_vol} * 14'd1092;
wire signed [14:0] msm_k   = {1'b0, msm_kp};
wire signed [26:0] msm_p   = msm_s * msm_k;
// YM: rygar x 1.0, 6217 x 0.33 (x 4096: 1352)
wire signed [15:0] ym_s    = ym3526_0_o.snd;
wire signed [28:0] ym_p    = ym_s * $signed(13'sd1352);
wire signed [17:0] ym_t    = sv_ryg ? {{2{ym_s[15]}}, ym_s} : {ym_p[28], ym_p[28:12]};
wire signed [17:0] msm_t   = has_msm ? {{3{msm_p[26]}}, msm_p[26:12]} : 18'sd0;
wire signed [17:0] mix_s   = ym_t + msm_t;

always_ff @(posedge clk) begin
    if (mix_s > 18'sh07FFF) audio <= 16'sh7FFF;
    else if (mix_s < 18'sh38000) audio <= 16'sh8000;
    else audio <= mix_s[15:0];
    if (reset) audio <= 16'sd0;
end

//--------------------------------------------------------------------------- video + RAM pool

ram_pool_pkg::pram_i_t [15:0] vpr;

wire        tx_want  = m_want && sel_tx && !pause;
wire        fg_want  = m_want && sel_fg;
wire        bg_want  = m_want && sel_bg;
wire        spr_want = m_want && sel_spr;
wire        pal_want = m_want && sel_pal;
wire  [10:0] cpu_va  = sel_fg || sel_bg ? {1'b0, ma[9:0]} : ma[10:0];

// hiscore: work RAM on block 0 port B; the tx RAM on block 6 port A while the CPUs are held (pause)
wire        hs_ram  = sv_silk ? hs_address[15:12] == 4'hD : hs_address[15:12] == 4'hC;
wire        hs_vram = sv_silk ? hs_address[15:11] == 5'b11001 : hs_address[15:11] == 5'b11010;

assign hs_data_out = hs_vram ? pr_o[6].a_q : pr_o[0].b_q;

always_comb begin
    pr_i = vpr;

    pr_i[0].a_addr = {4'd0, ma[11:0]};
    pr_i[0].a_d    = z80_0_o.dout;
    pr_i[0].a_we   = m_wstb && sel_wram;
    pr_i[0].b_addr = {4'd0, hs_address[11:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write && hs_ram;

    pr_i[2].a_addr = s_r2k ? {4'd0, 5'b10000, sa[6:0]} : {5'd0, sa[10:0]};
    pr_i[2].a_d    = z80_2_o.dout;
    pr_i[2].a_we   = s_wstb && (s_ram || s_r2k);

    pr_i[4].a_addr = {5'd0, ma[10:0]};
    pr_i[4].a_d    = z80_0_o.dout;
    pr_i[4].a_we   = m_wstb && sel_pal;

    pr_i[5].a_addr = {5'd0, ma[10:0]};
    pr_i[5].a_d    = z80_0_o.dout;
    pr_i[5].a_we   = m_wstb && sel_spr;

    pr_i[6].a_addr = pause ? {5'd0, hs_address[10:0]} : {5'd0, ma[10:0]};
    pr_i[6].a_d    = pause ? hs_data_in : z80_0_o.dout;
    pr_i[6].a_we   = pause ? hs_write && hs_vram : m_wstb && sel_tx;

    pr_i[7].a_addr = {6'd0, ma[9:0]};
    pr_i[7].a_d    = z80_0_o.dout;
    pr_i[7].a_we   = m_wstb && sel_fg;

    pr_i[8].a_addr = {6'd0, ma[9:0]};
    pr_i[8].a_d    = z80_0_o.dout;
    pr_i[8].a_we   = m_wstb && sel_bg;
end

logic        rows_req_v;
logic [24:0] rows_addr_v;

// fg / bg x scroll (simulation: +xsweep replaces both with a sweep of +1 pixel a frame)
logic [8:0] fg_sx, bg_sx;
`ifdef VERILATOR
logic [8:0] xs_cnt = 9'd0;
logic       xsweep = 1'b0;
initial xsweep = $test$plusargs("xsweep");
always_ff @(posedge clk) if (vbl_on) xs_cnt <= xs_cnt + 9'd1;
assign fg_sx = xsweep ? xs_cnt : {fsx_h[0], fsx_l};
assign bg_sx = xsweep ? xs_cnt + 9'd77 : {bsx_h[0], bsx_l};
`else
assign fg_sx = {fsx_h[0], fsx_l};
assign bg_sx = {bsx_h[0], bsx_l};
`endif

assign rows_req  = {6'd0, b_req, rows_req_v};
assign rows_addr = {{6{25'd0}}, b_addr, rows_addr_v};

tecmo_video #(.LEAD(3), .LOOK(8)) video
(
    .clk(clk), .reset(reset),
    .ph(ph), .hc(hc), .vc(vc),
    .gflip(gflip), .crt_flip(crt_flip), .vt(vt),
    .fg_sx(fg_sx), .fg_sy(fsy), .bg_sx(bg_sx), .bg_sy(bsy),
    .ra_tx(ro_tx[19:3]), .ra_fg(ro_fg[19:3]), .ra_bg(ro_bg[19:3]), .ra_spr(ro_spr[19:3]),
    .h_adj(h_adj), .v_adj(v_adj),
    .cpu_hold(cpu_hold),
    .tx_we(tx_want), .fg_we(fg_want), .bg_we(bg_want), .spr_we(spr_want), .pal_we(pal_want),
    .cpu_a(cpu_va), .cpu_d(z80_0_o.dout),
    .vpr(vpr), .pr_o(pr_o),
    .row_req(rows_req_v), .row_addr(rows_addr_v), .row_gnt(rows_gnt[0]), .row_rdy(rows_rdy[0]), .row_q(rows_q),
    .ce_pix(ce_pix), .video_r(video_r), .video_g(video_g), .video_b(video_b),
    .video_hs(video_hs), .video_vs(video_vs), .video_hblank(video_hblank), .video_vblank(video_vblank)
);

//--------------------------------------------------------------------------- simulation only
`ifdef VERILATOR
// +hsw0=<addr>,+hsl0=<bytes> .. hsw3 / hsl3: print the frame of every main CPU write into the watched ranges (the
// hiscore init frame); +ymtap: count YM / MSM activity per 100 frames.
int         hs_lo [4], hs_n [4];
int         fr = 0, last_hs = -1, ym_w = 0, msm_on = 0, a_starts = 0;
logic       ymtap = 1'b0;
initial begin
    for (int k = 0; k < 4; k = k + 1) begin
        hs_lo[k] = 0;
        hs_n[k]  = 0;
    end
    void'($value$plusargs("hsw0=%h", hs_lo[0])); void'($value$plusargs("hsl0=%h", hs_n[0]));
    void'($value$plusargs("hsw1=%h", hs_lo[1])); void'($value$plusargs("hsl1=%h", hs_n[1]));
    void'($value$plusargs("hsw2=%h", hs_lo[2])); void'($value$plusargs("hsl2=%h", hs_n[2]));
    void'($value$plusargs("hsw3=%h", hs_lo[3])); void'($value$plusargs("hsl3=%h", hs_n[3]));
    ymtap = $test$plusargs("ymtap");
end
always_ff @(posedge clk) begin
    if (vbl_on) begin
        fr <= fr + 1;
        if (ymtap && (fr + 1) % 100 == 0) begin
            $display("TECSND f=%0d ym_writes=%0d adpcm_starts=%0d msm_steps_on=%0d audio=%0d", fr + 1, ym_w, a_starts,
                     msm_on, audio);
            a_starts <= 0;
            ym_w   <= 0;
            msm_on <= 0;
        end
    end
    if (s_wstb && s_ym) ym_w <= ym_w + 1;
    if (s_wstb && s_io && s_iof == 2'd0) a_starts <= a_starts + 1;
    if (a_step && !a_rst && has_msm) msm_on <= msm_on + 1;
    if (m_wstb) begin
        for (int k = 0; k < 4; k = k + 1)
            if (hs_n[k] != 0 && int'(ma) >= hs_lo[k] && int'(ma) < hs_lo[k] + hs_n[k] && fr != last_hs) begin
                last_hs <= fr;
                $display("HSW frame %0d (%04x)", fr, ma);
            end
    end
end
`endif

endmodule
