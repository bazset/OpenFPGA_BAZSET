//============================================================================
//
//  senjyo_video.sv - Senjyo / Star Force video: scanner, line composer (4 tile layers, prioritised sprites,
//  background stripes, radar) and display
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
//  Raster as Bomb Jack (H 128-511, active 256-511; V 248-511, active 272-495): screen line y = V - 256 (16-239).
//  Layers, bottom to top: stripes, sprites pri 0, bg3 (a000), sprites pri 1, bg2 (a800), sprites pri 2, bg1 (b000),
//  sprites pri 3, fg (9000, per-column y scroll), radar (b800).
//  Five passes per line (SPR, BG3, BG2, BG1, FG). The scanner runs up to LOOK passes ahead and fills the slot cache
//  (block 1, senjyo_fetch; keys in block 11); the drawer composes into blocks 12 / 13 (4 lines; palette index 0-399,
//  radar 400 red / 401 yellow) up to LEAD lines ahead, sprites through the line buffer (block 14: a per-priority
//  painter, lower index on top).
//  Slot = bg {0, par, layer, map half-column}, fg {0, par, 11, column}, sprites {1, par, sprite, quadrant column}; par
//  = bit 3 of the quadrant row, so the two rows an 8-line window touches use different slots. Slot byte 24 holds the
//  tile code / fg colour read with the pixels, so a video RAM write between scan and draw never mixes two tiles. The
//  scanner stays within 7 lines of the drawer and rescans a frame's first lines at FRESH_V (after the game's vblank
//  register writes).
//  Flip: board line 255 - y, pixels written at 255 - x. Palette: block 4, IIBBGGRR.
module senjyo_video #(parameter int LEAD = 3, parameter int LOOK = 31, parameter int FRESH_V = 10)
(
    input  logic        clk,
    input  logic        reset,

    input  logic  [2:0] ph,
    input  logic  [8:0] hc,
    input  logic  [8:0] vc,

    input  logic        flip,
    input  logic        is_senjyo,
    input  logic        sfb,            // starforcb: fg column scroll and stripes registers not on the bus
    input  logic        bg3_big,        // bg3 region 0x6000 (256 tiles)
    input  logic  [7:0] sx1, sx2, sx3,
    input  logic [15:0] sy1, sy2, sy3,
    input  logic  [7:0] stripes,
    input  logic [19:0] base_fg,
    input  logic [19:0] base_bg1,
    input  logic [19:0] base_bg2,
    input  logic [19:0] base_bg3,
    input  logic [19:0] base_spr,
    input  logic  [3:0] h_adj,
    input  logic  [3:0] v_adj,

    output logic  [6:0] spr_a,
    input  logic  [7:0] spr_q,
    output logic [10:0] fv_a,
    input  logic  [7:0] fv_q,
    output logic [10:0] b1_a,
    input  logic  [7:0] b1_q,
    output logic [10:0] b2_a,
    input  logic  [7:0] b2_q,
    output logic [10:0] b3_a,
    input  logic  [7:0] b3_q,
    output logic  [5:0] rg_a,
    input  logic  [7:0] rg_q,
    output logic  [9:0] rd_a,
    input  logic  [7:0] rd_q,
    output logic  [8:0] pal_a,
    input  logic  [7:0] pal_q,

    output logic [13:0] sc_wa,
    output logic  [7:0] sc_wd,
    output logic        sc_we,
    output logic [13:0] sc_ra,
    input  logic  [7:0] sc_q,

    output logic [10:0] ka_a,
    output logic  [7:0] ka_d,
    output logic        ka_we,
    input  logic  [7:0] ka_q,
    output logic [10:0] kb_a,
    output logic  [7:0] kb_d,
    output logic        kb_we,
    input  logic  [7:0] kb_q,

    output logic  [9:0] sl_wa,
    output logic  [7:0] sl_wd,
    output logic        sl_we,
    output logic  [9:0] sl_ra,
    input  logic  [7:0] sl_q,

    output logic  [9:0] cl_wa,
    output logic  [8:0] cl_wd,
    output logic        cl_we,
    output logic  [9:0] cl_ra,
    input  logic  [8:0] cl_q,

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

localparam logic [2:0] P_SPR = 3'd0, P_BG3 = 3'd1, P_BG2 = 3'd2, P_BG1 = 3'd3, P_FG = 3'd4;
localparam logic [7:0] LOOK8    = LOOK[7:0];
localparam logic [8:0] FRESH_VC = 9'd256 + FRESH_V[8:0];    // vc of vpos FRESH_V

//--------------------------------------------------------------------------- fetch engine

logic        job_valid, job_ready;
logic  [8:0] job_slot;
logic  [7:0] job_code;
logic [16:0] job_row;
logic  [1:0] job_stride;
logic [11:0] done_cnt;

senjyo_fetch fetch
(
    .clk(clk), .reset(reset),
    .job_valid(job_valid), .job_ready(job_ready), .job_slot(job_slot), .job_row(job_row), .job_stride(job_stride),
    .job_code(job_code),
    .done_cnt(done_cnt),
    .sc_wa(sc_wa), .sc_wd(sc_wd), .sc_we(sc_we),
    .row_req(row_req), .row_addr(row_addr), .row_gnt(row_gnt), .row_rdy(row_rdy), .row_q(row_q)
);

//--------------------------------------------------------------------------- per-layer constants

// layer index for the bg passes: 0 = bg3, 1 = bg2, 2 = bg1 (pass type - 1)
function automatic logic [16:0] lbase(input logic [1:0] k, input logic [19:0] b1, input logic [19:0] b2,
                                      input logic [19:0] b3);
    case (k)
        2'd0:    lbase = b3[19:3];
        2'd1:    lbase = b2[19:3];
        default: lbase = b1[19:3];
    endcase
endfunction

// map height in rows of 16 (senjyo: bg3 56, bg2 48; else 32), as the subtrahend << 4
function automatic logic [9:0] lheight(input logic [1:0] k, input logic sj);
    if (sj && k == 2'd0)      lheight = 10'd896;
    else if (sj && k == 2'd1) lheight = 10'd768;
    else                      lheight = 10'd512;
endfunction

function automatic logic [7:0] lcode(input logic [1:0] k, input logic [7:0] q, input logic big3);
    lcode = (k == 2'd0 && !big3) ? {1'b0, q[6:0]} : q;
endfunction

function automatic logic lblank(input logic [1:0] k, input logic [7:0] code, input logic sj);
    lblank = sj && k != 2'd0 && code[7];     // senjyo bg1 / bg2: tiles 128-255 are not loaded (blank)
endfunction

function automatic logic [2:0] lcolor(input logic [1:0] k, input logic [7:0] code, input logic sj);
    if (k == 2'd2) lcolor = sj ? code[6:4] : {code[6], code[5], code[7]};
    else           lcolor = code[7:5];
endfunction

//--------------------------------------------------------------------------- pass bookkeeping

logic  [7:0] ns_done, nd_done;          // passes finished by scanner / drawer (mod 256)
logic  [2:0] sp, dp;                    // pass type being scanned / drawn
logic  [7:0] ls, ld;                    // line being scanned / drawn (screen line 16-239)
logic [11:0] issued;
logic [11:0] target [32];               // job count at the end of each pass in flight (LOOK + 1 <= 32)

// line snapshot ring, one entry per line in flight (written by the scanner at the start of a line's SPR pass)
logic        r_fl    [8];
logic  [7:0] r_yb    [8];
// map row / x scroll per line, one 8-entry array per bg layer. Keep these 1-D: Quartus 17 builds a [8][3] array's
// read with the three 8-entry chunks of the flat index (3 * line + layer) in reverse order (lines draw another
// line's map row).
logic  [9:0] r_my3   [8], r_my2 [8], r_my1 [8];     // bg3, bg2, bg1
logic  [7:0] r_sx3   [8], r_sx2 [8], r_sx1 [8];
logic  [7:0] r_str   [8];

// reset clear of the key RAM and sprite line buffer
logic        clr_busy;
logic  [8:0] clr_cnt;


always_ff @(posedge clk) begin
    if (clr_busy) begin
        clr_cnt <= clr_cnt + 9'd1;
        if (clr_cnt == 9'd511) clr_busy <= 1'b0;
    end
    if (reset) begin
        clr_busy <= 1'b1;
        clr_cnt  <= 9'd0;
    end
end

// frame restart: at vpos FRESH_V the lines scanned ahead for the new frame are scanned again (fresh registers),
// provided the drawer has not started line 16 yet
logic       rs_pend;
logic [5:0] dst_w;                      // drawer state (= dst, declared here for rs_do)
wire        d_hold = dst_w == 6'd0 || dst_w == 6'd1;    // D_IDLE / D_GO: the drawer has not started the line

//--------------------------------------------------------------------------- scanner

localparam logic [4:0]
    S_IDLE = 5'd0,  S_LINE = 5'd1,  S_MOD  = 5'd2,
    S_S0   = 5'd3,  S_S1   = 5'd4,  S_S2   = 5'd5,  S_S3   = 5'd6,  S_SQ = 5'd7,
    S_B0   = 5'd8,  S_B1   = 5'd9,  S_BH   = 5'd10,
    S_F0   = 5'd11, S_F1   = 5'd12, S_F2   = 5'd13, S_F3   = 5'd14,
    S_KCHK = 5'd15, S_KCMP = 5'd16, S_JOB  = 5'd17, S_END  = 5'd18;

logic  [4:0] sst, k_ret;
logic        s_fl;
logic  [7:0] s_yb;
logic  [9:0] s_my [3];
logic [16:0] m_v;
logic  [1:0] m_k;
logic  [2:0] m_i;
logic  [4:0] s_i;                       // sprite / tile / column index
logic  [1:0] s_q, s_nq;
logic  [7:0] s_y, s_code, s_attr, s_fs;
logic  [9:0] s_r;
logic        s_big;
logic  [8:0] k_slot;
logic [10:0] k_key;                     // graphics row offset part of the key
logic  [3:0] k_x;                       // fg colour + flip y (key only: a change refetches the char)
logic [16:0] k_base;
logic  [1:0] k_stride;
logic  [7:0] fs_my;

wire  [1:0] sk     = sp[1:0] - 2'd1;    // bg layer of the pass being scanned

// sprite RAM (block 5) and fg column scroll (block 10) have one video port, shared by the scanner and the drawer: their
// SPR / FG passes never overlap (the scanner runs up to 6 lines ahead, so the same pass type can be in both at once).
// The scanner does not start such a pass while the drawer is in one (from D_WAIT on); the drawer does not leave D_WAIT
// for it while the scanner is in one.
wire        s_lock = (sp == P_SPR || sp == P_FG) && dp == sp && !d_hold;

// restart now: scanner idle, drawer waiting to start line 16
wire        rs_do  = rs_pend && sst == S_IDLE && ld == 8'd16 && dp == P_SPR && d_hold;

always_ff @(posedge clk) begin
    if (ph == 3'd0 && hc == 9'd128 && vc == FRESH_VC) rs_pend <= 1'b1;
    else if (rs_do || (ld == 8'd16 && dp == P_SPR && !d_hold)) rs_pend <= 1'b0;
    if (reset) rs_pend <= 1'b0;
end
wire  [9:0] s_mapy = s_my[sk];

// sprite visibility (shared by scanner and drawer through these functions)
function automatic logic spr_big(input logic [7:0] code, input logic sj);
    spr_big = sj ? code[7] : code[7:6] == 2'b11;
endfunction

function automatic logic [9:0] spr_row(input logic [7:0] yb, input logic [7:0] y, input logic big);
    spr_row = {2'b00, yb} + {2'b00, y} - (big ? 10'd224 : 10'd240);
endfunction

function automatic logic spr_vis(input logic [9:0] r, input logic big);
    spr_vis = !r[9] && r < (big ? 10'd32 : 10'd16);
endfunction

// quadrant row index within the sprite region: q = quadrant column on screen (0 = left)
function automatic logic [10:0] spr_key(input logic [7:0] code, attr, input logic [9:0] r, input logic big, input logic [1:0] q);
    logic [4:0] rr;
    logic [1:0] qx;
    rr = attr[7] ? (big ? 5'd31 : 5'd15) - r[4:0] : r[4:0];
    qx = attr[6] ? (big ? 2'd3 : 2'd1) - q : q;
    spr_key = big ? {code[6:0], rr[4], qx[1], rr[3], qx[0]} : {1'b0, code, rr[3], qx[0]};
endfunction

wire [9:0] m_h  = lheight(m_k, is_senjyo);
wire [16:0] m_hs = {7'd0, m_h} << m_i;
wire [16:0] m_rv = m_v >= m_hs ? m_v - m_hs : m_v;
wire  [9:0] m_res = m_rv[9:0];

always_comb begin
    job_valid  = sst == S_JOB;
    job_slot   = k_slot;
    job_row    = k_base + {6'd0, k_key};
    job_stride = k_stride;
    job_code   = s_code;            // bg: the tile code (lcode) the drawer colours with
end

always_ff @(posedge clk) begin
    case (sst)
        S_IDLE:
            if (rs_do) begin
                // drop the passes scanned ahead (prefetch kept): scan the frame again from line 16
                sp      <= P_SPR;
                ls      <= 8'd16;
                ns_done <= nd_done;
            end else if (!clr_busy && !s_lock && (ns_done - nd_done) <= LOOK8 && !(sp == P_SPR && ls == 8'd16 && ld != 8'd16)) begin
                s_i <= 5'd0;
                s_q <= 2'd0;
                case (sp)
                    P_SPR:   sst <= S_LINE;
                    P_FG:    sst <= S_F0;
                    default: sst <= S_B0;
                endcase
            end
        S_LINE: begin
            s_fl <= flip;
            s_yb <= ls ^ {8{flip}};
            r_fl[ls[2:0]]  <= flip;
            r_yb[ls[2:0]]  <= ls ^ {8{flip}};
            r_sx3[ls[2:0]] <= sx3;
            r_sx2[ls[2:0]] <= sx2;
            r_sx1[ls[2:0]] <= sx1;
            r_str[ls[2:0]] <= sfb ? 8'd0 : stripes;
            m_k <= 2'd0;
            m_i <= 3'd7;
            m_v <= {1'b0, sy3} + {9'd0, ls ^ {8{flip}}};
            sst <= S_MOD;
        end
        S_MOD: begin
            // map y = (board line + scroll y) mod map height, by restoring division (8 steps)
            if (m_v >= m_hs) m_v <= m_v - m_hs;
            m_i <= m_i - 3'd1;
            if (m_i == 3'd0) begin
                s_my[m_k] <= m_res;
                if (m_k == 2'd0) r_my3[ls[2:0]] <= m_res;
                if (m_k == 2'd1) r_my2[ls[2:0]] <= m_res;
                if (m_k == 2'd2) r_my1[ls[2:0]] <= m_res;
                m_i <= 3'd7;
                m_k <= m_k + 2'd1;
                m_v <= {1'b0, m_k == 2'd0 ? sy2 : sy1} + {9'd0, s_yb};
                if (m_k == 2'd2) sst <= S_S0;
            end
        end

        // sprites
        S_S0: sst <= S_S1;
        S_S1: begin s_y <= spr_q; sst <= S_S2; end
        S_S2: begin s_code <= spr_q; sst <= S_S3; end
        S_S3: begin
            s_attr <= spr_q;
            s_big  <= spr_big(s_code, is_senjyo);
            s_r    <= spr_row(s_yb, s_y, spr_big(s_code, is_senjyo));
            s_q    <= 2'd0;
            s_nq   <= spr_big(s_code, is_senjyo) ? 2'd3 : 2'd1;
            if (spr_vis(spr_row(s_yb, s_y, spr_big(s_code, is_senjyo)), spr_big(s_code, is_senjyo))) sst <= S_SQ;
            else if (s_i == 5'd31) sst <= S_END;
            else begin
                s_i <= s_i + 5'd1;
                sst <= S_S0;
            end
        end
        S_SQ: begin
            k_slot   <= {1'b1, s_r[3] ^ s_attr[7], s_i, s_q};
            k_key    <= spr_key(s_code, s_attr, s_r, s_big, s_q);
            k_x      <= 4'd0;
            k_base   <= base_spr[19:3];
            k_stride <= 2'd2;
            k_ret    <= S_SQ;
            s_q      <= s_q + 2'd1;
            sst      <= S_KCHK;
            if (s_q == s_nq) begin
                // last quadrant: return to the next sprite
                k_ret <= (s_i == 5'd31) ? S_END : S_S0;
                s_i   <= s_i + 5'd1;
            end
        end

        // bg layer: 16 tiles x 2 half columns
        S_B0: sst <= S_B1;
        S_B1: begin
            s_code <= lcode(sk, sk == 2'd0 ? b3_q : sk == 2'd1 ? b2_q : b1_q, bg3_big);
            s_q    <= 2'd0;
            sst    <= S_BH;
        end
        S_BH: begin
            k_slot   <= {1'b0, s_mapy[3], sk, s_i[3:0], s_q[0]};
            k_key    <= {1'b0, s_code, s_mapy[3], s_q[0]};
            k_x      <= 4'd0;
            k_base   <= lbase(sk, base_bg1, base_bg2, base_bg3);
            k_stride <= (sk == 2'd0 && !bg3_big) ? 2'd0 : 2'd1;
            s_q      <= s_q + 2'd1;
            // senjyo blank tiles (bg1 / bg2 128-255) are fetched too (rows past the loaded half, unused): the drawer
            // reads the code from the slot and leaves them transparent
            k_ret    <= S_BH;
            sst      <= S_KCHK;
            if (s_q[0]) begin
                s_i   <= s_i + 5'd1;
                k_ret <= s_i[3:0] == 4'd15 ? S_END : S_B0;
            end
        end

        // fg: 32 columns
        S_F0: sst <= S_F1;
        S_F1: begin
            s_fs <= sfb ? 8'd0 : rg_q;
            sst  <= S_F2;
        end
        S_F2: sst <= S_F3;
        S_F3: begin
            // S_F2 / S_F3 run twice: the code byte (s_q 0), then the colour byte (s_q 1)
            s_code   <= fv_q;
            sst      <= S_F2;
            if (s_q == 2'd0) begin
                s_q <= 2'd1;
            end else begin
                s_q      <= 2'd0;
                k_slot   <= {1'b0, fs_my[3], 2'b11, s_i};
                k_key    <= {2'b00, fv_q[4], s_code};
                k_x      <= {fv_q[2:0], fv_q[7]};
                k_base   <= base_fg[19:3];
                k_stride <= 2'd0;
                s_i      <= s_i + 5'd1;
                k_ret    <= s_i == 5'd31 ? S_END : S_F0;
                sst      <= S_KCHK;
            end
        end

        // key check: compare, on a miss write the key and queue the job
        S_KCHK: sst <= S_KCMP;
        S_KCMP:
            if ({kb_q, ka_q} == {1'b1, k_x, k_key}) sst <= k_ret;
            else sst <= S_JOB;
        S_JOB:
            if (job_ready) sst <= k_ret;

        default: begin
            // S_END: record the pass's job count
            target[ns_done[4:0]] <= issued;
            ns_done <= ns_done + 8'd1;
            if (sp == P_FG) begin
                sp <= P_SPR;
                ls <= ls == 8'd239 ? 8'd16 : ls + 8'd1;
            end else sp <= sp + 3'd1;
            sst <= S_IDLE;
        end
    endcase
    if (sst == S_JOB && job_ready) issued <= issued + 12'd1;
    if (reset) begin
        sst     <= S_IDLE;
        sp      <= P_SPR;
        ls      <= 8'd16;
        ns_done <= 8'd0;
        issued  <= 12'd0;
        s_q     <= 2'd0;
    end
end

// fg map y of the column being scanned
assign fs_my = s_yb + s_fs;

// scanner RAM addresses
logic  [6:0] s_spr_a;
logic [10:0] s_fv_a, s_bv_a;
always_comb begin
    s_spr_a = {s_i, 2'd2};
    case (sst)
        S_S1: s_spr_a = {s_i, 2'd0};
        S_S2: s_spr_a = {s_i, 2'd1};
        default: ;
    endcase
    s_bv_a = {1'b0, s_mapy[9:4], s_i[3:0]};
    s_fv_a = {s_q[0], fs_my[7:3], s_i};
end

// key RAM: port A = low bytes 0-255, port B = high bytes 256-511
always_comb begin
    ka_a  = {2'b00, k_slot};
    kb_a  = {2'b01, k_slot};
    ka_d  = k_key[7:0];
    kb_d  = {1'b1, k_x, k_key[10:8]};
    ka_we = sst == S_KCMP && {kb_q, ka_q} != {1'b1, k_x, k_key};
    kb_we = ka_we;
    if (clr_busy) begin
        ka_a  = {2'b00, clr_cnt};
        kb_a  = {2'b01, clr_cnt};
        ka_d  = 8'd0;
        kb_d  = 8'd0;
        ka_we = 1'b1;
        kb_we = 1'b1;
    end
end

//--------------------------------------------------------------------------- drawer

localparam logic [5:0]
    D_IDLE = 6'd0,  D_GO   = 6'd1,  D_WAIT = 6'd2,
    D_S0   = 6'd3,  D_S1   = 6'd4,  D_S2   = 6'd5,  D_S3   = 6'd6,  D_S4 = 6'd7,
    D_Q0   = 6'd8,  D_Q1   = 6'd9,  D_Q2   = 6'd10, D_Q3   = 6'd11, D_QP = 6'd12,
    D_P0   = 6'd13,
    D_B0   = 6'd14, D_B1   = 6'd15, D_B2   = 6'd16, D_B3   = 6'd17, D_BP = 6'd18, D_B4 = 6'd32,
    D_F0   = 6'd19, D_F1   = 6'd20, D_F2   = 6'd21, D_F3   = 6'd22, D_F4 = 6'd23, D_F5 = 6'd24, D_F6 = 6'd25,
    D_FP   = 6'd26, D_END  = 6'd27, D_DR1  = 6'd28, D_DR2 = 6'd29, D_F7 = 6'd30;

localparam logic [1:0] M_SPR = 2'd0, M_P0 = 2'd1, M_BG = 2'd2, M_FG = 2'd3;

logic  [5:0] dst;
logic        skip;
assign dst_w = dst;
logic        d_fl;
logic  [7:0] d_yb;
logic  [4:0] d_i;
logic  [1:0] d_q, d_nq;
logic  [2:0] d_j;
logic  [7:0] d_y, d_code, d_attr, d_x, d_fs, d_red, d_yel;
logic  [9:0] d_r;
logic        d_big;
logic  [7:0] d_p0, d_p1, d_p2;
logic  [7:0] d_lx;                      // P0 pixel counter
logic  [3:0] st_pen;
logic [12:0] st_cnt;
logic  [7:0] d_my;

wire  [1:0] dk     = dp[1:0] - 2'd1;
wire  [9:0] d_mapy = dk == 2'd0 ? r_my3[ld[2:0]] : dk == 2'd1 ? r_my2[ld[2:0]] : r_my1[ld[2:0]];
wire  [7:0] d_sx   = dk == 2'd0 ? r_sx3[ld[2:0]] : dk == 2'd1 ? r_sx2[ld[2:0]] : r_sx1[ld[2:0]];
wire  [7:0] d_str  = r_str[ld[2:0]];
wire  [8:0] st_w   = {1'b0, d_str} + 9'd1;   // stripe width = register + 1 (8 bits)

// line scheduling (Bomb Jack): t = V - 248 (0-263); line y is shown at t = y + 8
wire  [8:0] t_now = vc - 9'd248;
wire  [9:0] d_raw = {2'b00, ld} + 10'd8 - {1'b0, t_now};
wire  [9:0] delta = d_raw[9] ? d_raw + 10'd264 : d_raw;
wire        go    = delta != 10'd0 && delta <= LEAD[9:0];
wire        late  = delta == 10'd0 || delta > 10'd232;

wire [11:0] jdiff  = done_cnt - target[nd_done[4:0]];
wire        jobs_ok = !jdiff[11];

// pixel op (stage 2 below)
logic        op2_v, op2_clr, op2_fl;
logic  [1:0] op2_m, op2_pri;
logic  [7:0] op2_x, op2_sval;
logic  [8:0] op2_idx;
logic        op2_opq;
logic  [1:0] op2_line;
logic        lw_we;
logic  [7:0] lw_x, lw_d;

// pixel op (stage 1)
logic        op_v, op_clr;
logic  [1:0] op_m, op_pri;
logic  [7:0] op_x, op_sval;
logic  [8:0] op_idx;
logic        op_opq;

// fg row inside the char (flip y from the colour byte)
wire  [2:0] f_ty  = d_my[2:0] ^ {3{d_attr[7]}};
wire  [2:0] f_tyq = d_my[2:0] ^ {3{sc_q[7]}};     // D_F4: the colour byte is on sc_q
wire  [7:0] ry    = d_yb - 8'd96;
wire        r_on  = d_yb >= 8'd96 && d_yb <= 8'd159 && d_i[4:3] == 2'b11;

// sprite quadrant pixel
wire  [4:0] q_rr   = d_attr[7] ? (d_big ? 5'd31 : 5'd15) - d_r[4:0] : d_r[4:0];
wire  [2:0] q_bit  = d_attr[6] ? d_j : 3'd7 - d_j;
wire  [2:0] q_pen  = {d_p0[q_bit], d_p1[q_bit], d_p2[q_bit]};
wire  [8:0] q_x    = {1'b0, d_x} + {4'd0, d_q, 3'd0} + {6'd0, d_j};

// bg pixel
wire  [2:0] b_bit  = 3'd7 - d_j;
wire  [2:0] b_pen  = {d_p0[b_bit], d_p1[b_bit], d_p2[b_bit]};
wire  [7:0] b_x    = {d_i, d_j} - d_sx;

// fg pixel
wire  [2:0] f_pen  = {d_p0[b_bit], d_p1[b_bit], d_p2[b_bit]};

always_ff @(posedge clk) begin
    op_v   <= 1'b0;
    op_clr <= 1'b0;
    case (dst)
        D_IDLE:
            if (!clr_busy && ns_done != nd_done) begin
                d_fl <= r_fl[ld[2:0]];
                d_yb <= r_yb[ld[2:0]];
                if (dp == P_SPR) dst <= D_GO;
                else dst <= skip ? D_END : D_WAIT;
            end
        D_GO:
            if (go) begin
                skip <= 1'b0;
                dst  <= D_WAIT;
            end else if (late) begin
                skip <= 1'b1;
                dst  <= D_END;
            end
        D_WAIT:
            if (jobs_ok && !((dp == P_SPR || dp == P_FG) && sp == dp && sst != S_IDLE)) begin
                d_i <= 5'd0;
                d_q <= 2'd0;
                case (dp)
                    P_SPR:   dst <= D_S0;
                    P_FG:    dst <= D_F0;
                    default: dst <= D_B0;
                endcase
            end

        // sprites 0 -> 31 into the sprite line buffer
        D_S0: dst <= D_S1;
        D_S1: begin d_y <= spr_q; dst <= D_S2; end
        D_S2: begin d_code <= spr_q; dst <= D_S3; end
        D_S3: begin d_attr <= spr_q; dst <= D_S4; end
        D_S4: begin
            d_x   <= spr_q;
            d_big <= spr_big(d_code, is_senjyo);
            d_r   <= spr_row(d_yb, d_y, spr_big(d_code, is_senjyo));
            d_nq  <= spr_big(d_code, is_senjyo) ? 2'd3 : 2'd1;
            d_q   <= 2'd0;
            if (spr_vis(spr_row(d_yb, d_y, spr_big(d_code, is_senjyo)), spr_big(d_code, is_senjyo))) dst <= D_Q0;
            else if (d_i == 5'd31) begin
                d_lx   <= 8'd0;
                st_pen <= 4'd0;
                st_cnt <= 13'd0;
                dst    <= D_P0;
            end else begin
                d_i <= d_i + 5'd1;
                dst <= D_S0;
            end
        end
        D_Q0: dst <= D_Q1;
        D_Q1: begin d_p0 <= sc_q; dst <= D_Q2; end
        D_Q2: begin d_p1 <= sc_q; dst <= D_Q3; end
        D_Q3: begin d_p2 <= sc_q; d_j <= 3'd0; dst <= D_QP; end
        D_QP: begin
            op_v    <= !q_x[8];
            op_m    <= M_SPR;
            op_x    <= q_x[7:0];
            op_sval <= {d_attr[5:4], d_attr[2:0], q_pen};
            op_pri  <= d_attr[5:4];
            op_opq  <= q_pen != 3'd0;
            d_j     <= d_j + 3'd1;
            if (d_j == 3'd7) begin
                d_q <= d_q + 2'd1;
                if (d_q == d_nq) begin
                    if (d_i == 5'd31) begin
                        d_lx   <= 8'd0;
                        st_pen <= 4'd0;
                        st_cnt <= 13'd0;
                        dst    <= D_DR1;
                    end else begin
                        d_i <= d_i + 5'd1;
                        dst <= D_S0;
                    end
                end else dst <= D_Q0;
            end
        end
        D_DR1: dst <= D_DR2;            // drain the sprite writes before P0 reads them
        D_DR2: dst <= D_P0;

        // P0: sprites pri 0 over the stripes
        D_P0: begin
            op_v   <= 1'b1;
            op_m   <= M_P0;
            op_x   <= d_lx;
            op_idx <= d_str == 8'hFF ? 9'd0 : {5'b11000, st_pen};
            if (st_cnt + 13'd16 >= {4'd0, st_w}) begin
                st_pen <= st_pen + 4'd1;
                st_cnt <= st_cnt + 13'd16 - {4'd0, st_w};
            end else st_cnt <= st_cnt + 13'd16;
            d_lx <= d_lx + 8'd1;
            if (d_lx == 8'd255) dst <= D_END;
        end

        // bg layer: 32 half columns in map order; the tile code comes from the slot (the map read that chose the
        // pixels), not from the map again
        D_B0: dst <= D_B1;
        D_B1: begin d_code <= sc_q; dst <= D_B2; end
        D_B2: begin d_p0 <= sc_q; dst <= D_B3; end
        D_B3: begin d_p1 <= sc_q; dst <= D_B4; end
        D_B4: begin d_p2 <= sc_q; d_j <= 3'd0; dst <= D_BP; end
        D_BP: begin
            op_v   <= 1'b1;
            op_m   <= M_BG;
            op_x   <= b_x;
            op_idx <= {1'b0, dk == 2'd0 ? 2'b11 : dk == 2'd1 ? 2'b10 : 2'b01, lcolor(dk, d_code, is_senjyo), b_pen};
            op_opq <= b_pen != 3'd0 && !lblank(dk, d_code, is_senjyo);
            op_pri <= dk + 2'd1;
            op_clr <= dk == 2'd2;
            d_j    <= d_j + 3'd1;
            if (d_j == 3'd7) begin
                d_i <= d_i + 5'd1;
                dst <= d_i == 5'd31 ? D_END : D_B0;
            end
        end

        // fg: 32 columns, radar over columns 24-31
        D_F0: dst <= D_F1;
        D_F1: begin
            d_fs <= sfb ? 8'd0 : rg_q;
            dst  <= D_F2;
        end
        D_F2: begin
            d_my <= d_yb + d_fs;
            dst  <= D_F3;
        end
        // the colour byte comes from the slot (the fg video read that chose the pixels)
        D_F3: dst <= D_F4;
        D_F4: begin d_attr <= sc_q; d_red <= rd_q; dst <= D_F5; end
        D_F5: begin d_p0 <= sc_q; d_yel <= rd_q; dst <= D_F6; end
        D_F6: begin d_p1 <= sc_q; dst <= D_F7; end
        D_F7: begin d_p2 <= sc_q; d_j <= 3'd0; dst <= D_FP; end
        D_FP: begin
            op_v   <= 1'b1;
            op_m   <= M_FG;
            op_x   <= {d_i, d_j};
            if (r_on && d_yel[d_j]) begin
                op_idx <= 9'd401;
                op_opq <= 1'b1;
            end else if (r_on && d_red[d_j]) begin
                op_idx <= 9'd400;
                op_opq <= 1'b1;
            end else begin
                op_idx <= {3'b000, d_attr[2:0], f_pen};
                op_opq <= f_pen != 3'd0 || (is_senjyo && d_i[4:3] == 2'b11);
            end
            d_j <= d_j + 3'd1;
            if (d_j == 3'd7) begin
                d_i <= d_i + 5'd1;
                dst <= d_i == 5'd31 ? D_END : D_F0;
            end
        end

        default: begin
            // D_END: let the last pixel ops land, then finish the pass
            if (!op_v && !op2_v) begin
                nd_done <= nd_done + 8'd1;
                if (dp == P_FG) begin
                    dp   <= P_SPR;
                    ld   <= ld == 8'd239 ? 8'd16 : ld + 8'd1;
                    skip <= 1'b0;
                end else dp <= dp + 3'd1;
                dst <= D_IDLE;
            end
        end
    endcase
    if (rs_do) dst <= D_IDLE;           // frame restart: line 16's SPR pass is scanned again
    if (reset) begin
        dst     <= D_IDLE;
        dp      <= P_SPR;
        ld      <= 8'd16;
        nd_done <= 8'd0;
        skip    <= 1'b0;
        op_v    <= 1'b0;
    end
end

// drawer RAM addresses (the scanner owns a layer's map RAM while it scans that layer; the two never share a layer)
logic  [6:0] d_spr_a;
always_comb begin
    d_spr_a = {d_i, 2'd2};
    case (dst)
        D_S1: d_spr_a = {d_i, 2'd0};
        D_S2: d_spr_a = {d_i, 2'd1};
        D_S3: d_spr_a = {d_i, 2'd3};
        default: ;
    endcase

    // slot cache reads
    sc_ra = {1'b1, q_rr[3], d_i, d_q, 2'd0, q_rr[2:0]};
    case (dst)
        D_Q0: sc_ra = {1'b1, q_rr[3], d_i, d_q, 2'd0, q_rr[2:0]};
        D_Q1: sc_ra = {1'b1, q_rr[3], d_i, d_q, 2'd1, q_rr[2:0]};
        D_Q2: sc_ra = {1'b1, q_rr[3], d_i, d_q, 2'd2, q_rr[2:0]};
        D_B0: sc_ra = {1'b0, d_mapy[3], dk, d_i, 2'd3, 3'd0};
        D_B1: sc_ra = {1'b0, d_mapy[3], dk, d_i, 2'd0, d_mapy[2:0]};
        D_B2: sc_ra = {1'b0, d_mapy[3], dk, d_i, 2'd1, d_mapy[2:0]};
        D_B3: sc_ra = {1'b0, d_mapy[3], dk, d_i, 2'd2, d_mapy[2:0]};
        D_F3: sc_ra = {1'b0, d_my[3], 2'b11, d_i, 2'd3, 3'd0};
        D_F4: sc_ra = {1'b0, d_my[3], 2'b11, d_i, 2'd0, f_tyq};
        D_F5: sc_ra = {1'b0, d_my[3], 2'b11, d_i, 2'd1, f_ty};
        D_F6: sc_ra = {1'b0, d_my[3], 2'b11, d_i, 2'd2, f_ty};
        default: ;
    endcase
    rd_a = {dst == D_F4, ry[5:0], d_i[2:0]};
end

assign rg_a  = {1'b0, sst == S_F0 || sst == S_F1 ? s_i : d_i};
assign spr_a = (sp == P_SPR && sst != S_IDLE) ? s_spr_a : d_spr_a;
assign fv_a  = s_fv_a;                  // fg video: only the scanner reads it
assign b3_a  = s_bv_a;                  // bg maps: only the scanner reads them
assign b2_a  = s_bv_a;
assign b1_a  = s_bv_a;

//--------------------------------------------------------------------------- pixel stage 2


always_ff @(posedge clk) begin
    op2_v    <= op_v;
    op2_clr  <= op_clr && op_v;
    op2_m    <= op_m;
    op2_pri  <= op_pri;
    op2_x    <= op_x;
    op2_sval <= op_sval;
    op2_idx  <= op_idx;
    op2_opq  <= op_opq;
    op2_fl   <= d_fl;
    op2_line <= ld[1:0];
    lw_we    <= sl_we;
    lw_x     <= sl_wa[7:0];
    lw_d     <= sl_wd;
    if (reset) op2_v <= 1'b0;
end

assign sl_ra = {2'b00, op_x};

wire [7:0] slb  = (lw_we && lw_x == op2_x) ? lw_d : sl_q;
wire       s_on = slb[2:0] != 3'd0;
wire [8:0] s_ix = {3'b101, slb[5:0]};

always_comb begin
    sl_we = 1'b0;
    sl_wa = {2'b00, op2_x};
    sl_wd = op2_sval;
    cl_we = 1'b0;
    cl_wa = {op2_line, op2_x ^ {8{op2_fl}}};
    cl_wd = op2_idx;
    if (op2_v) begin
        case (op2_m)
            M_SPR:
                sl_we = op2_opq && (!s_on || op2_pri > slb[7:6]);
            M_P0: begin
                cl_we = 1'b1;
                if (s_on && slb[7:6] == 2'd0) cl_wd = s_ix;
            end
            M_BG: begin
                if (s_on && slb[7:6] == op2_pri) begin
                    cl_we = 1'b1;
                    cl_wd = s_ix;
                end else cl_we = op2_opq;
                if (op2_clr) begin
                    sl_we = 1'b1;
                    sl_wd = 8'd0;
                end
            end
            default:
                cl_we = op2_opq;
        endcase
    end
    if (clr_busy) begin
        sl_we = 1'b1;
        sl_wa = {2'b00, clr_cnt[7:0]};
        sl_wd = 8'd0;
    end
end

//--------------------------------------------------------------------------- display

wire  [8:0] dline  = vc - 9'd256;
wire        act_h  = hc[8];
wire        act_v  = vc >= 9'd272 && vc <= 9'd495;
logic [8:0] px_idx;
logic [7:0] px_pal;

assign cl_ra = {dline[1:0], hc[7:0]};
assign pal_a = cl_q;

wire  [9:0] hd  = {1'b0, hc} - 10'd176 - {{6{h_adj[3]}}, h_adj};
wire  [9:0] vd0 = {1'b0, t_now} - {{6{v_adj[3]}}, v_adj};
wire  [9:0] vd  = vd0[9] ? vd0 + 10'd264 : vd0 >= 10'd264 ? vd0 - 10'd264 : vd0;

// IIBBGGRR: each 2-bit gun, with the 2 intensity bits below it when non-zero
function automatic logic [7:0] gun(input logic [1:0] c, input logic [1:0] i);
    gun = c != 2'd0 ? {c, i, c, i} : 8'd0;
endfunction

always_ff @(posedge clk) begin
    ce_pix <= ph == 3'd6;
    if (ph == 3'd2) begin
        px_idx <= cl_q;
        px_pal <= pal_q;
    end
    if (ce_pix) begin
        video_hblank <= !act_h;
        video_vblank <= !act_v;
        video_hs     <= hd < 10'd32;
        video_vs     <= vd < 10'd8;
        if (act_h && act_v) begin
            if (px_idx == 9'd400) begin
                video_r <= 8'hFF; video_g <= 8'h00; video_b <= 8'h00;
            end else if (px_idx == 9'd401) begin
                video_r <= 8'hFF; video_g <= 8'hFF; video_b <= 8'h00;
            end else begin
                video_r <= gun(px_pal[1:0], px_pal[7:6]);
                video_g <= gun(px_pal[3:2], px_pal[7:6]);
                video_b <= gun(px_pal[5:4], px_pal[7:6]);
            end
        end else begin
            video_r <= 8'd0;
            video_g <= 8'd0;
            video_b <= 8'd0;
        end
    end
end

`ifdef VERILATOR
// Sim only, with the plusarg +sjstat: one "SJSTAT" line per frame. drop = lines skipped as late (D_GO), bad = lines
// shown while not complete (skipped, or still being composed when the display reached them), jobs = fetch jobs
// queued, maxq = most jobs queued but not written, minm = fewest lines left before display when a line completed,
// wait = longest drawer wait for a pass's jobs (clocks).
logic [8:0] sim_tag [4];
int         sim_frame = 1, sim_drop = 0, sim_bad = 0, sim_jobs = 0, sim_maxq = 0, sim_minm = 999, sim_wait = 0,
            sim_wcur = 0, sim_lines = 0;
logic       sim_acth_q = 1'b0, sim_actv_q = 1'b0, sim_on;
initial sim_on = $test$plusargs("sjstat") != 0;
wire [11:0] sim_qn = issued - done_cnt;
int         sim_csc = 0, sim_ccl = 0, sim_csl = 0, sim_nchk = 0, sim_nbad = 0, sim_tl = -1;
initial void'($value$plusargs("sjtrace=%d", sim_tl));
int         sim_crow [512], sim_cstr [512], sim_ccode [512], sim_cval [512];   // sim-only checker state (not board RAM)
logic        sim_use = 1'b0;
logic [13:0] sim_ra;
initial for (int k = 0; k < 512; k = k + 1) sim_cval[k] = 0;
always_ff @(posedge clk) begin
    sim_acth_q <= act_h;
    sim_actv_q <= act_v;
    if (dst == D_GO && !go && late) sim_drop <= sim_drop + 1;
    if (dst == D_GO && go) sim_tag[ld[1:0]] <= {1'b0, ld};
    if (dst == D_END && !op_v && !op2_v && dp == P_FG && !skip) begin
        sim_tag[ld[1:0]] <= {1'b1, ld};
        sim_lines <= sim_lines + 1;
        if (int'(delta) < sim_minm || late) sim_minm <= late ? 0 : int'(delta);
    end
    if (sst == S_JOB && job_ready) sim_jobs <= sim_jobs + 1;
    if (int'({20'd0, sim_qn}) > sim_maxq) sim_maxq <= int'({20'd0, sim_qn});
    // collisions whose read data is used: slot cache (fetch write vs drawer capture), composed lines (drawer write vs
    // displayed pixel), sprite line buffer (bypassed by lw_*)
    if (sc_we && sc_wa == sc_ra && (dst == D_Q0 || dst == D_Q1 || dst == D_Q2 || dst == D_B0 || dst == D_B1 ||
        dst == D_B2 || dst == D_B3 || dst == D_F3 || dst == D_F4 || dst == D_F5 || dst == D_F6)) sim_csc <= sim_csc + 1;
    if (cl_we && cl_wa == cl_ra && ph == 3'd1 && act_h && act_v) sim_ccl <= sim_ccl + 1;
    if (sl_we && sl_wa == sl_ra && op_v) sim_csl <= sim_csl + 1;
    if (dst == D_WAIT && !jobs_ok) sim_wcur <= sim_wcur + 1;
    else begin
        if (sim_wcur > sim_wait) sim_wait <= sim_wcur;
        sim_wcur <= 0;
    end
    if (act_h && !sim_acth_q && act_v && sim_tag[dline[1:0]] != {1'b1, dline[7:0]}) sim_bad <= sim_bad + 1;
`ifdef SJ_SLOTCHK
    // slot check (build with -DSJ_SLOTCHK, board_tb harness only): every slot byte the drawer captures against the
    // index-0 image row its last queued job claims (harness image board_tb.ddr.img; byte 24 = the job's code byte)
    if (sst == S_JOB && job_ready) begin
        sim_crow[k_slot]  <= int'(job_row);
        sim_cstr[k_slot]  <= int'(k_stride);
        sim_ccode[k_slot] <= int'(job_code);
        sim_cval[k_slot]  <= 1;
    end
    sim_use <= dst == D_Q0 || dst == D_Q1 || dst == D_Q2 || dst == D_B0 || dst == D_B1 || dst == D_B2 ||
               dst == D_B3 || dst == D_F3 || dst == D_F4 || dst == D_F5 || dst == D_F6;
    sim_ra  <= sc_ra;
    if (sim_use && sim_cval[sim_ra[13:5]] != 0) begin
        logic [7:0] e;
        logic [16:0] sr;
        sr = sim_cstr[sim_ra[13:5]] == 0 ? 17'h200 : sim_cstr[sim_ra[13:5]] == 1 ? 17'h400 : 17'h800;
        if (sim_ra[4:3] == 2'd3) e = 8'(sim_ccode[sim_ra[13:5]]);
        else e = board_tb.ddr.img[22'({17'(sim_crow[sim_ra[13:5]]) + 17'(sim_ra[4:3]) * sr, sim_ra[2:0]})];
        sim_nchk <= sim_nchk + 1;
        if (sc_q != e) begin
            sim_nbad <= sim_nbad + 1;
            if (sim_nbad < 10) $display("SJSLOT f=%0d line=%0d dst=%0d ra=%04x got=%02x want=%02x", sim_frame, ld,
                                        dst, sim_ra, sc_q, e);
        end
    end
`endif
    // +sjtrace=<line>: sprite pass trace of one line
    if (sim_tl >= 0 && int'(ld) == sim_tl) begin
        if (dst == D_S4)
            $display("SJTR f=%0d spr %0d yb=%0d y=%02x code=%02x attr=%02x x=%02x r=%0d vis=%0d", sim_frame, d_i, d_yb, d_y,
                     d_code, d_attr, spr_q, spr_row(d_yb, d_y, spr_big(d_code, is_senjyo)),
                     spr_vis(spr_row(d_yb, d_y, spr_big(d_code, is_senjyo)), spr_big(d_code, is_senjyo)));
        if (dst == D_QP && d_j == 3'd0)
            $display("SJTR f=%0d  q%0d slot=%03x p=%02x %02x %02x rr=%0d", sim_frame, d_q, sc_ra[13:5], d_p0, d_p1, d_p2, q_rr);
        if (op2_v && op2_m == M_SPR && sl_we) $display("SJTR f=%0d   slw x=%0d d=%02x", sim_frame, sl_wa, sl_wd);
        if (op2_v && op2_m != M_SPR && cl_we && cl_wd[8:6] == 3'b101) $display("SJTR f=%0d   cl spr x=%0d idx=%03x m=%0d", sim_frame, op2_x, cl_wd, op2_m);
    end
    if (!act_v && sim_actv_q) begin
        if (sim_on) $display("SJSTAT f=%0d drop=%0d bad=%0d lines=%0d jobs=%0d maxq=%0d minm=%0d wait=%0d colsc=%0d colcl=%0d colsl=%0d slotchk=%0d slotbad=%0d",
                 sim_frame, sim_drop, sim_bad, sim_lines, sim_jobs, sim_maxq, sim_minm, sim_wait, sim_csc, sim_ccl, sim_csl,
                 sim_nchk, sim_nbad);
        sim_csc <= 0; sim_ccl <= 0; sim_csl <= 0; sim_nchk <= 0;
        sim_frame <= sim_frame + 1;
        sim_drop  <= 0; sim_bad  <= 0; sim_jobs <= 0; sim_maxq <= 0; sim_minm <= 999; sim_wait <= 0; sim_lines <= 0;
    end
end
`endif

endmodule
