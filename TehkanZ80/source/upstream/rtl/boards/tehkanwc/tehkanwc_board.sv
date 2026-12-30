//============================================================================
//
//  tehkanwc_board.sv - Tehkan World Cup board (TehkanZ80 variant 4: tehkanwc, tehkanwcb / c / d / h, gridiron,
//  aafootb, teedoff, teedoffj)
//  Copyright (C) 2026 Rodimus
//  Based on MAME tehkanwc.cpp (Ernesto Corvi, Roberto Fresca; BSD-3-Clause)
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
//  clk = 36.864 MHz (clock set 3) = 2 x the 18.432 MHz crystal. Pixel 6.144 MHz = clk / 6 (384 x 264, 60.6 Hz); the
//  three Z80s 4.608 MHz = clk / 8; YM2149 (AY on tehkanwcb / c) 1.536 MHz = clk / 24; MSM5205 384 kHz S48 = one sample
//  every 4608 clocks (8 kHz).
//  Main: 0000-bfff ROM, c000-c7ff RAM; shared with the sub CPU: c800-cfff RAM, d000-d3ff fg video, d400-d7ff fg colour,
//  d800-dfff palette (768 entries + unused 512 B), e000-e7ff bg video, e800-ebff sprites, ec00 / ec01 scroll x low /
//  high, ec02 scroll y. Main I/O: f800 / f801 and f810 / f811 trackball 1 / 2 X / Y (read = counter - reset value,
//  write = reset value := counter + data), f802 / f806 SYSTEM, f803 P1 button, f813 P2 button, f820 read reply latch /
//  write command (+ sound NMI), f840 DSW2 / sub CPU reset (data 0 = held), f850 DSW3 / sound CPU + MSM reset, f860
//  watchdog (reads 00, no watchdog) / flip X (bit 6), f870 DSW1 / flip Y (bit 6), da00 read 80 (teedoff), f802 / f812
//  writes = Gridiron's formation LEDs (not shown). Sub: 0000-7fff ROM, 8000-c7ff RAM, the shared map, f860.
//  Sound: 0000-3fff ROM, 4000-47ff RAM, 8001 MSM reset (data 0 = held), c000 read command / write reply; I/O 00 / 02
//  = PSG 1 / 2 data (read and write), 01 / 03 = address. All three CPUs: IRQ held from vblank start until acknowledged.
//  ADPCM: PSG 1 ports A / B write the 16-bit sample address, PSG 2 ports A / B read it back;
//  each MSM sample takes the next nibble (high first) of adpcm[address & 7fff], the address advancing after the low one.
//  Shared bus: one RAM / ROM port for both CPUs, CPU phase cph (0-7): main = cph 4-7 (write at 5, clock at 7), sub =
//  cph 0-3 (write at 1, clock at 3).
//  Mix: 6 PSG channels x 0.25 + MSM x 0.45.
//  Video: tile engine (tehkanwc_video, rows client 0) and sprite engine (tehkanwc_sprite, rows client 1) in parallel,
//  each with its own row cache; the display mixes the two line buffers.
//  RAM pool: 0 main RAM (B = hiscore), 1 sub 8000-bfff, 2 sound RAM, 3 shared c800, 4 palette, 5 sprites, 6 fg video,
//  7 bg video (0x000) + sub c000-c7ff (0x800), 8 tile row cache data, 9 sprite row cache tags, 10 sprite row cache
//  data, 11 tile row cache tags, 12 / 13 composed tile lines (index [7:0] / {over, index [9:8]}), 14 sprite hit list,
//  15 sprite line buffer.

module tehkanwc_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    output logic        ce_pix,

    input  logic [63:0] in_ports,
    input  logic [31:0] trk,            // {P2 Y, P2 X, P1 Y, P1 X} trackball counters
    input  logic  [7:0] sub_var,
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

//--------------------------------------------------------------------------- ROM regions (game-ID block)

