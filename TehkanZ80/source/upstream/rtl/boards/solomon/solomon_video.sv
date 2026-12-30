//============================================================================
//
//  solomon_video.sv - Solomon's Key line renderer and display (TehkanZ80 variant 5)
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
//  Raster: H 128-511 (active 256-511), V 248-511 (active 272-495); screen line y = V - 256. Line y (16-239) is
//  composed into block 12 slot y[1:0] up to LEAD lines ahead, board line vl = y ^ flip, pixel vx at vx ^ flip.
//  Per line: prefetch every fg / bg row and sprite row (solomon_fetch), wait for idle, draw fg over bg (fg pen 0
//  clear) then sprites 31 -> 0 (pen 0 clear, sprite 0 on top); a draw-phase miss refetches and retries.
//  fg: 32 x 32 tiles, code = video + 256 * colour[2:0], palette colour[6:4] (0-127). bg: same, palette 128-255, flip X
//  colour[7], flip Y colour[3]. Tiles 8 x 8 x 4 packed (high nibble first).
//  Sprites: 32 x {code, attr, y, x}: code + 256 * attr[4], palette attr[3:1], flip X / Y attr[6] / [7]; 16 x 16,
//  4 planes 0x4000 apart (plane 0 = pen bit 3), quarter rows at +0 / +8 (right) / +16 (lower); top = 241 - y
//  (flipped: 239 - y); pixels past x 255 dropped.
//  Palette: 256 x {GGGGRRRR, ----BBBB} (little endian).
module solomon_video #(parameter int LEAD = 3)
(
    input  logic        clk,
    input  logic        reset,

    input  logic  [2:0] ph,
    input  logic  [8:0] hc,
    input  logic  [8:0] vc,

    input  logic        flip,
    input  logic [20:0] base_fg,
    input  logic [20:0] base_bg,
    input  logic [20:0] base_spr,
    input  logic  [3:0] h_adj,
    input  logic  [3:0] v_adj,

    output logic [10:0] fv_a,
    input  logic  [7:0] fv_q,
    input  logic        fv_wwe,
    input  logic [10:0] fv_wa,
    input  logic  [7:0] fv_wd,

    output logic [10:0] bv_a,
    input  logic  [7:0] bv_q,
    input  logic        bv_wwe,
    input  logic [10:0] bv_wa,
    input  logic  [7:0] bv_wd,

    output logic  [6:0] spr_a,
    input  logic  [7:0] spr_q,
    input  logic        spr_wwe,
    input  logic  [6:0] spr_wa,
    input  logic  [7:0] spr_wd,

    output logic  [8:0] pal_a,
    input  logic  [7:0] pal_q,

    output logic [13:0] cd_ra,
    input  logic  [7:0] cd_q,
    output logic [13:0] cd_wa,
    output logic  [7:0] cd_wd,
    output logic        cd_we,
    output logic [10:0] ct_ra,
    input  logic  [7:0] ct_q,
    output logic [10:0] ct_wa,
    output logic  [7:0] ct_wd,
    output logic        ct_we,

    output logic  [9:0] lb_wa,
    output logic  [7:0] lb_wd,
    output logic        lb_we,
    output logic  [9:0] lb_ra,
    input  logic  [7:0] lb_q,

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

//--------------------------------------------------------------------------- reads that meet a port-A write

logic       ffwd, bfwd, sfwd;
logic [7:0] ffwd_d, bfwd_d, sfwd_d;
wire  [7:0] fq = ffwd ? ffwd_d : fv_q;
wire  [7:0] bq = bfwd ? bfwd_d : bv_q;
wire  [7:0] oq = sfwd ? sfwd_d : spr_q;

always_ff @(posedge clk) begin
    ffwd   <= fv_wwe && fv_wa == fv_a;
    ffwd_d <= fv_wd;
    bfwd   <= bv_wwe && bv_wa == bv_a;
    bfwd_d <= bv_wd;
    sfwd   <= spr_wwe && spr_wa == spr_a;
    sfwd_d <= spr_wd;
end

//--------------------------------------------------------------------------- row cache fill engine

logic        req_valid, req_ready, f_idle;
logic [17:0] req_ra;

solomon_fetch fetch
(
    .clk(clk), .reset(reset),
    .req_valid(req_valid), .req_ready(req_ready), .req_ra(req_ra), .idle(f_idle),
    .cd_wa(cd_wa), .cd_wd(cd_wd), .cd_we(cd_we), .ct_wa(ct_wa), .ct_wd(ct_wd), .ct_we(ct_we),
    .row_req(row_req), .row_addr(row_addr), .row_gnt(row_gnt), .row_rdy(row_rdy), .row_q(row_q)
);

//--------------------------------------------------------------------------- renderer

localparam logic [4:0]
    S_IDLE = 5'd0,  S_LINE = 5'd1,  S_TV0 = 5'd2,  S_TV1 = 5'd3,  S_TV2 = 5'd4,  S_TJ  = 5'd5,
    S_TNX  = 5'd6,  S_TW   = 5'd7,  S_SV0 = 5'd8,  S_SV1 = 5'd9,  S_SV2 = 5'd10, S_SV3 = 5'd11,
    S_SV4  = 5'd12, S_SJ   = 5'd13, S_SNX = 5'd14, S_SW  = 5'd15, S_WAIT = 5'd16, S_L  = 5'd17,
    S_LQ   = 5'd18, S_LW   = 5'd19, S_DONE = 5'd20;

localparam logic [1:0] J_TP = 2'd0, J_TD = 2'd1, J_SP = 2'd2;

logic  [4:0] st, ret_st;
logic  [7:0] next_y, y, vl;
logic        fl, draw;
logic  [4:0] c, s;
logic  [3:0] j;

// lookup job: ln entries {row, byte}; hits keep their byte in lbuf
logic  [1:0] jt;
logic  [3:0] li, ln, qi;
logic  [7:0] lhit;
logic  [7:0] lbuf [8];
logic [17:0] prev_ra;
logic  [2:0] prev_k;

// tile job
logic  [7:0] fattr, fcode, battr, bcode;
logic [17:0] fra, bra;
logic  [2:0] fbo, bbo, fcol, bcol;
logic        bfx;

// sprite job
logic  [7:0] sy_b, scode, sattr, sx;
logic [17:0] sra0;
logic  [2:0] sbyte, scol;
logic        sfx;

// queued-row filter (rows queued since the last idle)
logic [17:0] ring_ra [4];
logic  [3:0] ring_v;
logic  [1:0] ring_wp;

wire  [4:0] vb = vl[7:3];

// line scheduling: t = V - 248 (0-263); line y is shown at t = y + 8
wire  [8:0] t_now = vc - 9'd248;
wire  [9:0] d_raw = {2'b00, next_y} + 10'd8 - {1'b0, t_now};
wire  [9:0] delta = d_raw[9] ? d_raw + 10'd264 : d_raw;
wire        go    = delta != 10'd0 && delta <= LEAD[9:0];
wire        late  = delta == 10'd0 || delta > 10'd232;

// entry k of the current job
wire  [2:0] lk = st == S_LQ ? qi[2:0] : li[2:0];
logic [17:0] ra_k;
logic  [2:0] by_k;
always_comb begin
    case (jt)
        J_TP: begin
            ra_k = lk[0] ? bra : fra;
            by_k = 3'd0;
        end
        J_TD: begin
            ra_k = lk[2] ? bra : fra;
            by_k = (lk[2] ? bbo : fbo) | {1'b0, lk[1:0]};
        end
        default: begin
            ra_k = sra0 + {5'd0, lk[1:0], 11'd0} + {17'd0, lk[2]};
            by_k = sbyte;
        end
    endcase
end
wire [10:0] set_k = ra_k[10:0] ^ {ra_k[14:11], 7'd0};

assign ct_ra = set_k;
assign cd_ra = {set_k, by_k};

wire        in_ring = (ring_v[0] && ring_ra[0] == ra_k) || (ring_v[1] && ring_ra[1] == ra_k) ||
                      (ring_v[2] && ring_ra[2] == ra_k) || (ring_v[3] && ring_ra[3] == ra_k);
wire  [7:0] vmask   = ln == 4'd8 ? 8'hFF : 8'h03;
wire        miss_any = |(~lhit & vmask);
wire        lq_need  = st == S_LQ && qi != ln && !lhit[qi[2:0]] && !in_ring;

assign req_valid = lq_need;
assign req_ra    = ra_k;

// tile job set-up
wire  [2:0] rb     = vl[2:0] ^ {3{battr[3]}};

// sprite visibility: d = board line - sprite top (9 bits)
wire  [8:0] s_top  = (fl ? 9'd239 : 9'd241) - {1'b0, sy_b};
wire  [8:0] s_d    = {1'b0, vl} - s_top;
wire  [3:0] srow   = s_d[3:0] ^ {4{sattr[7]}};

// pixels
wire  [7:0] fbyte  = lbuf[{1'b0, j[2:1]}];
wire  [3:0] fpen   = j[0] ? fbyte[3:0] : fbyte[7:4];
wire  [2:0] jb     = j[2:0] ^ {3{bfx}};
wire  [7:0] bbyte  = lbuf[{1'b1, jb[2:1]}];
wire  [3:0] bpen   = jb[0] ? bbyte[3:0] : bbyte[7:4];
wire  [7:0] tpix   = fpen != 4'd0 ? {1'b0, fcol, fpen} : {1'b1, bcol, bpen};
wire  [7:0] tvx    = {c, j[2:0]};

wire  [3:0] sxx    = j ^ {4{sfx}};
wire  [2:0] sbit   = 3'd7 - sxx[2:0];
wire  [7:0] sp0    = lbuf[{sxx[3], 2'd0}];
wire  [7:0] sp1    = lbuf[{sxx[3], 2'd1}];
wire  [7:0] sp2    = lbuf[{sxx[3], 2'd2}];
wire  [7:0] sp3    = lbuf[{sxx[3], 2'd3}];
wire  [3:0] spen   = {sp0[sbit], sp1[sbit], sp2[sbit], sp3[sbit]};
wire  [8:0] svx    = {1'b0, sx} + {5'd0, j};

always_comb begin
    fv_a  = {1'b0, vb, c};
    bv_a  = {1'b0, vb, c};
    spr_a = {s, 2'd2};
    case (st)
        S_TV1: begin
            fv_a = {1'b1, vb, c};
            bv_a = {1'b1, vb, c};
        end
        S_SV1: spr_a = {s, 2'd0};
        S_SV2: spr_a = {s, 2'd1};
        S_SV3: spr_a = {s, 2'd3};
        default: ;
    endcase
end

always_ff @(posedge clk) begin
    lb_we <= 1'b0;
    case (st)
        S_IDLE:
            if (go) begin
                y  <= next_y;
                vl <= next_y ^ {8{flip}};
                fl <= flip;
                st <= S_LINE;
            end else if (late) begin
                next_y <= next_y == 8'd239 ? 8'd16 : next_y + 8'd1;
            end
        S_LINE: begin
            c      <= 5'd0;
            draw   <= 1'b0;
            ring_v <= 4'd0;
            st     <= S_TV0;
        end

        // tiles: colour, then code, of both layers
        S_TV0: st <= S_TV1;
        S_TV1: begin
            fattr <= fq;
            battr <= bq;
            st    <= S_TV2;
        end
        S_TV2: begin
            fcode <= fq;
            bcode <= bq;
            st    <= S_TJ;
        end
        S_TJ: begin
            fra    <= base_fg[20:3] + {5'd0, fattr[2:0], fcode, vl[2:1]};
            fbo    <= {vl[0], 2'b00};
            bra    <= base_bg[20:3] + {5'd0, battr[2:0], bcode, rb[2:1]};
            bbo    <= {rb[0], 2'b00};
            fcol   <= fattr[6:4];
            bcol   <= battr[6:4];
            bfx    <= battr[7];
            jt     <= draw ? J_TD : J_TP;
            ln     <= draw ? 4'd8 : 4'd2;
            lhit   <= 8'd0;
            li     <= 4'd0;
            j      <= 4'd0;
            ret_st <= draw ? S_TW : S_TNX;
            st     <= S_L;
        end
        S_TNX: begin
            c <= c + 5'd1;
            if (c == 5'd31) begin
                s  <= 5'd31;
                st <= S_SV0;
            end else st <= S_TV0;
        end
        S_TW: begin
            lb_we <= 1'b1;
            lb_wa <= {y[1:0], tvx ^ {8{fl}}};
            lb_wd <= tpix;
            j     <= j + 4'd1;
            if (j == 4'd7) begin
                c <= c + 5'd1;
                if (c == 5'd31) begin
                    s  <= 5'd31;
                    st <= S_SV0;
                end else st <= S_TV0;
            end
        end

        // sprites: y, code, attribute, x
        S_SV0: st <= S_SV1;
        S_SV1: begin sy_b  <= oq; st <= S_SV2; end
        S_SV2: begin scode <= oq; st <= S_SV3; end
        S_SV3: begin sattr <= oq; st <= S_SV4; end
        S_SV4: begin sx    <= oq; st <= S_SJ;  end
        S_SJ:
            if (s_d[8:4] != 5'd0) st <= S_SNX;
            else begin
                sra0   <= base_spr[20:3] + {7'd0, sattr[4], scode, srow[3], 1'b0};
                sbyte  <= srow[2:0];
                scol   <= sattr[3:1];
                sfx    <= sattr[6];
                jt     <= J_SP;
                ln     <= 4'd8;
                lhit   <= 8'd0;
                li     <= 4'd0;
                j      <= 4'd0;
                ret_st <= draw ? S_SW : S_SNX;
                st     <= S_L;
            end
        S_SNX:
            if (s == 5'd0) st <= draw ? S_DONE : S_WAIT;
            else begin
                s  <= s - 5'd1;
                st <= S_SV0;
            end
        S_SW: begin
            lb_we <= spen != 4'd0 && !svx[8];
            lb_wa <= {y[1:0], svx[7:0] ^ {8{fl}}};
            lb_wd <= {1'b0, scol, spen};
            j     <= j + 4'd1;
            if (j == 4'd15) st <= S_SNX;
        end

        // prefetch done: draw once every queued row is in the cache
        S_WAIT:
            if (f_idle) begin
                draw   <= 1'b1;
                c      <= 5'd0;
                ring_v <= 4'd0;
                st     <= S_TV0;
            end

        // lookup: entry li presented, entry li - 1 captured (1-clock RAM read)
        S_L: begin
            prev_ra <= ra_k;
            prev_k  <= li[2:0];
            if (li != 4'd0 && !lhit[prev_k]) begin
                lbuf[prev_k] <= cd_q;
                lhit[prev_k] <= ct_q == {1'b1, prev_ra[17:11]};
            end
            li <= li + 4'd1;
            if (li == ln) begin
                qi <= 4'd0;
                st <= S_LQ;
            end
        end
        S_LQ:
            if (qi == 4'd0 && !miss_any) st <= ret_st;
            else if (qi == ln) st <= draw ? S_LW : ret_st;
            else if (!lq_need || req_ready) begin
                qi <= qi + 4'd1;
                if (lq_need) begin
                    ring_ra[ring_wp] <= ra_k;
                    ring_v[ring_wp]  <= 1'b1;
                    ring_wp          <= ring_wp + 2'd1;
                end
            end
        S_LW:
            if (f_idle) begin
                ring_v <= 4'd0;
                li     <= 4'd0;
                st     <= S_L;
            end

        default: begin
            next_y <= y == 8'd239 ? 8'd16 : y + 8'd1;
            st     <= S_IDLE;
        end
    endcase
    if (reset) begin
        st      <= S_IDLE;
        next_y  <= 8'd16;
        ring_v  <= 4'd0;
        ring_wp <= 2'd0;
    end
end

//--------------------------------------------------------------------------- display

wire  [8:0] dline  = vc - 9'd256;
wire        act_h  = hc[8];
wire        act_v  = vc >= 9'd272 && vc <= 9'd495;
logic [7:0] pal_lo, pal_hi;

assign lb_ra = {dline[1:0], hc[7:0]};
assign pal_a = {lb_q, ph == 3'd2};

wire  [9:0] hd  = {1'b0, hc} - 10'd176 - {{6{h_adj[3]}}, h_adj};
wire  [9:0] vd0 = {1'b0, t_now} - {{6{v_adj[3]}}, v_adj};
wire  [9:0] vd  = vd0[9] ? vd0 + 10'd264 : vd0 >= 10'd264 ? vd0 - 10'd264 : vd0;

always_ff @(posedge clk) begin
    ce_pix <= ph == 3'd6;
    if (ph == 3'd2) pal_lo <= pal_q;
    if (ph == 3'd3) pal_hi <= pal_q;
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

endmodule
