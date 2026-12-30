//============================================================================
//
//  pbaction_video.sv - Pinball Action video: band scanner, line drawer, display (TehkanZ80 variant 7)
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
//  Raster: H 128-511 (active 256-511), V 248-511 (active 272-495); screen line y = V - 256, lines 16-239 shown.
//  Composed in p-space (the unflipped picture; scroll s = e606 - 3, negated under the game flip; flipped sprite top
//  240 / 224 - Y) and mirrored when mflip = game flip ^ CRT flip: vl = y ^ {8{mflip}}, vx written at vx ^ {8{mflip}}.
//  Per 8-line band (slot D[1:0] of 4) the scanner reads the map row and all 32 sprites, writes tile colours / sprite
//  descriptors (block 9) and queues DDR3 row jobs (pbaction_fetch: tiles block 8, sprites block 1). The drawer
//  composes line y into block 12 slot y[1:0] up to LEAD lines ahead: bg (opaque), sprites 31 -> 0 (sprite 0 on top,
//  clipped to 0-255), fg (pen 0 clear); a stage that falls behind skips the line.
//  Tiles: bg 2048 x 8 x 8 x 4 planes 0x4000 apart, code = video + 256 * colour[6:4], palette 128 + 16 * colour[2:0],
//  flip Y colour[7]; fg 1024 x 8 x 8 x 3 planes 0x2000 apart, code = video + 256 * colour[5:4], palette
//  8 * colour[3:0], flip X colour[6], flip Y colour[7]. Plane 0 = pen MSB, pixel 0 = bit 7.
//  Sprites: 32 x {code, attr, y, x}; code[7] = 32 x 32 (sprite s + 1 then not drawn); 16 x 16 = 3 planes 0x2000
//  apart, tile code x 32 bytes, right half +8, lower half +16; 32 x 32 = tile 0x1000 + (code & 31) x 128, quarters
//  +32 / +64. Palette 8 * attr[3:0], flip X attr[6], flip Y attr[7]; x = X - s.
//  CPU writes to blocks 5-7 wait on a same-address scanner read. Palette: 256 x {GGGGRRRR, ----BBBB} (little endian).
module pbaction_video #(parameter int LEAD = 3, parameter int LOOK = 24)
(
    input  logic        clk,
    input  logic        reset,

    input  logic  [2:0] ph,
    input  logic  [8:0] hc,
    input  logic  [8:0] vc,

    input  logic        gflip,
    input  logic        crt_flip,
    input  logic  [7:0] scroll,
    input  logic [20:0] base_fg,
    input  logic [20:0] base_bg,
    input  logic [20:0] base_spr,
    input  logic  [3:0] h_adj,
    input  logic  [3:0] v_adj,

    output logic        cpu_hold,
    input  logic        fg_we,
    input  logic        bg_we,
    input  logic        spr_we,
    input  logic [10:0] cpu_a,

    output ram_pool_pkg::pram_i_t [15:0] vpr,
    input  ram_pool_pkg::pram_o_t [15:0] pr_o,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q,

    output logic        ce_pix,
    output logic  [7:0] video_r,
    output logic  [7:0] video_g,
    output logic  [7:0] video_b,
    output logic        video_hs,
    output logic        video_vs,
    output logic        video_hblank,
    output logic        video_vblank
);

wire mflip = gflip ^ crt_flip;

//--------------------------------------------------------------------------- line timing

// t = V - 248 (0-263); line y is shown at t = y + 8
wire  [8:0] t_now = vc - 9'd248;

