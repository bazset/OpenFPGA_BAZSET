//============================================================================
//
//  lvcards_board.sv - Tehkan Lovely Cards board (TehkanZ80 variant 11: lvcards, lvcardsa, lvpoker, ponttehk)
//  Copyright (C) 2026 Rodimus
//  Based on MAME lvcards.cpp (BSD-3-Clause)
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
//  #unverified (no schematic): every clock and the raster. clk = 36.864 MHz (clock set 3): Z80 4.608 MHz = clk / 8,
//  AY-3-8910 1.536 MHz = clk / 24, pixel 6.144 MHz = clk / 6 with the Tehkan World Cup counters (384 x 264, lines
//  16-239 shown).
//  Sub-variants: 0 lvcards, 1 lvcardsa (opcode / data decryption on 0000-5fff), 2 lvpoker, 3 ponttehk.
//  Map: 0000-5fff ROM, 6000-67ff RAM (battery-backed NVRAM on 1-3: RAM block 0, port B = NVRAM load / save), video
//  9000-93ff / colour 9400-97ff (ponttehk 8000 / 8400), a000 IN0, a001 IN1 (write = lamps, not shown), a002 IN2
//  (lvpoker / ponttehk: payout read, control write), c000-dfff ROM (not ponttehk). I/O 00 read = PSG data, write 00 =
//  data, 01 = address; PSG port A = DSW0, B = DSW1. IRQ held from vblank start until acknowledged.
//  Payout: a control write of 60 or c0 (ponttehk: 60 or 80) turns the hopper on, any other value
//  off; while on, IN2 bit 6 reads 1 on three reads of a002 out of every four.
//  Video: one 32 x 32 layer of 8 x 8 x 4 tiles (packed, pixel 0 in the low nibble), code = video + 256 * colour[5:4]
//  + 1024 * colour[7], palette colour[3:0], flip X colour[6]; tiles read from the packed store (rom1). Line y is
//  composed into slot y[1:0] of RAM block 12 (4 x 256 palette indexes) 2 lines ahead. Palette: 3 x 256 x 4-bit
//  PROMs (R, G, B), resistor weights 0e / 1f / 43 / 8f.

module lvcards_board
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
    output chip_pool_pkg::ay8910_i_t ay8910_0_i,
    input  chip_pool_pkg::ay8910_o_t ay8910_0_o,

    output logic [16:0] rom0_a,
    input  logic  [7:0] rom0_d,
    output logic [16:0] rom1_a,
    input  logic  [7:0] rom1_d,
    output logic  [9:0] prom_a,
    input  logic  [7:0] prom_d,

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

