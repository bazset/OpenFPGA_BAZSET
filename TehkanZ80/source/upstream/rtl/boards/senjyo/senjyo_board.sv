//============================================================================
//
//  senjyo_board.sv - Tehkan Senjyo / Star Force / Mega Force / Baluba-louk (TehkanZ80 variant 1)
//  Copyright (C) 2026 Rodimus
//  Based on MAME senjyo.cpp (Mirko Buffoni, BSD-3-Clause)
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
//  #unverified (no schematic): clocks, interrupt timing, mirrors. clk = 48.384 MHz (clock set 0): the 12 MHz board
//  clock runs at 12.096 MHz, pixel 6.048 MHz = clk / 8, raster as Bomb Jack (384 x 264).
//  Main Z80 4 MHz (4 MHz xtal) = 125 / 1512 of clk; sound Z80, CTC and 3x SN76489A at 2 MHz = 125 / 3024.
//  Main map: 0000-7fff ROM (starforce / starforcb: 315-5015 = sega_decrypt_0 chip 28, starforca: 315-5018 = pool slot
//  sega_315_5018_0; opcodes and data), 8000-8fff RAM, 9000-93ff fg codes, 9400-97ff fg colours, 9800-987f sprites,
//  9c00-9dff palette (IIBBGGRR), 9e00-9e3f fg column scroll / layer scroll / stripes, a000 bg3, a800 bg2, b000 bg1
//  (2K each), b800-bbff radar; d000-d005 read P1 / P2 / SYSTEM / 0 / DSW1 / DSW2; writes d000 flip, d002 IRQ clear,
//  d004 sound latch. Main IRQ: asserted at vblank start, cleared by the d002 write.
//  Sound: 0000-1fff ROM, 4000-43ff RAM, 8000 / 9000 / a000 SN76489A 1-3, d000 DAC volume (bits 3-0), e000 DAC enable
//  (bit 0); starforcb adds f000-ffff RAM. I/O 00-03 PIO (A0 = C/D, A1 = B/A), 08-0b CTC. IM 2 daisy chain CTC -> PIO;
//  the PIO's port A reads the latch, whose write strobes /ASTB (PIO interrupt). CTC ZC/TO 0 -> TRG 1; ZC/TO 2 steps
//  the DAC through the 16 waveform bytes of the "dac" PROM (read through the sound ROM port between CPU clocks).
//  Mix: each SN76489A x 0.5, DAC (R-2R, -1..1) x 0.05 x volume / 15 x enable.
//  Sub-variant: 0 senjyo, 1 starforc / megaforc / baluba / starforca (Star Force PCB: bg2 X wired to the bg1 X latch),
//  2 starforcb (bootleg map: bg1 / bg2 share 9e30 / 9e35, no fg column scroll, no stripes), 3 starforce.
//  RAM pool: 0 work RAM (B = hiscore), 1 graphics slot cache, 2 sound RAM (starforcb: f000-ffff), 3 radar,
//  4 palette, 5 sprites, 6 fg video, 7 bg1, 8 bg2, 9 bg3, 10 9e00-9e3f, 11 slot keys, 12 / 13 composed lines (low
//  byte / bit 8), 14 sprite line buffer, 15 starforcb 4000-43ff.

module senjyo_board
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
    output chip_pool_pkg::sn76489_i_t sn76489_0_i,
    input  chip_pool_pkg::sn76489_o_t sn76489_0_o,
    output chip_pool_pkg::sn76489_i_t sn76489_1_i,
    input  chip_pool_pkg::sn76489_o_t sn76489_1_o,
    output chip_pool_pkg::sn76489_i_t sn76489_2_i,
    input  chip_pool_pkg::sn76489_o_t sn76489_2_o,
    output chip_pool_pkg::z80ctc_i_t z80ctc_0_i,
    input  chip_pool_pkg::z80ctc_o_t z80ctc_0_o,
    output chip_pool_pkg::z80pio_i_t z80pio_0_i,
    input  chip_pool_pkg::z80pio_o_t z80pio_0_o,
    output chip_pool_pkg::sega_315_5018_i_t sega_315_5018_0_i,
    input  chip_pool_pkg::sega_315_5018_o_t sega_315_5018_0_o,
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
wire [23:0] rb_dac  = rbase[2*24 +: 24];
wire [23:0] rb_fg   = rbase[4*24 +: 24];
wire [23:0] rb_bg1  = rbase[5*24 +: 24];
wire [23:0] rb_bg2  = rbase[6*24 +: 24];
wire [23:0] rb_bg3  = rbase[7*24 +: 24];
wire [23:0] rb_spr  = rbase[8*24 +: 24];
wire [23:0] bg3_sz  = rb_spr - rb_bg3;
wire        bg3_big = bg3_sz > 24'h003000;     // starforca: 256 bg3 tiles

