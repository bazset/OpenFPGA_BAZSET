//============================================================================
//
//  sonson_board.sv - Capcom Son Son board 84601 A / B (Capcom6809 variant 4)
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
//  Based on MAME capcom/sonson.cpp (Mirko Buffoni, BSD-3-Clause)
//
//============================================================================

module sonson_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic [167:0] rom_base,

    input  logic [47:0] in_ports,

    output chip_pool_pkg::m6809_i_t    m6809_0_i,
    input  chip_pool_pkg::m6809_o_t    m6809_0_o,
    output chip_pool_pkg::m6809_i_t    m6809_1_i,
    input  chip_pool_pkg::m6809_o_t    m6809_1_o,
    output chip_pool_pkg::ay8910_i_t   ay8910_0_i,
    input  chip_pool_pkg::ay8910_o_t   ay8910_0_o,
    output chip_pool_pkg::ay8910_i_t   ay8910_1_i,
    input  chip_pool_pkg::ay8910_o_t   ay8910_1_o,

    output logic [16:0] rom0_a,
    input  logic  [7:0] rom0_d,
    output logic [16:0] rom1_a,
    input  logic  [7:0] rom1_d,
    output logic  [9:0] rom2_a,
    input  logic  [7:0] rom2_d,
    output logic  [9:0] rom3_a,
    input  logic  [7:0] rom3_d,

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

wire [6:0][23:0] rb = rom_base;           // 0 MAIN, 1 SND, 2 PROM, 3 CHR, 4 (none), 5 SPR

// PROM block: 00 palette {G, B}, 20 palette {x, R}, 40 char lookup, 140 sprite lookup, 240 unused
localparam logic [9:0] P_GB = 10'h000, P_R = 10'h020, P_CLUT = 10'h040, P_SLUT = 10'h140;

//--------------------------------------------------------------------------- clocks (CLK_SYS 48 MHz, 12 MHz board)

logic [4:0] cdiv;
always_ff @(posedge clk) cdiv <= reset ? 5'd0 : cdiv + 5'd1;
wire run = !pause;
wire c6m0 = cdiv[2:0] == 3'd0 && run;     // 6 MHz: main HD68B09P EXTAL (E 1.5 MHz)
wire c6m1 = cdiv[2:0] == 3'd4 && run;     // 6 MHz: sound HD68B09P EXTAL
wire ace  = cdiv == 5'd18 && run;         // 1.5 MHz: AY-3-8910

wire lstart = cv_o.ce_pix && cv_o.hc == 10'd0;

//--------------------------------------------------------------------------- main CPU

wire [15:0] ma    = m6809_0_o.a;
wire  [7:0] mdo   = m6809_0_o.dout;
wire        m_wr  = m6809_0_o.drive && !m6809_0_o.rw && m6809_0_o.e;
wire        m_ack = !m6809_0_o.ba && m6809_0_o.bs;

wire sel_ram = ma[15:12] == 4'h0;                            // 0000-0fff
wire sel_vid = ma[15:11] == 5'b00010;                        // 1000-13ff video, 1400-17ff colour
wire sel_spr = ma[15:7]  == 9'h040;                          // 2000-207f (sprites 2020-207f)
wire sel_io  = ma[15:5]  == 11'h180;                         // 3000-301f
wire sel_rom = ma[15:14] != 2'b00;                           // 4000-ffff