wire [23:0] rb_main = rbase[0*24 +: 24];
wire [23:0] rb_sub  = rbase[1*24 +: 24];
wire [23:0] rb_snd  = rbase[2*24 +: 24];
wire [23:0] rb_fg   = rbase[3*24 +: 24];
wire [23:0] rb_spr  = rbase[4*24 +: 24];
wire [23:0] rb_bg   = rbase[5*24 +: 24];
wire [23:0] rb_adp  = rbase[6*24 +: 24];

//--------------------------------------------------------------------------- raster (6.144 MHz, 384 x 264)

logic [2:0] ph;
logic [8:0] hc, vc;

wire pix_end  = ph == 3'd5;
wire line_end = pix_end && hc == 9'd511;
wire vbl_on   = line_end && vc == 9'd495;

always_ff @(posedge clk) begin
    ph <= pix_end ? 3'd0 : ph + 3'd1;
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

logic  [2:0] cph;
logic  [4:0] adiv;
logic [12:0] vdiv;
logic  [1:0] pause_d;
wire         run = !pause && pause_d == 2'b00;
wire         mce = cph == 3'd7 && run;      // main + sound
wire         uce = cph == 3'd3 && run;      // sub
wire         ace = adiv == 5'd23 && run;
wire         vce = vdiv == 13'd4607 && run;
wire         m_side = cph[2];               // shared port: main at cph 4-7, sub at 0-3

always_ff @(posedge clk) begin
    cph     <= cph + 3'd1;
    adiv    <= adiv == 5'd23 ? 5'd0 : adiv + 5'd1;
    vdiv    <= vdiv == 13'd4607 ? 13'd0 : vdiv + 13'd1;
    pause_d <= {pause_d[0], pause};
    if (reset) begin
        cph  <= 3'd0;
        adiv <= 5'd0;
        vdiv <= 13'd0;
    end
end

//--------------------------------------------------------------------------- main / sub CPU buses

wire [15:0] ma     = z80_0_o.a;
wire        m_mreq = !z80_0_o.mreq_n;
wire        m_mwr  = m_mreq && !z80_0_o.wr_n;
wire        m_inta = !z80_0_o.iorq_n && !z80_0_o.m1_n;
wire [15:0] ua     = z80_1_o.a;
wire        u_mreq = !z80_1_o.mreq_n;
wire        u_mwr  = u_mreq && !z80_1_o.wr_n;
wire        u_inta = !z80_1_o.iorq_n && !z80_1_o.m1_n;

// one write per bus cycle, at cph 5 (main) / 1 (sub)
logic mwr_done, uwr_done;
wire  m_wstb = m_mwr && !mwr_done && cph == 3'd5;
wire  u_wstb = u_mwr && !uwr_done && cph == 3'd1;
always_ff @(posedge clk) begin
    if (!m_mwr) mwr_done <= 1'b0;
    else if (m_wstb) mwr_done <= 1'b1;
    if (!u_mwr) uwr_done <= 1'b0;
    else if (u_wstb) uwr_done <= 1'b1;
end

// shared map decode on the port's current owner
wire [15:0] xa   = m_side ? ma : ua;
wire  [7:0] xd   = m_side ? z80_0_o.dout : z80_1_o.dout;
wire        xwr  = m_wstb || u_wstb;
wire        x_sh  = xa[15:11] == 5'b11001;          // c800-cfff
wire        x_fg  = xa[15:11] == 5'b11010;          // d000-d7ff
wire        x_pal = xa[15:11] == 5'b11011;          // d800-dfff
wire        x_bg  = xa[15:11] == 5'b11100;          // e000-e7ff
wire        x_spr = xa[15:10] == 6'b111010;         // e800-ebff
wire        x_scr = xa[15:2] == 14'h3B00;           // ec00-ec03
wire        x_uc  = !m_side && xa[15:11] == 5'b11000;   // sub c000-c7ff (block 7 upper half)