function automatic logic [9:0] due(input logic [7:0] y, input logic [8:0] t);
    logic [9:0] d;
    d = {2'b00, y} + 10'd8 - {1'b0, t};
    due = d[9] ? d + 10'd264 : d;
endfunction

function automatic logic is_late(input logic [9:0] d);
    is_late = d == 10'd0 || d > 10'd232;
endfunction

//--------------------------------------------------------------------------- fetch engine

logic        job_valid, job_ready, job_spr, job_dir, f_done;
logic [17:0] job_ra;
logic  [1:0] job_slot, f_done_slot;
logic  [8:0] job_dst;
logic  [6:0] job_l0;
logic [12:0] tb_wa;
logic [13:0] sb_wa;
logic  [7:0] f_wd;
logic        tb_we, sb_we;

pbaction_fetch fetch
(
    .clk(clk), .reset(reset),
    .job_valid(job_valid), .job_ready(job_ready), .job_spr(job_spr), .job_ra(job_ra), .job_slot(job_slot),
    .job_dst(job_dst), .job_l0(job_l0), .job_dir(job_dir),
    .done(f_done), .done_slot(f_done_slot),
    .tb_wa(tb_wa), .sb_wa(sb_wa), .wd(f_wd), .tb_we(tb_we), .sb_we(sb_we),
    .row_req(row_req), .row_addr(row_addr), .row_gnt(row_gnt), .row_rdy(row_rdy), .row_q(row_q)
);

//--------------------------------------------------------------------------- band slots

logic  [4:0] sl_band  [4];
logic        sl_done  [4];
logic        sl_mflip [4];
logic  [7:0] sl_s8    [4];
logic [10:0] sl_cnt0, sl_cnt1, sl_cnt2, sl_cnt3;

function automatic logic [10:0] cnt_of(input logic [1:0] k, input logic [10:0] c0, input logic [10:0] c1,
                                       input logic [10:0] c2, input logic [10:0] c3);
    cnt_of = k == 2'd0 ? c0 : k == 2'd1 ? c1 : k == 2'd2 ? c2 : c3;
endfunction

//--------------------------------------------------------------------------- scanner

localparam logic [4:0]
    SC_IDLE = 5'd0,  SC_T0 = 5'd1,  SC_T1 = 5'd2,  SC_T2 = 5'd3,  SC_T3 = 5'd4,  SC_TJ = 5'd5,
    SC_S0   = 5'd6,  SC_S1 = 5'd7,  SC_S2 = 5'd8,  SC_S3 = 5'd9,  SC_S4 = 5'd10, SC_S5 = 5'd11,
    SC_S6   = 5'd12, SC_S7 = 5'd13, SC_S8 = 5'd14, SC_SJ = 5'd15, SC_END = 5'd16;

logic  [4:0] sc_st, sc_d, sc_cd, sc_bb, sc_c, sc_s;
logic  [1:0] sc_k;
logic        sc_gflip;
logic  [9:0] sc_seff;
logic  [7:0] fcode, bcode, fattr, battr;
logic  [2:0] jn;
logic  [7:0] b0, b1, b2, b3, pb0;
// sprite set-up (registered in SC_S5)
logic        sp_large, sp_fy;
logic  [7:0] sp_mask, sp_code;
logic  [9:0] sp_r0, sp_x;
logic  [1:0] sp_glo, sp_ghi, jg, jh, jp;
logic  [3:0] sp_col;
logic        sp_fx;

wire  [9:0] sc_due  = due({sc_d, 3'b000}, t_now);
wire        d_busy;
wire  [7:0] d_y;
wire        sc_free = !(d_busy && d_y[4:3] == sc_d[1:0] && d_y[7:3] != sc_d);
wire        sc_go   = sc_st == SC_IDLE && !is_late(sc_due) && sc_due <= LOOK[9:0] && sc_free;

// p-space scroll: e606 - 3, negated under the game flip (10-bit signed; tiles use the low 8 bits)
wire  [9:0] sd     = {2'b00, scroll} - 10'd3;
wire  [9:0] seff   = gflip ? 10'd0 - sd : sd;

// sprite set-up from the four bytes (b0 code, b1 attr, b2 y, b3 x)
wire        c_large = b0[7];
wire        c_skip  = sc_s != 5'd0 && pb0[7];
wire  [5:0] c_hgt   = c_large ? 6'd32 : 6'd16;
wire  [9:0] c_top   = (c_large ? (sc_gflip ? 10'd224 : 10'd225) : (sc_gflip ? 10'd240 : 10'd241)) - {2'b00, b2};
wire  [9:0] c_r0    = {2'b00, sc_bb, 3'b000} - c_top;
function automatic logic vis(input logic [9:0] r, input logic [5:0] h);
    vis = !r[9] && r[8:0] < {3'd0, h};
endfunction
wire  [9:0] c_r7    = c_r0 + 10'd7;
wire  [7:0] c_mask  = {vis(c_r7, c_hgt), vis(c_r0 + 10'd6, c_hgt), vis(c_r0 + 10'd5, c_hgt), vis(c_r0 + 10'd4, c_hgt),
                       vis(c_r0 + 10'd3, c_hgt), vis(c_r0 + 10'd2, c_hgt), vis(c_r0 + 10'd1, c_hgt), vis(c_r0, c_hgt)} &
                      {8{!c_skip}};
wire  [4:0] c_hm1   = c_large ? 5'd31 : 5'd15;
wire  [4:0] c_rmin  = c_r0[9] ? 5'd0 : c_r0[4:0];
wire  [4:0] c_rmax  = vis(c_r7, c_hgt) ? c_r7[4:0] : c_hm1;
wire  [4:0] c_srmin = b1[7] ? c_hm1 - c_rmax : c_rmin;
wire  [4:0] c_srmax = b1[7] ? c_hm1 - c_rmin : c_rmax;
wire  [9:0] c_x     = {2'b00, b3} - sc_seff;

// sprite job fields
wire  [4:0] sp_hm1  = sp_large ? 5'd31 : 5'd15;
wire  [6:0] sp_lb   = sp_fy ? {2'b00, sp_hm1} - {2'b00, jg, 3'b000} : {2'b00, jg, 3'b000};
wire  [9:0] sp_off  = sp_large ? {1'b1, sp_code[4:0], jg[1], jh[1], jg[0], jh[0]} : {sp_code, jg[0], jh[0]};
wire  [1:0] sp_hlast = sp_large ? 2'd3 : 2'd1;

// scanner reads (port B of blocks 5 / 6 / 7)
wire        sc_trd  = sc_st == SC_T0 || sc_st == SC_T1;
wire        sc_srd  = sc_st == SC_S0 || sc_st == SC_S1 || sc_st == SC_S2 || sc_st == SC_S3;
wire [10:0] sc_ta   = {sc_st == SC_T1, sc_bb, sc_c};
wire  [6:0] sc_sa   = {sc_s, sc_st == SC_S1 ? 2'd1 : sc_st == SC_S2 ? 2'd2 : sc_st == SC_S3 ? 2'd3 : 2'd0};

assign cpu_hold = ((fg_we || bg_we) && sc_trd && cpu_a == sc_ta) || (spr_we && sc_srd && cpu_a[6:0] == sc_sa);

// scanner writes (port A of block 9): tile colours {slot, 0, 000, layer, column}, descriptors {slot, 1, 00, s, byte}
logic [11:0] d9_wa;
logic  [7:0] d9_wd;
logic        d9_we;
always_comb begin
    d9_we = 1'b0;
    d9_wa = {sc_k, 1'b0, 3'b000, 1'b0, sc_c};
    d9_wd = pr_o[7].b_q;
    case (sc_st)
        SC_T2: d9_we = 1'b1;
        SC_T3: begin
            d9_we = 1'b1;
            d9_wa = {sc_k, 1'b0, 3'b000, 1'b1, sc_c};
            d9_wd = fattr;
        end
        SC_S6: begin
            d9_we = 1'b1;
            d9_wa = {sc_k, 1'b1, 2'b00, sc_s, 2'd0};
            d9_wd = sp_mask;
        end
        SC_S7: begin
            d9_we = 1'b1;
            d9_wa = {sc_k, 1'b1, 2'b00, sc_s, 2'd1};
            d9_wd = sp_x[7:0];
        end
        SC_S8: begin
            d9_we = 1'b1;
            d9_wa = {sc_k, 1'b1, 2'b00, sc_s, 2'd2};
            d9_wd = {sp_large, sp_fx, sp_x[9:8], sp_col};
        end
        default: ;
    endcase
end

// jobs
always_comb begin
    job_valid = sc_st == SC_TJ || sc_st == SC_SJ;
    job_slot  = sc_k;
    job_spr   = sc_st == SC_SJ;
    job_dir   = 1'b0;
    job_l0    = 7'd0;
    if (sc_st == SC_SJ) begin
        job_ra  = base_spr[20:3] + {6'd0, jp, sp_off};
        job_dst = {sc_s, jh, jp};
        job_l0  = sp_lb - sp_r0[6:0];
        job_dir = sp_fy;
    end else if (!jn[2]) begin
        job_ra  = base_bg[20:3] + {5'd0, jn[1:0], battr[6:4], bcode};
        job_dst = {1'b0, sc_c, 1'b0, jn[1:0]};
    end else begin
        job_ra  = base_fg[20:3] + {6'd0, jn[1:0], fattr[5:4], fcode};
        job_dst = {1'b0, sc_c, 1'b1, jn[1:0]};
    end
end

wire push = job_valid && job_ready;

always_ff @(posedge clk) begin
    case (sc_st)
        SC_IDLE:
            if (sc_go) begin
                sc_k     <= sc_d[1:0];
                sc_cd    <= sc_d;
                sc_bb    <= mflip ? ~sc_d : sc_d;
                sc_gflip <= gflip;
                sc_seff  <= seff;
                sl_band[sc_d[1:0]]  <= sc_d;
                sl_done[sc_d[1:0]]  <= 1'b0;
                sl_mflip[sc_d[1:0]] <= mflip;
                sl_s8[sc_d[1:0]]    <= seff[7:0];
                sc_d     <= sc_d == 5'd29 ? 5'd2 : sc_d + 5'd1;
                sc_c     <= 5'd0;
                sc_st    <= SC_T0;
            end else if (is_late(sc_due))
                sc_d <= sc_d == 5'd29 ? 5'd2 : sc_d + 5'd1;

        // tiles: codes, then colours, of both layers
        SC_T0: sc_st <= SC_T1;
        SC_T1: begin
            fcode <= pr_o[6].b_q;
            bcode <= pr_o[7].b_q;
            sc_st <= SC_T2;
        end
        SC_T2: begin
            fattr <= pr_o[6].b_q;
            battr <= pr_o[7].b_q;
            sc_st <= SC_T3;
        end
        SC_T3: begin
            jn    <= 3'd0;
            sc_st <= SC_TJ;
        end
        SC_TJ:
            if (push) begin
                jn <= jn + 3'd1;
                if (jn == 3'd6) begin
                    sc_c <= sc_c + 5'd1;
                    if (sc_c == 5'd31) begin
                        sc_s  <= 5'd0;
                        pb0   <= 8'd0;
                        sc_st <= SC_S0;
                    end else sc_st <= SC_T0;
                end
            end

        // sprites: code, attr, y, x
        SC_S0: sc_st <= SC_S1;
        SC_S1: begin b0 <= pr_o[5].b_q; sc_st <= SC_S2; end
        SC_S2: begin b1 <= pr_o[5].b_q; sc_st <= SC_S3; end
        SC_S3: begin b2 <= pr_o[5].b_q; sc_st <= SC_S4; end
        SC_S4: begin b3 <= pr_o[5].b_q; sc_st <= SC_S5; end
        SC_S5: begin
            sp_large <= c_large;
            sp_fy    <= b1[7];
            sp_fx    <= b1[6];
            sp_col   <= b1[3:0];
            sp_code  <= b0;
            sp_mask  <= c_mask;
            sp_r0    <= c_r0;
            sp_x     <= c_x;
            sp_glo   <= c_srmin[4:3];
            sp_ghi   <= c_srmax[4:3];
            sc_st    <= SC_S6;
        end
        SC_S6: sc_st <= SC_S7;
        SC_S7: sc_st <= SC_S8;
        SC_S8: begin
            pb0 <= b0;
            jg  <= sp_glo;
            jh  <= 2'd0;
            jp  <= 2'd0;
            if (sp_mask != 8'd0) sc_st <= SC_SJ;
            else if (sc_s == 5'd31) sc_st <= SC_END;
            else begin
                sc_s  <= sc_s + 5'd1;
                sc_st <= SC_S0;
            end
        end
        SC_SJ:
            if (push) begin
                if (jp != 2'd2) jp <= jp + 2'd1;
                else begin
                    jp <= 2'd0;
                    if (jh != sp_hlast) jh <= jh + 2'd1;
                    else begin
                        jh <= 2'd0;
                        if (jg != sp_ghi) jg <= jg + 2'd1;
                        else if (sc_s == 5'd31) sc_st <= SC_END;
                        else begin
                            sc_s  <= sc_s + 5'd1;
                            sc_st <= SC_S0;
                        end
                    end
                end
            end

        default: begin
            sl_done[sc_k] <= 1'b1;
            sc_st         <= SC_IDLE;
        end
    endcase
    if (reset) begin
        sc_st <= SC_IDLE;
        sc_d  <= 5'd2;
        for (int k = 0; k < 4; k = k + 1) begin
            sl_band[k]  <= 5'd0;
            sl_done[k]  <= 1'b0;
            sl_mflip[k] <= 1'b0;
            sl_s8[k]    <= 8'd0;
        end
    end
end

// outstanding jobs per slot
wire [3:0] inc_k = push   ? 4'b0001 << job_slot    : 4'd0;
wire [3:0] dec_k = f_done ? 4'b0001 << f_done_slot : 4'd0;
always_ff @(posedge clk) begin
    sl_cnt0 <= sl_cnt0 + {10'd0, inc_k[0]} - {10'd0, dec_k[0]};
    sl_cnt1 <= sl_cnt1 + {10'd0, inc_k[1]} - {10'd0, dec_k[1]};
    sl_cnt2 <= sl_cnt2 + {10'd0, inc_k[2]} - {10'd0, dec_k[2]};
    sl_cnt3 <= sl_cnt3 + {10'd0, inc_k[3]} - {10'd0, dec_k[3]};
    if (reset) begin
        sl_cnt0 <= 11'd0;
        sl_cnt1 <= 11'd0;
        sl_cnt2 <= 11'd0;
        sl_cnt3 <= 11'd0;
    end
end

//--------------------------------------------------------------------------- drawer

localparam logic [3:0]
    D_IDLE = 4'd0, D_WAIT = 4'd1, D_T0 = 4'd2, D_T1 = 4'd3, D_TR = 4'd4, D_TW = 4'd5,
    D_S0   = 4'd6, D_S1   = 4'd7, D_S2 = 4'd8, D_S3 = 4'd9, D_SR = 4'd10, D_SW = 4'd11, D_DONE = 4'd12;

logic  [3:0] dst;
logic  [7:0] dy;
logic  [1:0] dk;
logic        dfl, lay;
logic  [7:0] ds8;
logic  [2:0] dl;
logic  [8:0] vx;
logic  [2:0] trow;
logic  [7:0] tattr;
logic  [2:0] rn;
logic  [7:0] tp0, tp1, tp2, tp3;
logic  [4:0] ds;
logic  [7:0] smask;
logic  [9:0] sx;
logic        slarge, sfx;
logic  [3:0] scol;
logic  [1:0] rh, rp, ch, cp;
logic        rdone;
logic  [7:0] sb [16];
logic  [5:0] si;

assign d_busy = dst != D_IDLE;
assign d_y    = dy;

wire  [9:0] d_due   = due(dy, t_now);
wire        d_ready = sl_band[dk] == dy[7:3] && sl_done[dk] && cnt_of(dk, sl_cnt0, sl_cnt1, sl_cnt2, sl_cnt3) == 11'd0;
wire  [7:0] mx      = vx[7:0] + ds8;
wire  [2:0] row_c   = dl ^ {3{pr_o[9].b_q[7]}};
wire  [2:0] last_tp = lay ? 3'd3 : 3'd4;

// tile pixel
wire  [2:0] tpx     = mx[2:0] ^ {3{lay && tattr[6]}};
wire  [2:0] tbit    = 3'd7 - tpx;
wire  [3:0] tpen    = lay ? {1'b0, tp0[tbit], tp1[tbit], tp2[tbit]} : {tp0[tbit], tp1[tbit], tp2[tbit], tp3[tbit]};

// sprite pixel
wire  [4:0] sw_m1   = slarge ? 5'd31 : 5'd15;
wire  [4:0] sxi     = sfx ? sw_m1 - si[4:0] : si[4:0];
wire  [1:0] shx     = slarge ? sxi[4:3] : {1'b0, sxi[3]};
wire  [2:0] sbit    = 3'd7 - sxi[2:0];
wire  [7:0] sq0     = sb[{shx, 2'd0}];
wire  [7:0] sq1     = sb[{shx, 2'd1}];
wire  [7:0] sq2     = sb[{shx, 2'd2}];
wire  [2:0] spen    = {sq0[sbit], sq1[sbit], sq2[sbit]};
wire  [9:0] spx     = sx + {5'd0, si[4:0]};

// drawer reads: block 9 (colours, descriptors), block 8 (tile rows), block 1 (sprite rows)
logic [11:0] d9_ra;
logic [12:0] d8_ra;
logic [13:0] d1_ra;
always_comb begin
    d9_ra = {dk, 1'b0, 3'b000, lay, mx[7:3]};
    if (dst == D_S0) d9_ra = {dk, 1'b1, 2'b00, ds, 2'd0};
    else if (dst == D_S1) d9_ra = {dk, 1'b1, 2'b00, ds, 2'd1};
    else if (dst == D_S2) d9_ra = {dk, 1'b1, 2'b00, ds, 2'd2};
    d8_ra = {dk, mx[7:3], lay, rn[1:0], dst == D_T1 ? row_c : trow};
    d1_ra = {dk, ds, dl, rh, rp};
end

logic        lb_we;
logic  [9:0] lb_wa;
logic  [7:0] lb_wd;

always_ff @(posedge clk) begin
    lb_we <= 1'b0;
    case (dst)
        D_IDLE:
            if (!is_late(d_due) && d_due <= LEAD[9:0]) begin
                dk  <= dy[4:3];
                dst <= D_WAIT;
            end else if (is_late(d_due))
                dy <= dy == 8'd239 ? 8'd16 : dy + 8'd1;
        D_WAIT:
            if (d_ready) begin
                dfl <= sl_mflip[dk];
                ds8 <= sl_s8[dk];
                dl  <= dy[2:0] ^ {3{sl_mflip[dk]}};
                lay <= 1'b0;
                vx  <= 9'd0;
                dst <= D_T0;
            end else if (is_late(d_due)) begin
                dy  <= dy == 8'd239 ? 8'd16 : dy + 8'd1;
                dst <= D_IDLE;
            end

        // tile layer pass (lay 0 = bg, opaque; lay 1 = fg, pen 0 clear): colour, then plane rows
        D_T0: begin
            rn  <= 3'd0;
            dst <= D_T1;
        end
        D_T1: begin
            tattr <= pr_o[9].b_q;
            trow  <= row_c;
            rn    <= 3'd1;
            dst   <= D_TR;
        end
        D_TR: begin
            case (rn)
                3'd1: tp0 <= pr_o[8].b_q;
                3'd2: tp1 <= pr_o[8].b_q;
                3'd3: tp2 <= pr_o[8].b_q;
                default: tp3 <= pr_o[8].b_q;
            endcase
            rn <= rn + 3'd1;
            if (rn == last_tp) dst <= D_TW;
        end
        D_TW: begin
            lb_we <= !lay || tpen != 4'd0;
            lb_wa <= {dy[1:0], vx[7:0] ^ {8{dfl}}};
            lb_wd <= lay ? {1'b0, tattr[3:0], tpen[2:0]} : {1'b1, tattr[2:0], tpen};
            vx    <= vx + 9'd1;
            if (vx == 9'd255) begin
                vx <= 9'd0;
                if (lay) dst <= D_DONE;
                else begin
                    ds  <= 5'd31;
                    dst <= D_S0;
                end
            end else if (mx[2:0] == 3'd7) dst <= D_T0;
        end

        // sprites 31 -> 0: descriptor (line mask, x, attributes), then the line's bytes
        D_S0: dst <= D_S1;
        D_S1: begin
            smask <= pr_o[9].b_q;
            dst   <= D_S2;
        end
        D_S2:
            if (!smask[dl]) begin
                if (ds == 5'd0) begin
                    lay <= 1'b1;
                    dst <= D_T0;
                end else begin
                    ds  <= ds - 5'd1;
                    dst <= D_S0;
                end
            end else begin
                sx[7:0] <= pr_o[9].b_q;
                dst     <= D_S3;
            end
        D_S3: begin
            {slarge, sfx, sx[9:8], scol} <= pr_o[9].b_q;
            rh    <= 2'd0;
            rp    <= 2'd0;
            rdone <= 1'b0;
            dst   <= D_SR;
        end
        D_SR: begin
            // present (rh, rp), capture the previous one (ch, cp)
            ch <= rh;
            cp <= rp;
            if (rh != 2'd0 || rp != 2'd0 || rdone) sb[{ch, cp}] <= pr_o[1].b_q;
            if (rdone) begin
                si  <= 6'd0;
                dst <= D_SW;
            end else if (rp != 2'd2) rp <= rp + 2'd1;
            else begin
                rp <= 2'd0;
                if (rh == (slarge ? 2'd3 : 2'd1)) rdone <= 1'b1;
                else rh <= rh + 2'd1;
            end
        end
        D_SW: begin
            lb_we <= spen != 3'd0 && spx[9:8] == 2'b00;
            lb_wa <= {dy[1:0], spx[7:0] ^ {8{dfl}}};
            lb_wd <= {1'b0, scol, spen};
            si    <= si + 6'd1;
            if (si[4:0] == sw_m1) begin
                if (ds == 5'd0) begin
                    lay <= 1'b1;
                    dst <= D_T0;
                end else begin
                    ds  <= ds - 5'd1;
                    dst <= D_S0;
                end
            end
        end

        default: begin
            dy  <= dy == 8'd239 ? 8'd16 : dy + 8'd1;
            dst <= D_IDLE;
        end
    endcase
    if (reset) begin
        dst <= D_IDLE;
        dy  <= 8'd16;
    end
end

//--------------------------------------------------------------------------- RAM pool ports owned by the video

wire  [8:0] dline  = vc - 9'd256;
// a line still being drawn when the display reaches it (a late line) must not write the pixel being read
wire        lb_hit = lb_wa == {dline[1:0], hc[7:0]};
logic [7:0] pal_lo, pal_hi;
logic [8:0] pal_a;

always_comb begin
    vpr = '0;
    // 1 sprite band rows (fetch writes, drawer reads)
    vpr[1].a_addr  = {2'd0, sb_wa};
    vpr[1].a_d     = f_wd;
    vpr[1].a_we    = sb_we;
    vpr[1].b_addr  = {2'd0, d1_ra};
    // 4 palette, 5 sprites, 6 fg, 7 bg (port B reads)
    vpr[4].b_addr  = {7'd0, pal_a};
    vpr[5].b_addr  = {9'd0, sc_sa};
    vpr[6].b_addr  = {5'd0, sc_ta};
    vpr[7].b_addr  = {5'd0, sc_ta};
    // 8 tile band rows (fetch writes, drawer reads)
    vpr[8].a_addr  = {3'd0, tb_wa};
    vpr[8].a_d     = f_wd;
    vpr[8].a_we    = tb_we;
    vpr[8].b_addr  = {3'd0, d8_ra};
    // 9 tile colours / sprite descriptors (scanner writes, drawer reads)
    vpr[9].a_addr  = {4'd0, d9_wa};
    vpr[9].a_d     = d9_wd;
    vpr[9].a_we    = d9_we;
    vpr[9].b_addr  = {4'd0, d9_ra};
    // 12 composed lines (drawer writes, display reads)
    vpr[12].a_addr = {6'd0, lb_wa};
    vpr[12].a_d    = lb_wd;
    vpr[12].a_we   = lb_we && !lb_hit;
    vpr[12].b_addr = {6'd0, dline[1:0], hc[7:0]};
end

//--------------------------------------------------------------------------- display

wire        act_h  = hc[8];
wire        act_v  = vc >= 9'd272 && vc <= 9'd495;

assign pal_a = {pr_o[12].b_q, ph == 3'd2};

wire  [9:0] hd  = {1'b0, hc} - 10'd176 - {{6{h_adj[3]}}, h_adj};
wire  [9:0] vd0 = {1'b0, t_now} - {{6{v_adj[3]}}, v_adj};
wire  [9:0] vd  = vd0[9] ? vd0 + 10'd264 : vd0 >= 10'd264 ? vd0 - 10'd264 : vd0;

always_ff @(posedge clk) begin
    ce_pix <= ph == 3'd6;
    if (ph == 3'd2) pal_lo <= pr_o[4].b_q;
    if (ph == 3'd3) pal_hi <= pr_o[4].b_q;
    if (ce_pix) begin
        video_hblank <= !act_h;
        video_vblank <= !act_v;
        video_hs     <= hd < 10'd32;
        video_vs     <= vd < 10'd8;
        if (act_h && act_v) begin
            video_r <= {pal_lo[3:0], pal_lo[3:0]};
            video_g <= {pal_lo[7:4], pal_lo[7:4]};
            video_b <= {pal_hi[3:0], pal_hi[3:0]};
        end else begin
            video_r <= 8'd0;
            video_g <= 8'd0;
            video_b <= 8'd0;
        end
    end
end

//--------------------------------------------------------------------------- simulation-only line statistics
`ifdef VERILATOR
// Per window of 100 frames (PBSTAT) and in total (PBTOTAL): lines shown before they were composed (late), the longest
// drawer line (clocks from its start, waiting for its band included; line budget 3072), the longest band scan (clocks,
// stalls on the job queue included; band budget 8 x 3072), rows fetched. PBCOLL: used reads meeting a write of the
// same address on the pool block's other port in the same clock (cumulative, must stay 0).
int   st_frame = 0, w_late = 0, w_dmax = 0, w_smax = 0, w_rows = 0, w_wait = 0;
int   t_late = 0, t_dmax = 0, t_smax = 0, t_rows = 0;
int   d_clk = 0, s_clk = 0;
int   coll [16];
initial for (int k = 0; k < 16; k = k + 1) coll[k] = 0;
logic [7:0] done_line [4];
logic       sim_dbusy = 1'b0, sim_sbusy = 1'b0;
always_ff @(posedge clk) begin
    if (sb_we && (dst == D_SR) && d1_ra == sb_wa) coll[1] <= coll[1] + 1;
    if (tb_we && (dst == D_T1 || dst == D_TR) && d8_ra == tb_wa) coll[8] <= coll[8] + 1;
    if (d9_we && (dst == D_T0 || dst == D_S0 || dst == D_S1 || dst == D_S2) && d9_ra == d9_wa) coll[9] <= coll[9] + 1;
    if (vpr[12].a_we && vpr[12].a_addr == vpr[12].b_addr) coll[12] <= coll[12] + 1;
    sim_dbusy <= dst != D_IDLE && dst != D_DONE;
    sim_sbusy <= sc_st != SC_IDLE;
    if (dst == D_IDLE && !is_late(d_due) && d_due <= LEAD[9:0]) d_clk <= 0;
    else if (dst != D_IDLE) d_clk <= d_clk + 1;
    if (dst == D_WAIT && !d_ready) w_wait <= w_wait + 1;
    if (sc_go) s_clk <= 0; else if (sc_st != SC_IDLE) s_clk <= s_clk + 1;
    if (dst == D_DONE) begin
        done_line[dy[1:0]] <= dy;
        if (d_clk > w_dmax) w_dmax <= d_clk;
    end
    if (sc_st == SC_END && s_clk > w_smax) w_smax <= s_clk;
    if (row_req) w_rows <= w_rows + 1;
    if (ph == 3'd0 && hc == 9'd128 && act_v && !reset)
        if (done_line[dline[1:0]] != dline[7:0] || (d_busy && dy == dline[7:0])) w_late <= w_late + 1;
    if (ph == 3'd7 && hc == 9'd511 && vc == 9'd495 && !reset) begin
        st_frame <= st_frame + 1;
        if ((st_frame + 1) % 100 == 0) begin
            t_late = t_late + w_late; t_rows = t_rows + w_rows;
            if (w_dmax > t_dmax) t_dmax = w_dmax;
            if (w_smax > t_smax) t_smax = w_smax;
            $display("PBSTAT f=%0d late=%0d dmax=%0d smax=%0d wait=%0d rows=%0d", st_frame + 1, w_late, w_dmax, w_smax,
                     w_wait, w_rows);
            $display("PBTOTAL f=%0d late=%0d dmax=%0d smax=%0d rows=%0d", st_frame + 1, t_late, t_dmax, t_smax, t_rows);
            $display("PBCOLL f=%0d b1=%0d b5=%0d b6=%0d b7=%0d b8=%0d b9=%0d b12=%0d", st_frame + 1, coll[1], coll[5],
                     coll[6], coll[7], coll[8], coll[9], coll[12]);
            w_late <= 0; w_dmax <= 0; w_smax <= 0; w_rows <= 0; w_wait <= 0;
        end
    end
end
`endif

endmodule