logic [7:0] scroll_r, snd_latch, q259;
always_ff @(posedge clk) begin
    if (m_wr && sel_io) begin
        if (ma[4:0] == 5'h00) scroll_r <= mdo;
        if (ma[4:0] == 5'h10) snd_latch <= mdo;
        if (ma[4:3] == 2'b11) q259[ma[2:0]] <= mdo[0];       // 3018-301f LS259 A9
    end
    if (reset) begin
        scroll_r <= 8'd0; snd_latch <= 8'd0; q259 <= 8'd0;
    end
end
wire flip_g = !q259[0];                                      // Q0 flip (inverted)

logic [7:0] in_d;
always_comb begin
    case (ma[2:0])
        3'd2:    in_d = in_ports[15:8];                      // 3002 P1
        3'd3:    in_d = in_ports[23:16];                     // 3003 P2
        3'd4:    in_d = in_ports[7:0];                       // 3004 SYSTEM
        3'd5:    in_d = in_ports[31:24];                     // 3005 DSW1
        3'd6:    in_d = in_ports[39:32];                     // 3006 DSW2
        default: in_d = 8'hFF;
    endcase
end

logic [7:0] m_di;
always_comb begin
    if (sel_ram)      m_di = pr_o[0].a_q;
    else if (sel_vid) m_di = pr_o[1].a_q;
    else if (sel_spr) m_di = pr_o[2].a_q;
    else if (sel_io)  m_di = in_d;
    else if (sel_rom) m_di = rom0_d;
    else              m_di = 8'hFF;
end

wire [23:0] m_rom = rb[0] + {8'd0, ma} - 24'h004000;
assign rom0_a = m_rom[16:0];

logic m_irq;
always_ff @(posedge clk) begin
    if (lstart && cv_o.vc == 9'd248) m_irq <= 1'b1;          // vblank
    if (m_ack) m_irq <= 1'b0;
    if (reset) m_irq <= 1'b0;
end

assign m6809_0_i.reset_n   = !reset;
assign m6809_0_i.halt_n    = 1'b1;
assign m6809_0_i.cen4      = c6m0;
assign m6809_0_i.e         = 1'b0;
assign m6809_0_i.q         = 1'b0;
assign m6809_0_i.irq_n     = !m_irq;
assign m6809_0_i.firq_n    = 1'b1;
assign m6809_0_i.nmi_n     = 1'b1;
assign m6809_0_i.mrdy      = 1'b1;
assign m6809_0_i.dmabreq_n = 1'b1;
assign m6809_0_i.tsc       = 1'b0;
assign m6809_0_i.d         = m_di;

//--------------------------------------------------------------------------- sound CPU (HD68B09P) + 2 x AY-3-8910

wire [15:0] sa    = m6809_1_o.a;
wire  [7:0] sdo   = m6809_1_o.dout;
wire        s_on  = m6809_1_o.drive && m6809_1_o.e;
wire        s_wr  = s_on && !m6809_1_o.rw;
wire        s_ack = !m6809_1_o.ba && m6809_1_o.bs;
wire        s_ram = sa[15:11] == 5'b00000;                   // 0000-07ff
wire        s_ay0 = s_wr && sa[15:13] == 3'b001;             // 2000-2001
wire        s_ay1 = s_wr && sa[15:13] == 3'b010;             // 4000-4001
wire        s_lat = sa[15:13] == 3'b101;                     // a000
wire        s_rom = sa[15:13] == 3'b111;                     // e000-ffff

logic [7:0] s_di;
always_comb begin
    if (s_ram)      s_di = pr_o[3].a_q;
    else if (s_lat) s_di = snd_latch;
    else if (s_rom) s_di = rom1_d;
    else            s_di = 8'hFF;
end

wire [23:0] s_rom_a = rb[1] + {11'd0, sa[12:0]};
assign rom1_a = s_rom_a[16:0];

// IRQ 4 per frame from the V counter (#unverified: no schematic);
// FIRQ on the rising edge of LS259 Q1; each held until its vector fetch
logic s_irq, s_firq, q1_d;
always_ff @(posedge clk) begin
    q1_d <= q259[1];
    if (lstart && cv_o.vc[5:0] == 6'd32) s_irq <= 1'b1;
    if (q259[1] && !q1_d) s_firq <= 1'b1;
    if (s_ack && sa[3:1] == 3'b100) s_irq  <= 1'b0;          // fff8
    if (s_ack && sa[3:1] == 3'b011) s_firq <= 1'b0;          // fff6
    if (reset) begin
        s_irq  <= 1'b0;
        s_firq <= 1'b0;
    end
end

assign m6809_1_i.reset_n   = !reset;
assign m6809_1_i.halt_n    = 1'b1;
assign m6809_1_i.cen4      = c6m1;
assign m6809_1_i.e         = 1'b0;
assign m6809_1_i.q         = 1'b0;
assign m6809_1_i.irq_n     = !s_irq;
assign m6809_1_i.firq_n    = !s_firq;
assign m6809_1_i.nmi_n     = 1'b1;
assign m6809_1_i.mrdy      = 1'b1;
assign m6809_1_i.dmabreq_n = 1'b1;
assign m6809_1_i.tsc       = 1'b0;
assign m6809_1_i.d         = s_di;

assign ay8910_0_i.rst    = reset;
assign ay8910_0_i.ce     = ace;
assign ay8910_0_i.sel    = 1'b1;
assign ay8910_0_i.bdir   = s_ay0;
assign ay8910_0_i.bc2    = 1'b1;
assign ay8910_0_i.bc1    = s_ay0 && !sa[0];                  // 2000 address, 2001 data
assign ay8910_0_i.din    = sdo;
assign ay8910_0_i.ioa_in = 8'hFF;
assign ay8910_0_i.iob_in = 8'hFF;
assign ay8910_0_i.ym     = 1'b0;

assign ay8910_1_i.rst    = reset;
assign ay8910_1_i.ce     = ace;
assign ay8910_1_i.sel    = 1'b1;
assign ay8910_1_i.bdir   = s_ay1;
assign ay8910_1_i.bc2    = 1'b1;
assign ay8910_1_i.bc1    = s_ay1 && !sa[0];
assign ay8910_1_i.din    = sdo;
assign ay8910_1_i.ioa_in = 8'hFF;
assign ay8910_1_i.iob_in = 8'hFF;
assign ay8910_1_i.ym     = 1'b0;

// two AYs (legacy output, -12288..36864 each) summed, DC centred, / 4
wire signed [19:0] snd_sum = $signed({{2{ay8910_0_o.mix[17]}}, ay8910_0_o.mix}) +
                             $signed({{2{ay8910_1_o.mix[17]}}, ay8910_1_o.mix}) - 20'sd24576;
always_ff @(posedge clk) audio <= snd_sum[17:2];

//--------------------------------------------------------------------------- video: line scanner (items for the engine)

// screen x = raster x - 8 (visible 8-247). Per line: characters (32 x 32, opaque; rows 5-31 scrolled), then sprites 23..0
// (sprite 0 on top; wrap-around at 256)
localparam logic [3:0] SC_IDLE = 4'd0, CH_A = 4'd1, CH_B = 4'd2, CH_C = 4'd3, CH_P = 4'd4, SP_A = 4'd5, SP_B = 4'd6,
                       SP_C = 4'd7, SP_D = 4'd8, SP_E = 4'd9, SP_F = 4'd10, SP_P0 = 4'd11, SP_P1 = 4'd12,
                       SC_EOL = 4'd13;
logic [3:0] sc;
logic [7:0] y;
logic [4:0] k;                            // char column 0..30 / sprite 23..0
logic [7:0] t_code, t_col, o0, o1, o2, o3;

wire  [7:0] ch_sc  = (y[7:3] >= 5'd5) ? scroll_r : 8'd0;
wire  [7:0] m0     = 8'd8 + ch_sc;
wire  [4:0] ccol   = m0[7:3] + k;
wire  [9:0] ch_a   = {y[7:3], ccol};
wire  [9:0] ch_code = {t_col[1:0], t_code};

wire  [7:0] sp_o   = y - o0;
wire        sp_in  = sp_o < 8'd16;
wire        sp_f   = o1[6];                                  // data order mirrored: drawn unflipped when bit 6 = 1
wire        sp_fy  = !o1[7];
wire signed [10:0] sp_x = (o3 < 8'd248) ? $signed({3'b000, o3}) - 11'sd8 : $signed({3'b000, o3}) - 11'sd264;

always_comb begin
    pr_i = '0;
    // B0 work RAM 0000-0fff: A = main CPU, B = hiscore
    pr_i[0].a_addr = {4'd0, ma[11:0]};
    pr_i[0].a_d    = mdo;
    pr_i[0].a_we   = m_wr && sel_ram;
    pr_i[0].b_addr = {4'd0, hs_address[11:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write;
    // B1 video 000-3ff / colour 400-7ff
    pr_i[1].a_addr = {5'd0, ma[10:0]};
    pr_i[1].a_d    = mdo;
    pr_i[1].a_we   = m_wr && sel_vid;
    pr_i[1].b_addr = {5'd0, sc != CH_A, ch_a};
    // B2 sprite RAM 2020-207f (at 020-07f)
    pr_i[2].a_addr = {9'd0, ma[6:0]};
    pr_i[2].a_d    = mdo;
    pr_i[2].a_we   = m_wr && sel_spr;
    pr_i[2].b_addr = {9'd0, 7'h20 + {k, 2'd0} + (sc == SP_A ? 7'd0 : sc == SP_B ? 7'd1 : sc == SP_C ? 7'd2 : 7'd3)};
    // B3 sound RAM 0000-07ff
    pr_i[3].a_addr = {5'd0, sa[10:0]};
    pr_i[3].a_d    = sdo;
    pr_i[3].a_we   = s_wr && s_ram;
end

assign hs_data_out = pr_o[0].b_q;

capvid_pkg::item_t it_c;
capvid_pkg::raster_t r_c;
capvid_pkg::mode_t [7:0] md_c;
always_comb begin
    it_c = '0;
    if (sc == CH_P) begin
        // 8 x 8 2bpp planar through mode 0 (16 x 16 3bpp planar, top plane zero): byte 8 x code + r
        it_c.mode    = 3'd0;
        it_c.code    = {5'd0, ch_code[9:2]};
        it_c.col     = {1'b0, ch_code[1]};
        it_c.row     = {1'b0, ch_code[0], y[2:0]};
        it_c.x       = $signed({3'b000, k, 3'd0}) - $signed({8'd0, m0[2:0]});
        it_c.pal     = {3'd0, t_col[7:2]};
        it_c.layer   = 3'd1;
        it_c.tr_mask = 16'h0000;
    end else begin                        // SP_P0 / SP_P1
        it_c.mode    = 3'd1;
        it_c.code    = {4'd0, o1[5], o2};
        it_c.row     = {1'b0, sp_fy ? ~sp_o[3:0] : sp_o[3:0]};
        it_c.col     = {1'b0, (sc == SP_P1) ^ sp_f};
        it_c.flipx   = sp_f;
        it_c.x       = sp_x + (sc == SP_P1 ? 11'sd8 : 11'sd0);
        it_c.pal     = {4'd0, o1[4:0]};
        it_c.layer   = 3'd2;
        it_c.tr_mask = 16'h0001;
    end
end

assign cv_i.it       = it_c;
assign cv_i.r        = r_c;
assign cv_i.modes    = md_c;
assign cv_i.flip     = flip_g;
assign cv_i.it_valid = sc == CH_P || sc == SP_P0 || sc == SP_P1;
assign cv_i.it_eol   = sc == SC_EOL;

always_ff @(posedge clk) begin
    case (sc)
        SC_IDLE: if (cv_o.scan_go) begin
            y  <= cv_o.scan_y[7:0];
            k  <= 5'd0;
            sc <= CH_A;
        end
        CH_A: sc <= CH_B;
        CH_B: begin t_code <= pr_o[1].b_q; sc <= CH_C; end
        CH_C: begin t_col  <= pr_o[1].b_q; sc <= CH_P; end
        CH_P: if (cv_o.it_ready) begin
            if (k == 5'd30) begin
                k  <= 5'd23;
                sc <= SP_A;
            end else begin
                k  <= k + 5'd1;
                sc <= CH_A;
            end
        end
        SP_A: sc <= SP_B;
        SP_B: begin o0 <= pr_o[2].b_q; sc <= SP_C; end
        SP_C: begin o1 <= pr_o[2].b_q; sc <= SP_D; end
        SP_D: begin o2 <= pr_o[2].b_q; sc <= SP_E; end
        SP_E: begin o3 <= pr_o[2].b_q; sc <= SP_F; end
        SP_F: if (sp_in) sc <= SP_P0;
              else begin
                  k  <= k - 5'd1;
                  sc <= (k == 5'd0) ? SC_EOL : SP_A;
              end
        SP_P0: if (cv_o.it_ready) sc <= SP_P1;
        SP_P1: if (cv_o.it_ready) begin
            k  <= k - 5'd1;
            sc <= (k == 5'd0) ? SC_EOL : SP_A;
        end
        default: sc <= SC_IDLE;           // SC_EOL
    endcase
    if (reset) sc <= SC_IDLE;
end

//--------------------------------------------------------------------------- engine set-up

always_comb begin
    r_c.htot   = 10'd384;
    r_c.hvis   = 10'd240;
    r_c.hs0    = 10'd290;
    r_c.hs1    = 10'd318;
    r_c.vtot   = 9'd282;
    r_c.vs     = 9'd8;
    r_c.ve     = 9'd248;
    r_c.vs0    = 9'd260;
    r_c.vs1    = 9'd263;
    r_c.vmir   = 9'd255;
    r_c.pixdiv = 4'd8;
    md_c       = '0;
    md_c[0].fmt    = capvid_pkg::FMT_T16X3;                  // chars: planes {zero, 2000, 0000}
    md_c[0].base   = {1'b0, rb[3]} + 25'h0004000;
    md_c[0].stride = 25'h1FFE000;                            // -0x2000
    md_c[1].fmt    = capvid_pkg::FMT_T16X3;                  // sprites: planes {8000, 4000, 0000}
    md_c[1].base   = {1'b0, rb[5]} + 25'h0008000;
    md_c[1].stride = 25'h1FFC000;                            // -0x4000
end

//--------------------------------------------------------------------------- colour: lookup PROMs -> palette PROMs

// pix = {layer, pal, pen}: 1 chars (lookup 40 + pal x 4 + pen -> colours 0-15), 2 sprites (lookup 140 + pal x 8 + pen
// -> colours 16-31). DAC per 4-bit gun: 2.2K / 1K / 470 / 220 weights (#unverified: no schematic)
wire  [2:0] p_lay = cv_o.pix[15:13];
wire  [8:0] p_pal = cv_o.pix[12:4];
wire  [3:0] p_pen = cv_o.pix[3:0];
wire  [9:0] lut_a = (p_lay == 3'd2) ? P_SLUT + {2'd0, p_pal[4:0], p_pen[2:0]} : P_CLUT + {2'd0, p_pal[5:0], p_pen[1:0]};
wire  [4:0] col_i = {p_lay == 3'd2, rom2_d[3:0]};

always_comb begin
    rom2_a = lut_a;
    rom3_a = P_R;
    if (cv_o.ph == 4'd3) begin
        rom2_a = P_GB | {5'd0, col_i};
        rom3_a = P_R  | {5'd0, col_i};
    end
end

function automatic logic [7:0] dac(input logic [3:0] v);
    dac = (v[0] ? 8'h0E : 8'h00) + (v[1] ? 8'h1F : 8'h00) + (v[2] ? 8'h43 : 8'h00) + (v[3] ? 8'h8F : 8'h00);
endfunction

logic [3:0] cr, cg, cb;
logic       c_on;
always_ff @(posedge clk) begin
    if (cv_o.ph == 4'd4) begin
        cg   <= rom2_d[7:4];
        cb   <= rom2_d[3:0];
        cr   <= rom3_d[3:0];
        c_on <= p_lay != 3'd0;
    end
    if (cv_o.ce_pix) begin
        video_r      <= (c_on && !cv_o.pix_hb && !cv_o.pix_vb) ? dac(cr) : 8'd0;
        video_g      <= (c_on && !cv_o.pix_hb && !cv_o.pix_vb) ? dac(cg) : 8'd0;
        video_b      <= (c_on && !cv_o.pix_hb && !cv_o.pix_vb) ? dac(cb) : 8'd0;
        video_hblank <= cv_o.pix_hb;
        video_vblank <= cv_o.pix_vb;
        video_hs     <= cv_o.pix_hs;
        video_vs     <= cv_o.pix_vs;
    end
end

endmodule
