//============================================================================
//
//  tehkanwc_video.sv - Tehkan World Cup line renderer and display (TehkanZ80 variant 4)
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
//  Raster: H 128-511 (active 256-511), V 248-511 (active 272-495); screen line y = V - 256 (16-239). Line y is
//  composed into slot y[1:0] (blocks 12 / 13: {over, palette index[9:0]}) up to LEAD lines ahead, board line
//  vl = y ^ flip_y, pixel x at x ^ flip_x (the game flip mirrors the picture, sprites included).
//  Sprites come from tehkanwc_sprite (block 15); the display shows the sprite pixel unless the tile pixel is marked
//  over, then clears it. Per line: prefetch every bg / fg row (tehkanwc_fetch), wait for idle, draw 17 bg tiles
//  (opaque) and 32 fg tiles (pen 0 clear; attr bit 5 = 0 marks over-sprite pixels); a draw-phase miss retries.
//  Graphics: 4 bpp packed, pixel 0 in the low nibble. fg 8 x 8 (32 B), code = video + 256 * attr[4], palette
//  attr[3:0], flip X / Y attr[6] / [7]. bg 32 x 32 tiles of 16 x 8 (64 B: pixels 0-7 at 4r, 8-15 at 32 + 4r) over a
//  512 x 256 map, {code, attr}: code + 256 * attr[5:4], palette 512 + 16 * attr[3:0], flips attr[6] / [7]; scroll
//  x 9 bits, y 8 bits. Sprite pixels: palette 256 + 16 * colour. Palette: 768 x {----BBBB, GGGGRRRR} (big endian).
module tehkanwc_video #(parameter int LEAD = 3)
(
    input  logic        clk,
    input  logic        reset,

    input  logic  [2:0] ph,
    input  logic  [8:0] hc,
    input  logic  [8:0] vc,

    input  logic        flip_x,
    input  logic        flip_y,
    input  logic  [8:0] scroll_x,
    input  logic  [7:0] scroll_y,
    input  logic [20:0] base_fg,
    input  logic [20:0] base_bg,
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

    output logic [10:0] pal_a,
    input  logic  [7:0] pal_q,

    output logic [12:0] cd_ra,
    input  logic  [7:0] cd_q,
    output logic [12:0] cd_wa,
    output logic  [7:0] cd_wd,
    output logic        cd_we,
    output logic  [9:0] ct_ra,
    input  logic  [7:0] ct_q,
    output logic  [9:0] ct_wa,
    output logic  [7:0] ct_wd,
    output logic        ct_we,

    output logic  [9:0] lb_wa,
    output logic [10:0] lb_wd,
    output logic        lb_we,
    output logic  [9:0] lb_ra,
    input  logic [10:0] lb_q,

    output logic        sb_clr,             // sprite buffer: clear the pixel at lb_ra (port B write of 0)
    input  logic  [7:0] sb_q,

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

logic       ffwd, bfwd;
logic [7:0] ffwd_d, bfwd_d;
wire  [7:0] fq = ffwd ? ffwd_d : fv_q;
wire  [7:0] bq = bfwd ? bfwd_d : bv_q;

always_ff @(posedge clk) begin
    ffwd   <= fv_wwe && fv_wa == fv_a;
    ffwd_d <= fv_wd;
    bfwd   <= bv_wwe && bv_wa == bv_a;
    bfwd_d <= bv_wd;
end

//--------------------------------------------------------------------------- row cache fill engine

logic        req_valid, req_ready, f_idle;
logic [17:0] req_ra;

tehkanwc_fetch fetch
(
    .clk(clk), .reset(reset),
    .req_valid(req_valid), .req_ready(req_ready), .req_ra(req_ra), .idle(f_idle),
    .cd_wa(cd_wa), .cd_wd(cd_wd), .cd_we(cd_we), .ct_wa(ct_wa), .ct_wd(ct_wd), .ct_we(ct_we),
    .row_req(row_req), .row_addr(row_addr), .row_gnt(row_gnt), .row_rdy(row_rdy), .row_q(row_q)
);

//--------------------------------------------------------------------------- renderer

localparam logic [3:0]
    S_IDLE = 4'd0,  S_LINE = 4'd1,  S_BV0 = 4'd2,  S_BV1 = 4'd3,  S_BV2  = 4'd4,  S_BJ = 4'd5,
    S_BW   = 4'd6,  S_FV0  = 4'd7,  S_FV1 = 4'd8,  S_FV2 = 4'd9,  S_FJ   = 4'd10, S_FW = 4'd11,
    S_NXT  = 4'd12, S_WAIT = 4'd13, S_L   = 4'd14, S_LQ  = 4'd15;

logic  [3:0] st, ret_st;
logic  [7:0] next_y, y, vl;
logic        fx_l, draw, fg, lw, fin;
logic  [8:0] sx_l;
logic  [7:0] by_l;               // bg map line (vl + scroll y)
logic  [4:0] c;                  // tile counter (bg 0-16, fg 0-31)
logic  [3:0] j;

// lookup job: ln entries {row, byte}; hits keep their byte in lbuf
logic  [3:0] li, ln, qi;
logic  [7:0] lhit;
logic  [7:0] lbuf [8];
logic [17:0] prev_ra;
logic  [2:0] prev_k;
logic [17:0] ra_l, ra_r;
logic        r0, single;

logic  [7:0] t_code, t_attr;
logic  [3:0] e_col;
logic        e_fx, e_over;

// queued-row filter (rows queued since the last idle)
logic [17:0] ring_ra [4];
logic  [3:0] ring_v;
logic  [1:0] ring_wp;

// line scheduling: t = V - 248 (0-263); line y is shown at t = y + 8
wire  [8:0] t_now = vc - 9'd248;
wire  [9:0] d_raw = {2'b00, next_y} + 10'd8 - {1'b0, t_now};
wire  [9:0] delta = d_raw[9] ? d_raw + 10'd264 : d_raw;
wire        go    = delta != 10'd0 && delta <= LEAD[9:0];
wire        late  = delta == 10'd0 || delta > 10'd232;

// entry k of the current job
wire  [2:0] lk   = st == S_LQ ? qi[2:0] : li[2:0];
wire        ksel = draw ? lk[2] : lk[0];
wire [17:0] ra_k = (!single && ksel) ? ra_r : ra_l;
wire  [2:0] by_k = draw ? {r0, lk[1:0]} : 3'd0;
wire  [9:0] set_k = ra_k[9:0] ^ {ra_k[14:10], 5'd0};

assign ct_ra = set_k;
assign cd_ra = {set_k, by_k};

wire        in_ring  = (ring_v[0] && ring_ra[0] == ra_k) || (ring_v[1] && ring_ra[1] == ra_k) ||
                       (ring_v[2] && ring_ra[2] == ra_k) || (ring_v[3] && ring_ra[3] == ra_k);
wire  [7:0] vmask    = draw ? (single ? 8'h0F : 8'hFF) : (single ? 8'h01 : 8'h03);
wire        miss_any = |(~lhit & vmask);
wire        lq_need  = st == S_LQ && qi != ln && !lhit[qi[2:0]] && !in_ring;

assign req_valid = lq_need;
assign req_ra    = ra_k;

// bg: map column of tile c; tile rows
wire  [4:0] bcol   = sx_l[8:4] + c;
wire  [2:0] brow   = by_l[2:0] ^ {3{t_attr[7]}};
wire  [2:0] frow   = vl[2:0] ^ {3{t_attr[7]}};

// pixels
wire  [3:0] pxe    = j ^ {4{e_fx}};
wire  [7:0] pbyte  = lbuf[{pxe[3] && !single, pxe[2:1]}];
wire  [3:0] pen    = pxe[0] ? pbyte[7:4] : pbyte[3:0];
wire  [9:0] bx     = {1'b0, c, j} - {6'd0, sx_l[3:0]};
wire  [7:0] fx     = {c, j[2:0]};

always_comb begin
    fv_a = {1'b0, vl[7:3], c};
    bv_a = {by_l[7:3], bcol, 1'b0};
    case (st)
        S_FV1, S_FV2: fv_a = {1'b1, vl[7:3], c};
        S_BV1, S_BV2: bv_a = {by_l[7:3], bcol, 1'b1};
        default: ;
    endcase
end

always_ff @(posedge clk) begin
    lb_we <= 1'b0;
    fin   <= 1'b0;
    case (st)
        S_IDLE:
            if (go) begin
                y    <= next_y;
                vl   <= next_y ^ {8{flip_y}};
                by_l <= (next_y ^ {8{flip_y}}) + scroll_y;
                fx_l <= flip_x;
                sx_l <= scroll_x;
                st   <= S_LINE;
            end else if (late) begin
                next_y <= next_y == 8'd239 ? 8'd16 : next_y + 8'd1;
            end
        S_LINE: begin
            c      <= 5'd0;
            fg     <= 1'b0;
            draw   <= 1'b0;
            ring_v <= 4'd0;
            st     <= S_BV0;
        end

        // bg tile: code, attribute
        S_BV0: st <= S_BV1;
        S_BV1: begin t_code <= bq; st <= S_BV2; end
        S_BV2: begin t_attr <= bq; st <= S_BJ;  end
        S_BJ: begin
            ra_l   <= base_bg[20:3] + {5'd0, t_attr[5:4], t_code, 1'b0, brow[2:1]};
            ra_r   <= base_bg[20:3] + {5'd0, t_attr[5:4], t_code, 1'b1, brow[2:1]};
            r0     <= brow[0];
            single <= 1'b0;
            e_col  <= t_attr[3:0];
            e_fx   <= t_attr[6];
            ln     <= draw ? 4'd8 : 4'd2;
            lhit   <= 8'd0;
            li     <= 4'd0;
            j      <= 4'd0;
            ret_st <= draw ? S_BW : S_NXT;
            st     <= S_L;
        end
        S_BW: begin
            lb_we <= !bx[9] && !bx[8];
            lb_wa <= {y[1:0], bx[7:0] ^ {8{fx_l}}};
            lb_wd <= {3'b010, e_col, pen};
            j     <= j + 4'd1;
            if (j == 4'd15) st <= S_NXT;
        end

        // fg tile: video, colour
        S_FV0: st <= S_FV1;
        S_FV1: begin t_code <= fq; st <= S_FV2; end
        S_FV2: begin t_attr <= fq; st <= S_FJ;  end
        S_FJ: begin
            ra_l   <= base_fg[20:3] + {7'd0, t_attr[4], t_code, frow[2:1]};
            r0     <= frow[0];
            single <= 1'b1;
            e_col  <= t_attr[3:0];
            e_fx   <= t_attr[6];
            e_over <= !t_attr[5];
            ln     <= draw ? 4'd4 : 4'd1;
            lhit   <= 8'd0;
            li     <= 4'd0;
            j      <= 4'd0;
            ret_st <= draw ? S_FW : S_NXT;
            st     <= S_L;
        end
        S_FW: begin
            lb_we <= pen != 4'd0;
            lb_wa <= {y[1:0], fx ^ {8{fx_l}}};
            lb_wd <= {e_over, 2'b00, e_col, pen};
            j     <= j + 4'd1;
            if (j == 4'd7) st <= S_NXT;
        end

        // next tile: bg 0-16, then fg 0-31
        S_NXT:
            if (!fg) begin
                if (c == 5'd16) begin
                    fg <= 1'b1;
                    c  <= 5'd0;
                    st <= S_FV0;
                end else begin
                    c  <= c + 5'd1;
                    st <= S_BV0;
                end
            end else if (c == 5'd31) begin
                if (draw) begin
                    fin    <= 1'b1;
                    next_y <= y == 8'd239 ? 8'd16 : y + 8'd1;
                    st     <= S_IDLE;
                end else st <= S_WAIT;
            end else begin
                c  <= c + 5'd1;
                st <= S_FV0;
            end

        // prefetch done: draw once every queued row is in the cache
        S_WAIT:
            if (f_idle) begin
                draw   <= 1'b1;
                fg     <= 1'b0;
                c      <= 5'd0;
                ring_v <= 4'd0;
                st     <= S_BV0;
            end

        // lookup: entry li presented, entry li - 1 captured (1-clock RAM read); lw = waiting for a draw-phase fill
        S_L:
            if (lw) begin
                if (f_idle) begin
                    lw     <= 1'b0;
                    ring_v <= 4'd0;
                    li     <= 4'd0;
                end
            end else begin
                prev_ra <= ra_k;
                prev_k  <= li[2:0];
                if (li != 4'd0 && !lhit[prev_k]) begin
                    lbuf[prev_k] <= cd_q;
                    lhit[prev_k] <= ct_q == prev_ra[17:10];
                end
                li <= li + 4'd1;
                if (li == ln) begin
                    qi <= 4'd0;
                    st <= S_LQ;
                end
            end
        default:   // S_LQ
            if (qi == 4'd0 && !miss_any) st <= ret_st;
            else if (qi == ln) begin
                if (draw) begin
                    lw <= 1'b1;
                    st <= S_L;
                end else st <= ret_st;
            end else if (!lq_need || req_ready) begin
                qi <= qi + 4'd1;
                if (lq_need) begin
                    ring_ra[ring_wp] <= ra_k;
                    ring_v[ring_wp]  <= 1'b1;
                    ring_wp          <= ring_wp + 2'd1;
                end
            end
    endcase
    if (reset) begin
        st      <= S_IDLE;
        next_y  <= 8'd16;
        lw      <= 1'b0;
        ring_v  <= 4'd0;
        ring_wp <= 2'd0;
    end
end

`ifdef VERILATOR
// sim only: tile lines skipped, longest line (clocks), per frame
int sk = 0, worst = 0, cur = 0;
logic [8:0] vc_d;
always_ff @(posedge clk) begin
    vc_d <= vc;
    if (st != S_IDLE) cur <= cur + 1;
    if (st == S_IDLE && !go && late) sk <= sk + 1;
    if (fin) begin
        if (cur > worst) worst <= cur;
        cur <= 0;
    end
    if (vc == 9'd496 && vc_d == 9'd495) begin
        if (sk != 0 || worst > 2000) $display("TWCVID skipped=%0d worst=%0d", sk, worst);
        sk <= 0; worst <= 0;
    end
end
`endif

//--------------------------------------------------------------------------- display

wire  [8:0] dline  = vc - 9'd256;
wire        act_h  = hc[8];
wire        act_v  = vc >= 9'd272 && vc <= 9'd495;
wire        spr_on = sb_q[3:0] != 4'd0 && !lb_q[10];
logic [7:0] pal_b, pal_gr;

assign lb_ra  = {dline[1:0], hc[7:0]};
assign pal_a  = {spr_on ? {3'b010, sb_q[6:0]} : lb_q[9:0], ph == 3'd2};
assign sb_clr = ph == 3'd3 && act_h && act_v;

wire  [9:0] hd  = {1'b0, hc} - 10'd176 - {{6{h_adj[3]}}, h_adj};
wire  [9:0] vd0 = {1'b0, t_now} - {{6{v_adj[3]}}, v_adj};
wire  [9:0] vd  = vd0[9] ? vd0 + 10'd264 : vd0 >= 10'd264 ? vd0 - 10'd264 : vd0;

always_ff @(posedge clk) begin
    ce_pix <= ph == 3'd4;
    if (ph == 3'd2) pal_b  <= pal_q;
    if (ph == 3'd3) pal_gr <= pal_q;
    if (ce_pix) begin
        video_hblank <= !act_h;
        video_vblank <= !act_v;
        video_hs     <= hd < 10'd32;
        video_vs     <= vd < 10'd8;
        if (act_h && act_v) begin
            video_r <= {pal_gr[3:0], pal_gr[3:0]};
            video_g <= {pal_gr[7:4], pal_gr[7:4]};
            video_b <= {pal_b[3:0], pal_b[3:0]};
        end else begin
            video_r <= 8'd0;
            video_g <= 8'd0;
            video_b <= 8'd0;
        end
    end
end

endmodule