wire        is_sj = sub_var == 8'd0;
wire        sfb   = sub_var == 8'd2;
// Star Force PCB (sub-variants 1, 2): bg2's X scroll is wired to bg1's X latch (9e35); bg2's Y is its own (9e28)
// (#unverified)
wire        sf_bg2x = sub_var == 8'd1 || sub_var == 8'd2;

//--------------------------------------------------------------------------- raster (Bomb Jack's)

logic [2:0] ph;
logic [8:0] hc, vc;

wire pix_end = ph == 3'd7;
wire vbl_on  = pix_end && hc == 9'd511 && vc == 9'd495;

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
logic [11:0] sacc;
logic        m_tick, s_tick, s_tick_d;
logic  [1:0] pause_d;
wire  [11:0] msum = {1'b0, macc} + 12'd125;
wire  [12:0] ssum = {1'b0, sacc} + 13'd125;
wire         run  = !pause && pause_d == 2'b00;
wire         mce  = m_tick && run;
wire         sce  = s_tick && run;

always_ff @(posedge clk) begin
    if (msum >= 12'd1512) begin
        macc   <= msum[10:0] - 11'd1512;
        m_tick <= 1'b1;
    end else begin
        macc   <= msum[10:0];
        m_tick <= 1'b0;
    end
    if (ssum >= 13'd3024) begin
        sacc   <= ssum[11:0] - 12'd3024;
        s_tick <= 1'b1;
    end else begin
        sacc   <= ssum[11:0];
        s_tick <= 1'b0;
    end
    s_tick_d <= sce;
    pause_d  <= {pause_d[0], pause};
    if (reset) begin
        macc   <= 11'd0;
        sacc   <= 12'd0;
        m_tick <= 1'b0;
        s_tick <= 1'b0;
    end
end

//--------------------------------------------------------------------------- main CPU

wire [15:0] ma     = z80_0_o.a;
wire        m_mreq = !z80_0_o.mreq_n;
wire        m_rd   = !z80_0_o.rd_n;
wire        m_wr   = !z80_0_o.wr_n;
wire        m_m1   = !z80_0_o.m1_n;
wire        m_mwr  = m_mreq && m_wr;

wire sel_rom  = !ma[15];
wire sel_wram = ma[15:12] == 4'h8;
wire sel_fgv  = ma[15:11] == 5'b10010;
wire sel_spr  = ma[15:7] == 9'b100110000;
wire sel_pal  = ma[15:9] == 7'b1001110;
wire sel_reg  = ma[15:6] == 10'b1001111000;
wire sel_bg3  = ma[15:11] == 5'b10100;
wire sel_bg2  = ma[15:11] == 5'b10101;
wire sel_bg1  = ma[15:11] == 5'b10110;
wire sel_rad  = ma[15:10] == 6'b101110;
wire sel_io   = ma[15:3] == 13'h1A00;

// one write per bus cycle
logic mwr_done;
wire  m_wstb = m_mwr && !mwr_done && ph == 3'd4;
always_ff @(posedge clk) begin
    if (!m_mwr) mwr_done <= 1'b0;
    else if (m_wstb) mwr_done <= 1'b1;
end

`ifdef VERILATOR
// Sim only, +sjload=<hex file>: video RAM preload (9920 bytes: 9e00-9e3f, 9c00, 9800, 9000, b000, a800, a000, b800)
// with the main CPU held
logic  sim_pl;
string sim_pl_file;
int    sim_pl_img [9920];
int    sim_pl_n = 0;
int    sim_sy0 = 0, sim_vf = 1, sim_off = 0;
logic  sim_sweep;
int    sim_dl [10] = '{1, 3, -2, 5, -7, 2, -1, 8, -4, -5};
initial begin
    void'($value$plusargs("sjsy=%d", sim_sy0));
    sim_sweep = $test$plusargs("sjsweep") != 0;
    sim_pl = $value$plusargs("sjload=%s", sim_pl_file) != 0;
    if (sim_pl) $readmemh(sim_pl_file, sim_pl_img);
end
always_ff @(posedge clk) if (sim_pl && !reset && sim_pl_n < 9920 + 1) sim_pl_n <= sim_pl_n + 1;
`endif

logic        irq_q, flip_g;
logic  [7:0] snd_latch;
logic  [3:0] astb_cnt;
logic  [7:0] sx1, sx2, sx3, stripes;
logic [15:0] sy1, sy2, sy3;

always_ff @(posedge clk) begin
    if (astb_cnt != 4'd0) astb_cnt <= astb_cnt - 4'd1;
    if (m_wstb) begin
        if (sel_io && ma[2:0] == 3'd0) flip_g <= z80_0_o.dout != 8'd0;
        if (sel_io && ma[2:0] == 3'd4) begin
            snd_latch <= z80_0_o.dout;
            astb_cnt  <= 4'd15;
        end
        if (sel_reg) begin
            case (ma[5:0])
                6'h20: sy3[7:0]  <= z80_0_o.dout;
                6'h21: sy3[15:8] <= z80_0_o.dout;
                6'h25: sx3       <= z80_0_o.dout;
                6'h27: stripes   <= z80_0_o.dout;
                6'h28: sy2[7:0]  <= z80_0_o.dout;
                6'h29: sy2[15:8] <= z80_0_o.dout;
                6'h2D: sx2       <= z80_0_o.dout;
                6'h30: sy1[7:0]  <= z80_0_o.dout;
                6'h31: sy1[15:8] <= z80_0_o.dout;
                6'h35: sx1       <= z80_0_o.dout;
                default: ;
            endcase
        end
    end
    if (m_wstb && sel_io && ma[2:0] == 3'd2) irq_q <= 1'b0;
    else if (vbl_on) irq_q <= 1'b1;
    if (reset) begin
        irq_q     <= 1'b0;
        flip_g    <= 1'b0;
        snd_latch <= 8'd0;
        astb_cnt  <= 4'd0;
        sx1 <= 8'd0;  sx2 <= 8'd0;  sx3 <= 8'd0;  stripes <= 8'd0;
        sy1 <= 16'd0; sy2 <= 16'd0; sy3 <= 16'd0;
    end
`ifdef VERILATOR
    // sim preload (+sjload=<hex file>): scroll / stripes registers from the image's 9e00-9e3f bytes
    if (sim_pl && sim_pl_n == 9920) begin
        sy3 <= 16'(sim_pl_img[32]) + (16'(sim_pl_img[33]) << 8) + 16'(sim_sy0); sx3 <= 8'(sim_pl_img[37]);
        stripes <= 8'(sim_pl_img[39]);
        sy2 <= 16'(sim_pl_img[40]) + (16'(sim_pl_img[41]) << 8) + 16'(sim_sy0); sx2 <= 8'(sim_pl_img[45]);
        sy1 <= 16'(sim_pl_img[48]) + (16'(sim_pl_img[49]) << 8) + 16'(sim_sy0); sx1 <= 8'(sim_pl_img[53]);
        flip_g <= 1'b0;
    end
    // +sjsweep: from frame 8 on, the sideways (row) scroll of every layer moves by a fixed delta cycle at each vblank
    // start (offsets 1 4 2 7 0 2 1 9 5 0, repeating); "SJSWP f= off=" logs the offset the next frame is drawn with
    if (sim_pl && sim_sweep && vbl_on && sim_vf >= 8) begin
        sy1 <= sy1 + 16'(sim_dl[sim_vf % 10]); sy2 <= sy2 + 16'(sim_dl[sim_vf % 10]); sy3 <= sy3 + 16'(sim_dl[sim_vf % 10]);
        sim_off <= sim_off + sim_dl[sim_vf % 10];
        $display("SJSWP f=%0d off=%0d", sim_vf + 1, sim_off + sim_dl[sim_vf % 10]);
    end
    if (vbl_on) sim_vf <= sim_vf + 1;
`endif
end


`ifdef VERILATOR
// Sim only, with the plusarg +sjstat: cross-port same-address collisions per RAM pool block (one port writes the
// address the other port presents in the same clock; on the M10K the reading port gets undefined data). One "SJCOL"
// line per frame with any: block:count (raw, whether or not the read data is used).
int   sim_col [16];
logic sim_on;
initial begin
    sim_on = $test$plusargs("sjstat") != 0;
    for (int k = 0; k < 16; k = k + 1) sim_col[k] = 0;
end
always_ff @(posedge clk) begin
    for (int k = 0; k < 16; k = k + 1)
        if (pr_i[k].a_addr == pr_i[k].b_addr && (pr_i[k].a_we || pr_i[k].b_we)) sim_col[k] <= sim_col[k] + 1;
    if (vbl_on) begin
        if (sim_on) begin
            string t;
            t = "";
            for (int k = 0; k < 16; k = k + 1) if (sim_col[k] != 0) t = {t, $sformatf(" %0d:%0d", k, sim_col[k])};
            if (t != "") $display("SJCOL%s", t);
        end
        for (int k = 0; k < 16; k = k + 1) sim_col[k] <= 0;
    end
end
`endif

wire [7:0] rom_dec = crypt_id == 8'd2 ? sega_315_5018_0_o.dout : sega_decrypt_0_o.dout;

logic [7:0] m_di;
always_comb begin
    m_di = 8'hFF;                               // interrupt acknowledge: FF (RST 38)
    if (m_mreq) begin
        m_di = 8'h00;
        if (sel_rom) m_di = rom_dec;
        else if (sel_wram) m_di = pr_o[0].a_q;
        else if (sel_fgv) m_di = pr_o[6].a_q;
        else if (sel_spr) m_di = pr_o[5].a_q;
        else if (sel_pal) m_di = pr_o[4].a_q;
        else if (sel_reg) m_di = pr_o[10].a_q;
        else if (sel_bg3) m_di = pr_o[9].a_q;
        else if (sel_bg2) m_di = pr_o[8].a_q;
        else if (sel_bg1) m_di = pr_o[7].a_q;
        else if (sel_rad) m_di = pr_o[3].a_q;
        else if (sel_io) begin
            case (ma[2:0])
                3'd0: m_di = in_ports[7:0];
                3'd1: m_di = in_ports[15:8];
                3'd2: m_di = in_ports[23:16];
                3'd4: m_di = in_ports[31:24];
                3'd5: m_di = in_ports[39:32];
                default: m_di = 8'h00;          // d003: debug port, reads 0
            endcase
        end
    end
end

assign rom0_a = rb_main[16:0] + {2'b00, ma[14:0]};

assign sega_decrypt_0_i.chip = crypt_id == 8'd1 ? 5'd28 : 5'd0;
assign sega_decrypt_0_i.op   = m_m1;
assign sega_decrypt_0_i.a    = ma;
assign sega_decrypt_0_i.din  = rom0_d;

assign sega_315_5018_0_i.src  = rom0_d;
assign sega_315_5018_0_i.addr = ma;
assign sega_315_5018_0_i.m1   = m_m1;

`ifdef VERILATOR
assign z80_0_i.reset_n = !reset && !sim_pl;       // sim preload: main CPU held
`else
assign z80_0_i.reset_n = !reset;
`endif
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
wire        s_m1   = !z80_2_o.m1_n;
wire        s_io   = !z80_2_o.iorq_n && z80_2_o.m1_n;
wire        s_ack  = !z80_2_o.iorq_n && !z80_2_o.m1_n;
wire        s_rom  = sa[15:13] == 3'b000;
wire        s_ram  = sa[15:10] == 6'b010000;
wire        s_hi   = sfb && sa[15:12] == 4'hF;
wire        s_sn1  = sa == 16'h8000;
wire        s_sn2  = sa == 16'h9000;
wire        s_sn3  = sa == 16'hA000;
wire        s_vol  = sa == 16'hD000;
wire        s_en   = sa == 16'hE000;
wire        s_pio  = s_io && sa[7:2] == 6'd0;
wire        s_ctc  = s_io && sa[7:2] == 6'd2;

logic swr_done, siow_done;
wire  s_wstb   = s_mreq && s_wr && !swr_done;
wire  s_iowstb = s_io && s_wr && !siow_done;
always_ff @(posedge clk) begin
    swr_done  <= s_mreq && s_wr;
    siow_done <= s_io && s_wr;
end

// interrupt acknowledge and RETI snoop (daisy chain): inta = first clock of M1 + IORQ; RETI = ED 4D fetched as
// opcodes (ED after CB, or CB after DD / FD, is not a prefix start)
logic [7:0] s_di;
logic       s_ack_d, opf_d, pf_ed, pf_cb, pf_ix, s_reti;
logic [7:0] opc;
wire        opf    = s_m1 && s_mreq && s_rd;
wire        s_inta = s_ack && !s_ack_d;

always_ff @(posedge clk) begin
    s_ack_d <= s_ack;
    opf_d   <= opf;
    s_reti  <= 1'b0;
    if (opf) opc <= s_di;
    if (opf_d && !opf) begin
        if (pf_ed) begin
            s_reti <= opc == 8'h4D;
            pf_ed  <= 1'b0;
            pf_ix  <= 1'b0;
        end else if (pf_cb) begin
            pf_cb <= 1'b0;
            pf_ix <= 1'b0;
        end else begin
            pf_ed <= opc == 8'hED;
            pf_cb <= opc == 8'hCB && !pf_ix;
            pf_ix <= opc == 8'hDD || opc == 8'hFD;
        end
    end
    if (reset) begin
        pf_ed <= 1'b0;
        pf_cb <= 1'b0;
        pf_ix <= 1'b0;
    end
end

always_comb begin
    s_di = 8'hFF;
    if (s_mreq) begin
        s_di = 8'h00;
        if (s_rom) s_di = rom1_d;
        else if (s_ram) s_di = sfb ? pr_o[15].a_q : pr_o[2].a_q;
        else if (s_hi) s_di = pr_o[2].a_q;
    end else if (s_ack) begin
        if (z80ctc_0_o.ack_oe) s_di = z80ctc_0_o.ack_vector;
        else if (z80pio_0_o.ack_oe) s_di = z80pio_0_o.ack_vector;
    end else if (s_pio) s_di = z80pio_0_o.dout;
    else if (s_ctc) s_di = z80ctc_0_o.dout;
end

assign z80_2_i.reset_n = !reset;
assign z80_2_i.ce      = sce;
assign z80_2_i.wait_n  = 1'b1;
assign z80_2_i.int_n   = z80ctc_0_o.int_n && z80pio_0_o.int_n;
assign z80_2_i.nmi_n   = 1'b1;
assign z80_2_i.di      = s_di;

assign z80ctc_0_i.reset_n = !reset;
assign z80ctc_0_i.ce      = sce;
assign z80ctc_0_i.wr_stb  = s_iowstb && s_ctc;
assign z80ctc_0_i.wsel    = sa[1:0];
assign z80ctc_0_i.wdata   = z80_2_o.dout;
assign z80ctc_0_i.rsel    = sa[1:0];
assign z80ctc_0_i.trg     = {2'b00, z80ctc_0_o.zc_to[0], 1'b0};
assign z80ctc_0_i.trg_en  = run;
assign z80ctc_0_i.inta    = s_inta;
assign z80ctc_0_i.reti    = s_reti;
assign z80ctc_0_i.iei_n   = 1'b0;               // top of the chain

assign z80pio_0_i.reset   = reset;
assign z80pio_0_i.cs      = s_pio;
assign z80pio_0_i.wr      = s_iowstb && s_pio;
assign z80pio_0_i.ba_sel  = sa[1];
assign z80pio_0_i.cd_sel  = sa[0];
assign z80pio_0_i.din     = z80_2_o.dout;
assign z80pio_0_i.pa_in   = snd_latch;
assign z80pio_0_i.pb_in   = 8'hFF;
assign z80pio_0_i.astb_n  = astb_cnt == 4'd0;
assign z80pio_0_i.bstb_n  = 1'b1;
assign z80pio_0_i.iei_n   = !z80ctc_0_o.ieo;   // below the CTC
assign z80pio_0_i.inta    = s_inta;
assign z80pio_0_i.reti    = s_reti;

assign sn76489_0_i.rst  = reset;
assign sn76489_0_i.ce   = sce;
assign sn76489_0_i.wr_n = !(s_mreq && s_wr);
assign sn76489_0_i.cs_n = !s_sn1;
assign sn76489_0_i.din  = z80_2_o.dout;

assign sn76489_1_i.rst  = reset;
assign sn76489_1_i.ce   = sce;
assign sn76489_1_i.wr_n = !(s_mreq && s_wr);
assign sn76489_1_i.cs_n = !s_sn2;
assign sn76489_1_i.din  = z80_2_o.dout;

assign sn76489_2_i.rst  = reset;
assign sn76489_2_i.ce   = sce;
assign sn76489_2_i.wr_n = !(s_mreq && s_wr);
assign sn76489_2_i.cs_n = !s_sn3;
assign sn76489_2_i.din  = z80_2_o.dout;

// DAC: ZC/TO 2 steps a 16-byte waveform; the PROM byte is read through the sound ROM port in the
// clock after a CPU clock enable (the CPU next samples its data bus 20+ clocks later)
logic [3:0] dac_cnt, dac_idx, dac_vol;
logic       dac_pend, dac_rd_d, dac_en;
logic [7:0] dac_val;
wire        dac_rd = dac_pend && s_tick_d;

always_ff @(posedge clk) begin
    dac_rd_d <= dac_rd;
    if (dac_rd_d) dac_val <= rom1_d;
    if (dac_rd) dac_pend <= 1'b0;
    if (z80ctc_0_o.zc_to[2]) begin
        dac_pend <= 1'b1;
        dac_idx  <= dac_cnt;
        dac_cnt  <= dac_cnt + 4'd1;
    end
    if (s_wstb && s_vol) dac_vol <= z80_2_o.dout[3:0];
    if (s_wstb && s_en)  dac_en  <= z80_2_o.dout[0];
    if (reset) begin
        dac_cnt  <= 4'd0;
        dac_pend <= 1'b0;
        dac_val  <= 8'h80;
        dac_vol  <= 4'd15;
        dac_en   <= 1'b1;
    end
end

assign rom1_a = dac_rd ? rb_dac[16:0] + {13'd0, dac_idx} : rb_snd[16:0] + {4'd0, sa[12:0]};

//--------------------------------------------------------------------------- audio

// SN76489A: 0..1020 per chip = full scale 1.0, x 0.5 -> x 16 (32768 x 0.5 / 1020). DAC: (v - 128) / 128 x 0.05 x vol / 15
// x 32768 = (v - 128) x vol x 0.8533 (x 874 / 1024)
wire signed [12:0] sn_sum = $signed({2'b00, sn76489_0_o.sound}) + $signed({2'b00, sn76489_1_o.sound}) +
                            $signed({2'b00, sn76489_2_o.sound});
wire signed  [8:0] dac_s  = $signed({1'b0, dac_val}) - 9'sd128;
wire signed [13:0] dac_v  = dac_s * $signed({1'b0, dac_vol});
wire signed [24:0] dac_p  = dac_v * $signed(11'sd874);
wire signed [18:0] mix    = {{2{sn_sum[12]}}, sn_sum, 4'd0} + (dac_en ? {{4{dac_p[24]}}, dac_p[24:10]} : 19'sd0);

always_ff @(posedge clk) begin
    if (mix > 19'sh07FFF) audio <= 16'sh7FFF;
    else if (mix < 19'sh78000) audio <= 16'sh8000;
    else audio <= mix[15:0];
    if (reset) audio <= 16'sd0;
end

//--------------------------------------------------------------------------- video

logic  [6:0] v_spr_a;
logic [10:0] v_fv_a, v_b1_a, v_b2_a, v_b3_a, ka_a, kb_a;
logic  [5:0] v_rg_a;
logic  [9:0] v_rd_a, sl_wa, sl_ra, cl_wa, cl_ra;
logic  [8:0] v_pal_a, cl_wd;
logic [13:0] sc_wa, sc_ra;
logic  [7:0] sc_wd, ka_d, kb_d, sl_wd;
logic        sc_we, ka_we, kb_we, sl_we, cl_we;

// hiscore: 8000-8fff on block 0 port B; 9000-97ff on block 6 port A while the CPUs are held (pause)
wire        hs_vram = hs_address[15:11] == 5'b10010;
wire        a6_hs   = pause;
wire [10:0] a6_addr = a6_hs ? hs_address[10:0] : ma[10:0];
wire  [7:0] a6_d    = a6_hs ? hs_data_in : z80_0_o.dout;
wire        a6_we   = a6_hs ? hs_write && hs_vram : m_wstb && sel_fgv;

assign hs_data_out = hs_vram ? pr_o[6].a_q : pr_o[0].b_q;

always_comb begin
    pr_i = '0;
    pr_i[0].a_addr = {4'd0, ma[11:0]};
    pr_i[0].a_d    = z80_0_o.dout;
    pr_i[0].a_we   = m_wstb && sel_wram;
    pr_i[0].b_addr = {4'd0, hs_address[11:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write && hs_address[15:12] == 4'h8;

    pr_i[1].a_addr = {2'd0, sc_wa};
    pr_i[1].a_d    = sc_wd;
    pr_i[1].a_we   = sc_we;
    pr_i[1].b_addr = {2'd0, sc_ra};

    pr_i[2].a_addr = sfb ? {4'd0, sa[11:0]} : {6'd0, sa[9:0]};
    pr_i[2].a_d    = z80_2_o.dout;
    pr_i[2].a_we   = s_wstb && (sfb ? s_hi : s_ram);

    pr_i[3].a_addr = {6'd0, ma[9:0]};
    pr_i[3].a_d    = z80_0_o.dout;
    pr_i[3].a_we   = m_wstb && sel_rad;
    pr_i[3].b_addr = {6'd0, v_rd_a};

    pr_i[4].a_addr = {7'd0, ma[8:0]};
    pr_i[4].a_d    = z80_0_o.dout;
    pr_i[4].a_we   = m_wstb && sel_pal;
    pr_i[4].b_addr = {7'd0, v_pal_a};

    pr_i[5].a_addr = {9'd0, ma[6:0]};
    pr_i[5].a_d    = z80_0_o.dout;
    pr_i[5].a_we   = m_wstb && sel_spr;
    pr_i[5].b_addr = {9'd0, v_spr_a};

    pr_i[6].a_addr = {5'd0, a6_addr};
    pr_i[6].a_d    = a6_d;
    pr_i[6].a_we   = a6_we;
    pr_i[6].b_addr = {5'd0, v_fv_a};

    pr_i[7].a_addr = {5'd0, ma[10:0]};
    pr_i[7].a_d    = z80_0_o.dout;
    pr_i[7].a_we   = m_wstb && sel_bg1;
    pr_i[7].b_addr = {5'd0, v_b1_a};

    pr_i[8].a_addr = {5'd0, ma[10:0]};
    pr_i[8].a_d    = z80_0_o.dout;
    pr_i[8].a_we   = m_wstb && sel_bg2;
    pr_i[8].b_addr = {5'd0, v_b2_a};

    pr_i[9].a_addr = {5'd0, ma[10:0]};
    pr_i[9].a_d    = z80_0_o.dout;
    pr_i[9].a_we   = m_wstb && sel_bg3;
    pr_i[9].b_addr = {5'd0, v_b3_a};

    pr_i[10].a_addr = {10'd0, ma[5:0]};
    pr_i[10].a_d    = z80_0_o.dout;
    pr_i[10].a_we   = m_wstb && sel_reg;
    pr_i[10].b_addr = {10'd0, v_rg_a};

    pr_i[11].a_addr = {5'd0, ka_a};
    pr_i[11].a_d    = ka_d;
    pr_i[11].a_we   = ka_we;
    pr_i[11].b_addr = {5'd0, kb_a};
    pr_i[11].b_d    = kb_d;
    pr_i[11].b_we   = kb_we;

    pr_i[12].a_addr = {6'd0, cl_wa};
    pr_i[12].a_d    = cl_wd[7:0];
    pr_i[12].a_we   = cl_we;
    pr_i[12].b_addr = {6'd0, cl_ra};

    pr_i[13].a_addr = {6'd0, cl_wa};
    pr_i[13].a_d    = {7'd0, cl_wd[8]};
    pr_i[13].a_we   = cl_we;
    pr_i[13].b_addr = {6'd0, cl_ra};

    pr_i[14].a_addr = {6'd0, sl_wa};
    pr_i[14].a_d    = sl_wd;
    pr_i[14].a_we   = sl_we;
    pr_i[14].b_addr = {6'd0, sl_ra};

    pr_i[15].a_addr = {6'd0, sa[9:0]};
    pr_i[15].a_d    = z80_2_o.dout;
    pr_i[15].a_we   = s_wstb && sfb && s_ram;
`ifdef VERILATOR
    if (sim_pl && !reset && sim_pl_n < 9920) begin : pl
        int o, b;
        logic [15:0] a;
        o = sim_pl_n;
        if (o < 64)        begin b = 10; a = 16'(o); end
        else if (o < 576)  begin b = 4;  a = 16'(o - 64); end
        else if (o < 704)  begin b = 5;  a = 16'(o - 576); end
        else if (o < 2752) begin b = 6;  a = 16'(o - 704); end
        else if (o < 4800) begin b = 7;  a = 16'(o - 2752); end
        else if (o < 6848) begin b = 8;  a = 16'(o - 4800); end
        else if (o < 8896) begin b = 9;  a = 16'(o - 6848); end
        else               begin b = 3;  a = 16'(o - 8896); end
        pr_i[b].a_addr = a;
        pr_i[b].a_d    = 8'(sim_pl_img[o]);
        pr_i[b].a_we   = 1'b1;
    end
`endif
end

assign rows_req[7:1]  = 7'd0;
assign rows_addr[7:1] = '0;

senjyo_video #(.LEAD(3)) video
(
    .clk(clk), .reset(reset),
    .ph(ph), .hc(hc), .vc(vc),
    .flip(flip_g ^ crt_flip), .is_senjyo(is_sj), .sfb(sfb), .bg3_big(bg3_big),
    .sx1(sx1), .sx2(sf_bg2x ? sx1 : sx2), .sx3(sx3), .sy1(sy1), .sy2(sy2), .sy3(sy3), .stripes(stripes),
    .base_fg(rb_fg[19:0]), .base_bg1(rb_bg1[19:0]), .base_bg2(rb_bg2[19:0]), .base_bg3(rb_bg3[19:0]),
    .base_spr(rb_spr[19:0]),
    .h_adj(h_adj), .v_adj(v_adj),
    .spr_a(v_spr_a), .spr_q(pr_o[5].b_q),
    .fv_a(v_fv_a), .fv_q(pr_o[6].b_q),
    .b1_a(v_b1_a), .b1_q(pr_o[7].b_q),
    .b2_a(v_b2_a), .b2_q(pr_o[8].b_q),
    .b3_a(v_b3_a), .b3_q(pr_o[9].b_q),
    .rg_a(v_rg_a), .rg_q(pr_o[10].b_q),
    .rd_a(v_rd_a), .rd_q(pr_o[3].b_q),
    .pal_a(v_pal_a), .pal_q(pr_o[4].b_q),
    .sc_wa(sc_wa), .sc_wd(sc_wd), .sc_we(sc_we), .sc_ra(sc_ra), .sc_q(pr_o[1].b_q),
    .ka_a(ka_a), .ka_d(ka_d), .ka_we(ka_we), .ka_q(pr_o[11].a_q),
    .kb_a(kb_a), .kb_d(kb_d), .kb_we(kb_we), .kb_q(pr_o[11].b_q),
    .sl_wa(sl_wa), .sl_wd(sl_wd), .sl_we(sl_we), .sl_ra(sl_ra), .sl_q(pr_o[14].b_q),
    .cl_wa(cl_wa), .cl_wd(cl_wd), .cl_we(cl_we), .cl_ra(cl_ra), .cl_q({pr_o[13].b_q[0], pr_o[12].b_q}),
    .row_req(rows_req[0]), .row_addr(rows_addr[0]), .row_gnt(rows_gnt[0]), .row_rdy(rows_rdy[0]), .row_q(rows_q),
    .ce_pix(ce_pix), .video_r(video_r), .video_g(video_g), .video_b(video_b),
    .video_hs(video_hs), .video_vs(video_vs), .video_hblank(video_hblank), .video_vblank(video_vblank)
);

endmodule