function automatic logic [7:0] dec_op(input logic [3:0] k, input logic [7:0] x);
    logic [7:0] y;
    case (k)   // {a12, a8, a4, a0}
        4'b0000: begin y = x ^ 8'hA8; dec_op = {y[7], y[6], y[3], y[4], y[5], y[2], y[1], y[0]}; end
        4'b0001: begin y = x ^ 8'hA8; dec_op = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0010: begin y = x ^ 8'h28; dec_op = {y[5], y[6], y[3], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0011: begin y = x ^ 8'hA8; dec_op = {y[7], y[6], y[5], y[4], y[3], y[2], y[1], y[0]}; end
        4'b0100: begin y = x ^ 8'hA8; dec_op = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0101: begin y = x ^ 8'hA8; dec_op = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0110: begin y = x ^ 8'h28; dec_op = {y[5], y[6], y[3], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0111: begin y = x ^ 8'hA8; dec_op = {y[7], y[6], y[3], y[4], y[5], y[2], y[1], y[0]}; end
        4'b1000: begin y = x ^ 8'hA8; dec_op = {y[7], y[6], y[3], y[4], y[5], y[2], y[1], y[0]}; end
        4'b1001: begin y = x ^ 8'h28; dec_op = {y[5], y[6], y[7], y[4], y[3], y[2], y[1], y[0]}; end
        4'b1010: begin y = x ^ 8'hA8; dec_op = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b1011: begin y = x ^ 8'hA8; dec_op = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b1100: begin y = x ^ 8'hA8; dec_op = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b1101: begin y = x ^ 8'hA8; dec_op = {y[7], y[6], y[3], y[4], y[5], y[2], y[1], y[0]}; end
        4'b1110: begin y = x ^ 8'h28; dec_op = {y[5], y[6], y[7], y[4], y[3], y[2], y[1], y[0]}; end
        4'b1111: begin y = x ^ 8'hA8; dec_op = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        default: begin y = x; dec_op = x; end
    endcase
endfunction

function automatic logic [7:0] dec_data(input logic [3:0] k, input logic [7:0] x);
    logic [7:0] y;
    case (k)   // {a12, a8, a4, a0}
        4'b0000: begin y = x ^ 8'hA8; dec_data = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0001: begin y = x ^ 8'hA8; dec_data = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0010: begin y = x ^ 8'h28; dec_data = {y[5], y[6], y[3], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0011: begin y = x ^ 8'hA8; dec_data = {y[7], y[6], y[5], y[4], y[3], y[2], y[1], y[0]}; end
        4'b0100: begin y = x ^ 8'hA8; dec_data = {y[3], y[6], y[7], y[4], y[5], y[2], y[1], y[0]}; end
        4'b0101: begin y = x ^ 8'hA8; dec_data = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0110: begin y = x ^ 8'h28; dec_data = {y[5], y[6], y[3], y[4], y[7], y[2], y[1], y[0]}; end
        4'b0111: begin y = x ^ 8'hA8; dec_data = {y[7], y[6], y[3], y[4], y[5], y[2], y[1], y[0]}; end
        4'b1000: begin y = x ^ 8'hA8; dec_data = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b1001: begin y = x ^ 8'h28; dec_data = {y[5], y[6], y[7], y[4], y[3], y[2], y[1], y[0]}; end
        4'b1010: begin y = x ^ 8'h28; dec_data = {y[5], y[6], y[7], y[4], y[3], y[2], y[1], y[0]}; end
        4'b1011: begin y = x ^ 8'hA8; dec_data = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b1100: begin y = x ^ 8'hA8; dec_data = {y[7], y[6], y[3], y[4], y[5], y[2], y[1], y[0]}; end
        4'b1101: begin y = x ^ 8'h28; dec_data = {y[5], y[6], y[7], y[4], y[3], y[2], y[1], y[0]}; end
        4'b1110: begin y = x ^ 8'hA8; dec_data = {y[3], y[6], y[5], y[4], y[7], y[2], y[1], y[0]}; end
        4'b1111: begin y = x ^ 8'hA8; dec_data = {y[7], y[6], y[3], y[4], y[5], y[2], y[1], y[0]}; end
        default: begin y = x; dec_data = x; end
    endcase
endfunction

//--------------------------------------------------------------------------- ROM regions (game-ID block)

wire [23:0] rb_main  = rbase[0*24 +: 24];
wire [23:0] rb_tiles = rbase[2*24 +: 24];
wire        sv_enc   = sub_var == 8'd1;
wire        sv_pay   = sub_var == 8'd2 || sub_var == 8'd3;
wire        sv_pont  = sub_var == 8'd3;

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

logic [2:0] cph;
logic [4:0] adiv;
logic [1:0] pause_d;
wire        run = !pause && pause_d == 2'b00;
wire        mce = cph == 3'd7 && run;
wire        ace = adiv == 5'd23 && run;

always_ff @(posedge clk) begin
    cph     <= cph + 3'd1;
    adiv    <= adiv == 5'd23 ? 5'd0 : adiv + 5'd1;
    pause_d <= {pause_d[0], pause};
    if (reset) begin
        cph  <= 3'd0;
        adiv <= 5'd0;
    end
end

//--------------------------------------------------------------------------- CPU

wire [15:0] ma     = z80_0_o.a;
wire        m_mreq = !z80_0_o.mreq_n;
wire        m_rd   = !z80_0_o.rd_n;
wire        m_wr   = !z80_0_o.wr_n;
wire        m_mwr  = m_mreq && m_wr;
wire        m_io   = !z80_0_o.iorq_n && z80_0_o.m1_n;
wire        m_inta = !z80_0_o.iorq_n && !z80_0_o.m1_n;

wire sel_rom  = ma < 16'h6000 || (!sv_pont && ma[15:13] == 3'b110);
wire sel_ram  = ma[15:11] == 5'b01100;
wire sel_vid  = ma[15:11] == (sv_pont ? 5'b10000 : 5'b10010);
wire sel_in   = ma[15:2] == 14'h2800;                  // a000-a003
wire psg      = m_io && ma[7:1] == 7'd0;

logic mwr_done, mrd_q, irq, payout;
logic [1:0] pulse;
wire  m_wstb   = m_mwr && !mwr_done;
wire  pay_rstb = m_mreq && m_rd && !mrd_q && sel_in && ma[1:0] == 2'd2;

always_ff @(posedge clk) begin
    mwr_done <= m_mwr;
    mrd_q    <= m_mreq && m_rd && sel_in && ma[1:0] == 2'd2;
    if (m_wstb && sel_in && ma[1:0] == 2'd2 && sv_pay)
        payout <= z80_0_o.dout == 8'h60 || z80_0_o.dout == (sv_pont ? 8'h80 : 8'hC0);
    if (pay_rstb && payout) pulse <= pulse == 2'd3 ? 2'd0 : pulse + 2'd1;
    if (m_inta) irq <= 1'b0;
    else if (vbl_on) irq <= 1'b1;
    if (reset) begin
        payout <= 1'b0;
        pulse  <= 2'd0;
        irq    <= 1'b0;
    end
end

// ROM: lvcardsa decrypts 0000-5fff (opcode table on M1 fetches, data table otherwise)
wire [3:0] dk    = {ma[12], ma[8], ma[4], ma[0]};
wire       d_enc = sv_enc && ma < 16'h6000;
wire [7:0] rom_q = !d_enc ? rom0_d : !z80_0_o.m1_n ? dec_op(dk, rom0_d) : dec_data(dk, rom0_d);

logic [7:0] m_di;
always_comb begin
    m_di = 8'h00;
    if (m_mreq) begin
        if (sel_rom) m_di = rom_q;
        else if (sel_ram) m_di = pr_o[0].a_q;
        else if (sel_vid) m_di = pr_o[6].a_q;
        else if (sel_in) begin
            case (ma[1:0])
                2'd0: m_di = in_ports[7:0];
                2'd1: m_di = in_ports[15:8];
                2'd2: m_di = in_ports[23:16] | {1'b0, sv_pay && payout && pulse != 2'd3, 6'd0};
                default: m_di = 8'h00;
            endcase
        end
    end else if (psg) m_di = ay8910_0_o.dout;
    else if (m_inta) m_di = 8'hFF;                       // open bus: RST 38 in IM 0
end

assign rom0_a = rb_main[16:0] + {1'b0, ma};

assign z80_0_i.reset_n = !reset;
assign z80_0_i.ce      = mce;
assign z80_0_i.wait_n  = 1'b1;
assign z80_0_i.int_n   = !irq;
assign z80_0_i.nmi_n   = 1'b1;
assign z80_0_i.di      = m_di;

assign ay8910_0_i.rst    = reset;
assign ay8910_0_i.ce     = ace;
assign ay8910_0_i.sel    = 1'b1;
assign ay8910_0_i.bdir   = m_wr && psg;
assign ay8910_0_i.bc2    = !ma[0] && psg;
assign ay8910_0_i.bc1    = m_rd && psg;
assign ay8910_0_i.din    = z80_0_o.dout;
assign ay8910_0_i.ioa_in = in_ports[31:24];          // DSW0
assign ay8910_0_i.iob_in = in_ports[39:32];          // DSW1
assign ay8910_0_i.ym     = 1'b0;

//--------------------------------------------------------------------------- audio: 3 PSG channels x 0.25

logic  [1:0] mix_i;
logic signed [19:0] mix_acc;
logic signed [15:0] mix_v;

always_comb begin
    case (mix_i)
        2'd0: mix_v = ay8910_0_o.ch_val[15:0];
        2'd1: mix_v = ay8910_0_o.ch_val[31:16];
        default: mix_v = ay8910_0_o.ch_val[47:32];
    endcase
end

always_ff @(posedge clk) begin
    if (ay8910_0_o.sample) begin
        mix_i   <= 2'd0;
        mix_acc <= 20'sd0;
    end else if (mix_i != 2'd3) begin
        mix_acc <= mix_acc + {{4{mix_v[15]}}, mix_v};
        mix_i   <= mix_i + 2'd1;
    end else audio <= mix_acc[17:2];
    if (reset) begin
        mix_i <= 2'd3;
        audio <= 16'sd0;
    end
end

//--------------------------------------------------------------------------- line renderer

localparam logic [3:0] S_IDLE = 4'd0, S_V0 = 4'd1, S_V1 = 4'd2, S_V2 = 4'd3, S_R = 4'd4, S_W = 4'd5;

logic  [3:0] st;
logic  [7:0] next_y, y, vl;
logic        fl;
logic  [4:0] c;
logic  [2:0] ri, j;
logic  [7:0] t_code, t_attr;
logic  [7:0] tb [4];
logic  [7:0] lb_wd;
logic  [9:0] lb_wa_s;
logic        lb_we;
logic [10:0] fv_a;

// line y is shown at t = V - 248 = y + 8; compose it at most 2 lines ahead
wire  [8:0] t_now = vc - 9'd248;
wire  [9:0] d_raw = {2'b00, next_y} + 10'd8 - {1'b0, t_now};
wire  [9:0] delta = d_raw[9] ? d_raw + 10'd264 : d_raw;
wire        go    = delta != 10'd0 && delta <= 10'd2;
wire        late  = delta == 10'd0 || delta > 10'd232;

wire [10:0] tcode = {t_attr[7], t_attr[5:4], t_code};
wire  [2:0] px    = j ^ {3{t_attr[6]}};
wire  [7:0] pb    = tb[px[2:1]];
wire  [3:0] pen   = px[0] ? pb[7:4] : pb[3:0];
wire  [7:0] vx    = {c, j};

assign rom1_a = rb_tiles[16:0] + {1'b0, tcode, vl[2:0], ri[1:0]};

always_comb begin
    fv_a = {1'b0, vl[7:3], c};
    if (st == S_V1 || st == S_V2) fv_a = {1'b1, vl[7:3], c};
end

always_ff @(posedge clk) begin
    lb_we <= 1'b0;
    case (st)
        S_IDLE:
            if (go) begin
                y  <= next_y;
                vl <= next_y ^ {8{crt_flip}};
                fl <= crt_flip;
                c  <= 5'd0;
                st <= S_V0;
            end else if (late) next_y <= next_y == 8'd239 ? 8'd16 : next_y + 8'd1;
        S_V0: st <= S_V1;
        S_V1: begin t_code <= pr_o[6].b_q; st <= S_V2; end
        S_V2: begin t_attr <= pr_o[6].b_q; ri <= 3'd0; st <= S_R; end
        // tile row: rom1 byte ri presented, byte ri - 1 captured
        S_R: begin
            if (ri != 3'd0) tb[ri[1:0] - 2'd1] <= rom1_d;
            ri <= ri + 3'd1;
            if (ri == 3'd4) begin
                j  <= 3'd0;
                st <= S_W;
            end
        end
        S_W: begin
            lb_we   <= 1'b1;
            lb_wa_s <= {y[1:0], vx ^ {8{fl}}};
            lb_wd   <= {t_attr[3:0], pen};
            j       <= j + 3'd1;
            if (j == 3'd7) begin
                c <= c + 5'd1;
                if (c == 5'd31) begin
                    next_y <= y == 8'd239 ? 8'd16 : y + 8'd1;
                    st     <= S_IDLE;
                end else st <= S_V0;
            end
        end
        default: st <= S_IDLE;
    endcase
    if (reset) begin
        st     <= S_IDLE;
        next_y <= 8'd16;
    end
end


//--------------------------------------------------------------------------- display

wire  [8:0] dline = vc - 9'd256;
wire        act_h = hc[8];
wire        act_v = vc >= 9'd272 && vc <= 9'd495;
logic [3:0] p_r, p_g, p_b;

function automatic logic [7:0] wgt(input logic [3:0] n);
    wgt = (n[0] ? 8'h0E : 8'h00) + (n[1] ? 8'h1F : 8'h00) + (n[2] ? 8'h43 : 8'h00) + (n[3] ? 8'h8F : 8'h00);
endfunction

assign prom_a = {ph == 3'd3 ? 2'd2 : ph == 3'd2 ? 2'd1 : 2'd0, pr_o[12].b_q};

wire  [9:0] hd  = {1'b0, hc} - 10'd176 - {{6{h_adj[3]}}, h_adj};
wire  [9:0] vd0 = {1'b0, t_now} - {{6{v_adj[3]}}, v_adj};
wire  [9:0] vd  = vd0[9] ? vd0 + 10'd264 : vd0 >= 10'd264 ? vd0 - 10'd264 : vd0;

always_ff @(posedge clk) begin
    ce_pix <= ph == 3'd4;
    if (ph == 3'd2) p_r <= prom_d[3:0];
    if (ph == 3'd3) p_g <= prom_d[3:0];
    if (ph == 3'd4) p_b <= prom_d[3:0];
    if (ce_pix) begin
        video_hblank <= !act_h;
        video_vblank <= !act_v;
        video_hs     <= hd < 10'd32;
        video_vs     <= vd < 10'd8;
        video_r      <= act_h && act_v ? wgt(p_r) : 8'd0;
        video_g      <= act_h && act_v ? wgt(p_g) : 8'd0;
        video_b      <= act_h && act_v ? wgt(p_b) : 8'd0;
    end
end

//--------------------------------------------------------------------------- RAM pool

assign hs_data_out = pr_o[0].b_q;

always_comb begin
    pr_i = '0;
    pr_i[0].a_addr = {5'd0, ma[10:0]};
    pr_i[0].a_d    = z80_0_o.dout;
    pr_i[0].a_we   = m_wstb && sel_ram;
    pr_i[0].b_addr = {5'd0, hs_address[10:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_write;

    pr_i[6].a_addr = {5'd0, ma[10:0]};
    pr_i[6].a_d    = z80_0_o.dout;
    pr_i[6].a_we   = m_wstb && sel_vid;
    pr_i[6].b_addr = {5'd0, fv_a};

    pr_i[12].a_addr = {6'd0, lb_wa_s};
    pr_i[12].a_d    = lb_wd;
    pr_i[12].a_we   = lb_we;
    pr_i[12].b_addr = {6'd0, dline[1:0], hc[7:0]};
end

endmodule