logic [8:0] scroll_x;
logic [7:0] scroll_y;
always_ff @(posedge clk) begin
    if (xwr && x_scr) begin
        if (xa[1:0] == 2'd0) scroll_x[7:0] <= xd;
        if (xa[1:0] == 2'd1) scroll_x[8]   <= xd[0];
        if (xa[1:0] == 2'd2) scroll_y      <= xd;
    end
    if (reset) begin
        scroll_x <= 9'd0;
        scroll_y <= 8'd0;
    end
end

// shared-map read data (for whichever CPU owns the port this phase)
logic [7:0] x_q;
always_comb begin
    x_q = 8'h00;
    if (x_sh) x_q = pr_o[3].a_q;
    else if (x_fg) x_q = pr_o[6].a_q;
    else if (x_pal) x_q = pr_o[4].a_q;
    else if (x_bg) x_q = pr_o[7].a_q;
    else if (x_spr) x_q = pr_o[5].a_q;
end

//--------------------------------------------------------------------------- main CPU

wire sel_mrom = ma[15:14] != 2'b11;
wire sel_wram = ma[15:11] == 5'b11000;
wire sel_io   = ma[15:8] == 8'hF8;

logic       m_irq, u_irq, s_irq, u_run, s_run, flip_x, flip_y;
logic [7:0] cmd, reply;
logic [7:0] t1x_r, t1y_r, t2x_r, t2y_r;
logic [5:0] snmi_cnt;

wire [7:0] t1x = trk[7:0];
wire [7:0] t1y = trk[15:8];
wire [7:0] t2x = trk[23:16];
wire [7:0] t2y = trk[31:24];

always_ff @(posedge clk) begin
    if (m_wstb && sel_io) begin
        case (ma[7:0])
            8'h00: t1x_r <= t1x + z80_0_o.dout;
            8'h01: t1y_r <= t1y + z80_0_o.dout;
            8'h10: t2x_r <= t2x + z80_0_o.dout;
            8'h11: t2y_r <= t2y + z80_0_o.dout;
            8'h20: cmd   <= z80_0_o.dout;
            8'h40: u_run <= z80_0_o.dout != 8'd0;
            8'h50: s_run <= z80_0_o.dout != 8'd0;
            8'h60: flip_x <= z80_0_o.dout[6];
            8'h70: flip_y <= z80_0_o.dout[6];
            default: ;
        endcase
    end
    if (m_wstb && sel_io && ma[7:0] == 8'h20) snmi_cnt <= 6'd63;
    else if (snmi_cnt != 6'd0) snmi_cnt <= snmi_cnt - 6'd1;
    if (m_inta) m_irq <= 1'b0;
    else if (vbl_on) m_irq <= 1'b1;
    if (u_inta || !u_run) u_irq <= 1'b0;
    else if (vbl_on) u_irq <= 1'b1;
    if (reset) begin
        t1x_r    <= 8'd0;
        t1y_r    <= 8'd0;
        t2x_r    <= 8'd0;
        t2y_r    <= 8'd0;
        cmd      <= 8'd0;
        u_run    <= 1'b1;
        s_run    <= 1'b1;
        flip_x   <= 1'b0;
        flip_y   <= 1'b0;
        snmi_cnt <= 6'd0;
        m_irq    <= 1'b0;
        u_irq    <= 1'b0;
    end
end

logic [7:0] m_io;
always_comb begin
    case (ma[7:0])
        8'h00: m_io = t1x - t1x_r;
        8'h01: m_io = t1y - t1y_r;
        8'h02, 8'h06: m_io = in_ports[23:16];       // SYSTEM
        8'h03: m_io = in_ports[7:0];                // P1 button
        8'h10: m_io = t2x - t2x_r;
        8'h11: m_io = t2y - t2y_r;
        8'h13: m_io = in_ports[15:8];               // P2 button
        8'h20: m_io = reply;
        8'h40: m_io = in_ports[39:32];              // DSW2
        8'h50: m_io = in_ports[47:40];              // DSW3
        8'h70: m_io = in_ports[31:24];              // DSW1
        default: m_io = 8'h00;
    endcase
end

logic [7:0] m_di;
always_comb begin
    m_di = 8'h00;
    if (m_mreq) begin
        if (sel_mrom) m_di = rom0_d;
        else if (sel_wram) m_di = pr_o[0].a_q;
        else if (ma == 16'hDA00) m_di = 8'h80;
        else if (sel_io) m_di = m_io;
        else m_di = x_q;
    end
end

assign z80_0_i.reset_n = !reset;
assign z80_0_i.ce      = mce;
assign z80_0_i.wait_n  = 1'b1;
assign z80_0_i.int_n   = !m_irq;
assign z80_0_i.nmi_n   = 1'b1;
assign z80_0_i.di      = m_di;

//--------------------------------------------------------------------------- sub CPU

wire sel_urom  = !ua[15];
wire sel_uram1 = ua[15:14] == 2'b10;                // 8000-bfff
wire sel_uram2 = ua[15:11] == 5'b11000;             // c000-c7ff

logic [7:0] u_di;
always_comb begin
    u_di = 8'h00;
    if (u_mreq) begin
        if (sel_urom) u_di = rom0_d;
        else if (sel_uram1) u_di = pr_o[1].a_q;
        else if (sel_uram2) u_di = pr_o[7].a_q;
        else if (ua[15:8] == 8'hF8) u_di = 8'h00;
        else u_di = x_q;
    end
end

assign rom0_a = m_side ? rb_main[16:0] + {1'b0, ma} : rb_sub[16:0] + {2'd0, ua[14:0]};

assign z80_1_i.reset_n = !reset && u_run;
assign z80_1_i.ce      = uce;
assign z80_1_i.wait_n  = 1'b1;
assign z80_1_i.int_n   = !u_irq;
assign z80_1_i.nmi_n   = 1'b1;
assign z80_1_i.di      = u_di;

//--------------------------------------------------------------------------- sound CPU

wire [15:0] sa     = z80_2_o.a;
wire        s_mreq = !z80_2_o.mreq_n;
wire        s_rd   = !z80_2_o.rd_n;
wire        s_wr   = !z80_2_o.wr_n;
wire        s_io   = !z80_2_o.iorq_n && z80_2_o.m1_n;
wire        s_inta = !z80_2_o.iorq_n && !z80_2_o.m1_n;
wire        s_rom  = sa[15:14] == 2'b00;
wire        s_ram  = sa[15:11] == 5'b01000;
wire        s_lat  = sa == 16'hC000;
wire  [1:0] psg    = {s_io && sa[7:1] == 7'h01, s_io && sa[7:1] == 7'h00};

logic swr_done, msm_run;
wire  s_wstb = s_mreq && s_wr && !swr_done;
always_ff @(posedge clk) begin
    swr_done <= s_mreq && s_wr;
    if (s_wstb && s_lat) reply <= z80_2_o.dout;
    if (m_wstb && sel_io && ma[7:0] == 8'h50) msm_run <= z80_0_o.dout != 8'd0;
    else if (s_wstb && sa == 16'h8001) msm_run <= z80_2_o.dout != 8'd0;
    if (s_inta || !s_run) s_irq <= 1'b0;
    else if (vbl_on) s_irq <= 1'b1;
    if (reset) begin
        reply   <= 8'd0;
        msm_run <= 1'b1;
        s_irq   <= 1'b0;
    end
end

logic [7:0] s_di;
always_comb begin
    s_di = 8'h00;
    if (s_mreq) begin
        if (s_rom) s_di = rom1_d;
        else if (s_ram) s_di = pr_o[2].a_q;
        else if (s_lat) s_di = cmd;
    end else if (s_io) begin
        if (psg[0]) s_di = ay8910_0_o.dout;
        else if (psg[1]) s_di = ay8910_1_o.dout;
    end
end

assign rom1_a = rb_snd[16:0] + {3'd0, sa[13:0]};

assign z80_2_i.reset_n = !reset && s_run;
assign z80_2_i.ce      = mce;
assign z80_2_i.wait_n  = 1'b1;
assign z80_2_i.int_n   = !s_irq;
assign z80_2_i.nmi_n   = snmi_cnt == 6'd0;
assign z80_2_i.di      = s_di;

// PSG: even port = data, odd port = address
logic [15:0] a_pos;

assign ay8910_0_i.rst    = reset;
assign ay8910_0_i.ce     = ace;
assign ay8910_0_i.sel    = 1'b1;
assign ay8910_0_i.bdir   = s_wr && psg[0];
assign ay8910_0_i.bc2    = !sa[0] && psg[0];
assign ay8910_0_i.bc1    = s_rd && psg[0];
assign ay8910_0_i.din    = z80_2_o.dout;
assign ay8910_0_i.ioa_in = 8'hFF;
assign ay8910_0_i.iob_in = 8'hFF;
assign ay8910_0_i.ym     = sub_var != 8'd1;

assign ay8910_1_i.rst    = reset;
assign ay8910_1_i.ce     = ace;
assign ay8910_1_i.sel    = 1'b1;
assign ay8910_1_i.bdir   = s_wr && psg[1];
assign ay8910_1_i.bc2    = !sa[0] && psg[1];
assign ay8910_1_i.bc1    = s_rd && psg[1];
assign ay8910_1_i.din    = z80_2_o.dout;
assign ay8910_1_i.ioa_in = a_pos[7:0];
assign ay8910_1_i.iob_in = a_pos[15:8];
assign ay8910_1_i.ym     = sub_var != 8'd1;

//--------------------------------------------------------------------------- ADPCM (MSM5205)

logic  [7:0] a_byte;
logic  [3:0] a_data;
logic        a_tog, a_step;
wire   [7:0] a_cur = ddr_byte_rdy ? ddr_byte_q : a_byte;

assign ddr_byte_en   = 1'b1;
assign ddr_byte_addr = {1'b0, rb_adp + {9'd0, a_pos[14:0]}};

always_ff @(posedge clk) begin
    a_step <= 1'b0;
    if (ddr_byte_rdy) a_byte <= ddr_byte_q;
    if (ay8910_0_o.ioa_wr) a_pos[7:0] <= ay8910_0_o.ioa_out;
    if (ay8910_0_o.iob_wr) a_pos[15:8] <= ay8910_0_o.iob_out;
    if (vce) begin
        a_step <= 1'b1;
        if (a_tog) begin
            a_data <= a_cur[3:0];
            a_pos  <= a_pos + 16'd1;
        end else a_data <= a_cur[7:4];
        a_tog <= !a_tog;
    end
    if (reset) begin
        a_pos  <= 16'd0;
        a_tog  <= 1'b0;
        a_data <= 4'd0;
        a_step <= 1'b0;
    end
end

assign msm5205_0_i.step = a_step;
assign msm5205_0_i.rst  = !msm_run;
assign msm5205_0_i.data = a_data;

//--------------------------------------------------------------------------- audio: 6 PSG channels x 0.25 + MSM x 0.45

logic  [2:0] mix_i;
logic signed [27:0] mix_acc;
logic signed [15:0] mix_v;

always_comb begin
    case (mix_i)
        3'd0: mix_v = ay8910_0_o.ch_val[15:0];
        3'd1: mix_v = ay8910_0_o.ch_val[31:16];
        3'd2: mix_v = ay8910_0_o.ch_val[47:32];
        3'd3: mix_v = ay8910_1_o.ch_val[15:0];
        3'd4: mix_v = ay8910_1_o.ch_val[31:16];
        3'd5: mix_v = ay8910_1_o.ch_val[47:32];
        default: mix_v = {msm5205_0_o.signal, 4'd0};
    endcase
end

// gain x 1024: 0.25 = 256, 0.45 = 461
wire signed [10:0] mix_g = mix_i == 3'd6 ? 11'sd461 : 11'sd256;
wire signed [26:0] mix_p = mix_v * mix_g;
wire signed [17:0] mix_s = mix_acc[27:10];

always_ff @(posedge clk) begin
    if (ay8910_0_o.sample) begin
        mix_i   <= 3'd0;
        mix_acc <= 28'sd0;
    end else if (mix_i != 3'd7) begin
        mix_acc <= mix_acc + {mix_p[26], mix_p};
        mix_i   <= mix_i + 3'd1;
    end else begin
        if (mix_s > 18'sh07FFF) audio <= 16'sh7FFF;
        else if (mix_s < 18'sh38000) audio <= 16'sh8000;
        else audio <= mix_s[15:0];
    end
    if (reset) begin
        mix_i <= 3'd7;
        audio <= 16'sd0;
    end
end

//--------------------------------------------------------------------------- video

logic [10:0] fv_a, bv_a, pal_a, lb_wd;
logic  [9:0] spr_a;
logic  [7:0] hl_wa, hl_wd, hl_ra;
logic        hl_we;
logic [12:0] cd_ra, cd_wa;
logic  [7:0] cd_wd, ct_wd;
logic        cd_we, ct_we;
logic  [9:0] ct_ra, ct_wa;
logic  [9:0] lb_wa, lb_ra;
logic        lb_we;
logic [11:0] scd_ra, scd_wa;
logic  [7:0] scd_wd, sct_wd;
logic        scd_we, sct_we;
logic  [8:0] sct_ra, sct_wa;
logic  [9:0] sb_wa;
logic  [7:0] sb_wd;
logic        sb_we, sb_clr;

wire fg_we  = xwr && x_fg;
wire bg_we  = xwr && x_bg;
wire spr_we = xwr && x_spr;

assign hs_data_out = pr_o[0].b_q;

always_comb begin
    pr_i = '0;
    pr_i[0].a_addr = {5'd0, ma[10:0]};
    pr_i[0].a_d    = z80_0_o.dout;
    pr_i[0].a_we   = m_wstb && sel_wram;
    pr_i[0].b_addr = {5'd0, hs_address[10:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write && hs_address[15:11] == 5'b11000;

    pr_i[1].a_addr = {2'd0, ua[13:0]};
    pr_i[1].a_d    = z80_1_o.dout;
    pr_i[1].a_we   = u_wstb && sel_uram1;

    pr_i[2].a_addr = {5'd0, sa[10:0]};
    pr_i[2].a_d    = z80_2_o.dout;
    pr_i[2].a_we   = s_wstb && s_ram;

    pr_i[3].a_addr = {5'd0, xa[10:0]};
    pr_i[3].a_d    = xd;
    pr_i[3].a_we   = xwr && x_sh;

    pr_i[4].a_addr = {5'd0, xa[10:0]};
    pr_i[4].a_d    = xd;
    pr_i[4].a_we   = xwr && x_pal;
    pr_i[4].b_addr = {5'd0, pal_a};

    pr_i[5].a_addr = {6'd0, xa[9:0]};
    pr_i[5].a_d    = xd;
    pr_i[5].a_we   = spr_we;
    pr_i[5].b_addr = {6'd0, spr_a};

    pr_i[6].a_addr = {5'd0, xa[10:0]};
    pr_i[6].a_d    = xd;
    pr_i[6].a_we   = fg_we;
    pr_i[6].b_addr = {5'd0, fv_a};

    pr_i[7].a_addr = {4'd0, x_uc, xa[10:0]};
    pr_i[7].a_d    = xd;
    pr_i[7].a_we   = bg_we || (u_wstb && x_uc);
    pr_i[7].b_addr = {5'd0, bv_a};

    pr_i[8].a_addr = {3'd0, cd_wa};
    pr_i[8].a_d    = cd_wd;
    pr_i[8].a_we   = cd_we;
    pr_i[8].b_addr = {3'd0, cd_ra};

    pr_i[9].a_addr = {7'd0, sct_wa};
    pr_i[9].a_d    = sct_wd;
    pr_i[9].a_we   = sct_we;
    pr_i[9].b_addr = {7'd0, sct_ra};

    pr_i[10].a_addr = {4'd0, scd_wa};
    pr_i[10].a_d    = scd_wd;
    pr_i[10].a_we   = scd_we;
    pr_i[10].b_addr = {4'd0, scd_ra};

    pr_i[11].a_addr = {6'd0, ct_wa};
    pr_i[11].a_d    = ct_wd;
    pr_i[11].a_we   = ct_we;
    pr_i[11].b_addr = {6'd0, ct_ra};

    pr_i[12].a_addr = {6'd0, lb_wa};
    pr_i[12].a_d    = lb_wd[7:0];
    pr_i[12].a_we   = lb_we;
    pr_i[12].b_addr = {6'd0, lb_ra};

    pr_i[13].a_addr = {6'd0, lb_wa};
    pr_i[13].a_d    = {5'd0, lb_wd[10:8]};
    pr_i[13].a_we   = lb_we;
    pr_i[13].b_addr = {6'd0, lb_ra};

    pr_i[14].a_addr = {8'd0, hl_wa};
    pr_i[14].a_d    = hl_wd;
    pr_i[14].a_we   = hl_we;
    pr_i[14].b_addr = {8'd0, hl_ra};

    pr_i[15].a_addr = {6'd0, sb_wa};
    pr_i[15].a_d    = sb_wd;
    pr_i[15].a_we   = sb_we;
    pr_i[15].b_addr = {6'd0, lb_ra};
    pr_i[15].b_d    = 8'd0;
    pr_i[15].b_we   = sb_clr;
end

assign rows_req[7:2]  = 6'd0;
assign rows_addr[7:2] = '0;

tehkanwc_video #(.LEAD(3)) video
(
    .clk(clk), .reset(reset),
    .ph(ph), .hc(hc), .vc(vc),
    .flip_x(flip_x ^ crt_flip), .flip_y(flip_y ^ crt_flip),
    .scroll_x(scroll_x), .scroll_y(scroll_y),
    .base_fg(rb_fg[20:0]), .base_bg(rb_bg[20:0]),
    .h_adj(h_adj), .v_adj(v_adj),
    .fv_a(fv_a), .fv_q(pr_o[6].b_q), .fv_wwe(fg_we), .fv_wa(xa[10:0]), .fv_wd(xd),
    .bv_a(bv_a), .bv_q(pr_o[7].b_q), .bv_wwe(bg_we), .bv_wa(xa[10:0]), .bv_wd(xd),
    .pal_a(pal_a), .pal_q(pr_o[4].b_q),
    .cd_ra(cd_ra), .cd_q(pr_o[8].b_q), .cd_wa(cd_wa), .cd_wd(cd_wd), .cd_we(cd_we),
    .ct_ra(ct_ra), .ct_q(pr_o[11].b_q), .ct_wa(ct_wa), .ct_wd(ct_wd), .ct_we(ct_we),
    .lb_wa(lb_wa), .lb_wd(lb_wd), .lb_we(lb_we), .lb_ra(lb_ra), .lb_q({pr_o[13].b_q[2:0], pr_o[12].b_q}),
    .sb_clr(sb_clr), .sb_q(pr_o[15].b_q),
    .row_req(rows_req[0]), .row_addr(rows_addr[0]), .row_gnt(rows_gnt[0]), .row_rdy(rows_rdy[0]), .row_q(rows_q),
    .ce_pix(ce_pix), .video_r(video_r), .video_g(video_g), .video_b(video_b),
    .video_hs(video_hs), .video_vs(video_vs), .video_hblank(video_hblank), .video_vblank(video_vblank)
);

tehkanwc_sprite #(.LEAD(3)) sprites
(
    .clk(clk), .reset(reset),
    .vc(vc),
    .flip_x(flip_x ^ crt_flip), .flip_y(flip_y ^ crt_flip),
    .base_spr(rb_spr[20:0]),
    .spr_a(spr_a), .spr_q(pr_o[5].b_q), .spr_wwe(spr_we), .spr_wa(xa[9:0]), .spr_wd(xd),
    .hl_wa(hl_wa), .hl_wd(hl_wd), .hl_we(hl_we), .hl_ra(hl_ra), .hl_q(pr_o[14].b_q),
    .cd_ra(scd_ra), .cd_q(pr_o[10].b_q), .cd_wa(scd_wa), .cd_wd(scd_wd), .cd_we(scd_we),
    .ct_ra(sct_ra), .ct_q(pr_o[9].b_q), .ct_wa(sct_wa), .ct_wd(sct_wd), .ct_we(sct_we),
    .sb_wa(sb_wa), .sb_wd(sb_wd), .sb_we(sb_we),
    .row_req(rows_req[1]), .row_addr(rows_addr[1]), .row_gnt(rows_gnt[1]), .row_rdy(rows_rdy[1]), .row_q(rows_q)
);

endmodule
