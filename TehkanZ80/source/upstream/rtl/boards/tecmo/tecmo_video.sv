//============================================================================
//
//  tecmo_video.sv - Tecmo board video: line scheduling and display (TehkanZ80 variant 6)
//  Copyright (C) 2026 Rodimus
//  Based on MAME tecmo.cpp (Nicola Salmoria; BSD-3-Clause)
//  Based on MAME tecmo_spr.cpp (David Haywood; BSD-3-Clause)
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
//  Raster (from the board): H 128-511 (active 256-511), V 248-511 (sync 248-255, active 272-495); screen line
//  y = V - 256, shown lines 16-239. Three stages per line, each running ahead of the display:
//    scan (tecmo_scan)  up to LOOK lines ahead: video / sprite RAM -> draw list (list slot y[2:0], 8 slots) + cache
//                       requests for the rows not cached;
//    fill (tecmo_fetch) DDR3 rows -> row cache, in the background (the misses of a line have LOOK - LEAD lines to
//                       arrive, which hides DDR3 latency);
//    draw (tecmo_draw)  up to LEAD lines ahead: draw list + cache -> composed line slot y[1:0] (4 slots).
//  A stage that falls behind the display skips the line (the display then shows that slot's old line).
//  Flip: the picture is composed in v-space (unflipped, plus the fg / bg x offset of the flipped tilemaps); line
//  vl = y ^ {8{flip}}, pixel vx written at vx ^ {8{flip}}, flip = game flip ^ CRT flip.
//  Palette: 1024 x {xxxxBBBB, RRRRGGGG} (xBRG 4-4-4, big endian), RAM pool block 4.

module tecmo_video #(parameter int LEAD = 3, parameter int LOOK = 8)
(
    input  logic        clk,
    input  logic        reset,

    input  logic  [2:0] ph,
    input  logic  [8:0] hc,
    input  logic  [8:0] vc,

    input  logic        gflip,
    input  logic        crt_flip,
    input  logic  [1:0] vt,
    input  logic  [8:0] fg_sx,
    input  logic  [7:0] fg_sy,
    input  logic  [8:0] bg_sx,
    input  logic  [7:0] bg_sy,
    input  logic [16:0] ra_tx,
    input  logic [16:0] ra_fg,
    input  logic [16:0] ra_bg,
    input  logic [16:0] ra_spr,
    input  logic  [3:0] h_adj,
    input  logic  [3:0] v_adj,

    // CPU writes on port A of the video RAMs: the board writes only when cpu_hold is low (a used port-B read of the
    // same address this clock holds the write a clock, so no read ever meets a write of its address)
    output logic        cpu_hold,
    input  logic        tx_we,
    input  logic        fg_we,
    input  logic        bg_we,
    input  logic        spr_we,
    input  logic        pal_we,
    input  logic [10:0] cpu_a,
    input  logic  [7:0] cpu_d,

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

wire flip = gflip ^ crt_flip;

//--------------------------------------------------------------------------- port-B reads vs CPU writes

logic [10:0] tx_a, spr_a, pal_a;
logic  [9:0] fg_a, bg_a;
logic        tx_rd, tile_rd, spr_rd;
wire         pal_rd = ph == 3'd1 || ph == 3'd2;           // the display's palette reads (bytes taken at ph 2 / 3)

assign cpu_hold = (tx_we  && tx_rd   && cpu_a == tx_a)  || (fg_we && tile_rd && cpu_a[9:0] == fg_a) ||
                  (bg_we  && tile_rd && cpu_a[9:0] == bg_a) || (spr_we && spr_rd && cpu_a == spr_a) ||
                  (pal_we && pal_rd  && cpu_a == pal_a);

wire [7:0] tx_q  = pr_o[6].b_q;
wire [7:0] fg_q  = pr_o[7].b_q;
wire [7:0] bg_q  = pr_o[8].b_q;
wire [7:0] spr_q = pr_o[5].b_q;
wire [7:0] pal_q = pr_o[4].b_q;

//--------------------------------------------------------------------------- stages

logic        s_start, s_busy, d_start, d_busy;
logic  [2:0] s_slot, s_fb, s_ff, d_slot;
logic  [7:0] s_vl, s_ns;
logic  [1:0] d_lbs;

logic        st_rd, dt_rd, dd_rd, lw_we, lb_we, lb_we14;
logic [10:0] st_a, dt_a;
logic [13:0] dd_a, cd_wa;
logic [11:0] lw_a, lr_a;
logic  [7:0] lw_d9, lw_d10, lb_wd12, lb_wd13, lb_wd14, cd_wd, ct_wd;
logic  [9:0] lb_wa, st_ra;
logic [10:0] ct_wa;
logic        cd_we, ct_we, st_use, lr_use, fw_we;
logic  [8:0] fw_ra, fw_wa;
logic  [7:0] fw_wd;
logic        s_req_valid, s_req_ready, d_req_valid, d_req_ready, chk_hit, f_busy, d_stall;
logic [16:0] s_req_ra, d_req_ra;

logic  [2:0] h_fb [8];
logic  [2:0] h_ff [8];
logic  [7:0] h_ns [8];

tecmo_scan scan
(
    .clk(clk), .reset(reset),
    .start(s_start), .slot(s_slot), .vl(s_vl), .gflip(gflip), .vt(vt),
    .fg_sx(fg_sx), .fg_sy(fg_sy), .bg_sx(bg_sx), .bg_sy(bg_sy),
    .ra_tx(ra_tx), .ra_fg(ra_fg), .ra_bg(ra_bg), .ra_spr(ra_spr),
    .busy(s_busy), .fb(s_fb), .ff(s_ff), .nspr(s_ns),
    .tx_a(tx_a), .tx_q(tx_q), .fg_a(fg_a), .fg_q(fg_q), .bg_a(bg_a), .bg_q(bg_q), .spr_a(spr_a), .spr_q(spr_q),
    .tx_rd(tx_rd), .tile_rd(tile_rd), .spr_rd(spr_rd),
    .st_rd(st_rd), .st_a(st_a), .st_q(pr_o[11].b_q),
    .lw_a(lw_a), .lw_d9(lw_d9), .lw_d10(lw_d10), .lw_we(lw_we),
    .req_valid(s_req_valid), .req_ready(s_req_ready), .req_ra(s_req_ra), .chk_hit(chk_hit)
);

tecmo_draw draw
(
    .clk(clk), .reset(reset),
    .start(d_start), .slot(d_slot), .lbs(d_lbs), .flip(flip),
    .fb(h_fb[d_slot]), .ff(h_ff[d_slot]), .nspr(h_ns[d_slot]),
    .ra_tx(ra_tx), .ra_fg(ra_fg), .ra_bg(ra_bg), .ra_spr(ra_spr),
    .busy(d_busy),
    .lr_a(lr_a), .lr_q9(pr_o[9].b_q), .lr_q10(pr_o[10].b_q),
    .dt_rd(dt_rd), .dt_a(dt_a), .dt_q(pr_o[3].b_q),
    .dd_rd(dd_rd), .dd_a(dd_a), .dd_q(pr_o[1].b_q),
    .lb_wa(lb_wa), .lb_wd12(lb_wd12), .lb_wd13(lb_wd13), .lb_we(lb_we), .lb_wd14(lb_wd14), .lb_we14(lb_we14),
    .st_ra(st_ra), .st_q(pr_o[14].b_q), .st_use(st_use), .lr_use(lr_use),
    .d_req_valid(d_req_valid), .d_req_ready(d_req_ready), .d_req_ra(d_req_ra),
    .stall(d_stall)
);

tecmo_fetch fetch
(
    .clk(clk), .reset(reset),
    .s_req_valid(s_req_valid), .s_req_ready(s_req_ready), .s_req_ra(s_req_ra),
    .d_req_valid(d_req_valid), .d_req_ready(d_req_ready), .d_req_ra(d_req_ra),
    .chk_ra(s_req_ra), .chk_hit(chk_hit),
    .rd_data(dd_rd), .rd_data_a(dd_a), .rd_dtag(dt_rd), .rd_dtag_a(dt_a), .rd_stag(st_rd), .rd_stag_a(st_a),
    .cd_wa(cd_wa), .cd_wd(cd_wd), .cd_we(cd_we), .ct_wa(ct_wa), .ct_wd(ct_wd), .ct_we(ct_we),
    .fw_ra(fw_ra), .fw_q(pr_o[15].b_q), .fw_wa(fw_wa), .fw_wd(fw_wd), .fw_we(fw_we),
    .row_req(row_req), .row_addr(row_addr), .row_gnt(row_gnt), .row_rdy(row_rdy), .row_q(row_q),
    .busy(f_busy)
);

//--------------------------------------------------------------------------- RAM pool ports owned by the video

wire  [8:0] dline = vc - 9'd256;
// a line still being drawn when the display reaches it (a late line) must not write the pixel being read
wire        lb_hit = lb_wa == {dline[1:0], hc[7:0]};
logic [7:0] pal_lo, pal_hi;

always_comb begin
    vpr = '0;
    // 1 row cache data, 3 / 11 cache tags (drawer / scanner copy)
    vpr[1].a_addr  = {2'd0, cd_wa};
    vpr[1].a_d     = cd_wd;
    vpr[1].a_we    = cd_we;
    vpr[1].b_addr  = {2'd0, dd_a};
    vpr[3].a_addr  = {5'd0, ct_wa};
    vpr[3].a_d     = ct_wd;
    vpr[3].a_we    = ct_we;
    vpr[3].b_addr  = {5'd0, dt_a};
    vpr[11].a_addr = {5'd0, ct_wa};
    vpr[11].a_d    = ct_wd;
    vpr[11].a_we   = ct_we;
    vpr[11].b_addr = {5'd0, st_a};
    // video RAM reads (port B)
    vpr[4].b_addr  = {5'd0, pal_a};
    vpr[5].b_addr  = {5'd0, spr_a};
    vpr[6].b_addr  = {5'd0, tx_a};
    vpr[7].b_addr  = {6'd0, fg_a};
    vpr[8].b_addr  = {6'd0, bg_a};
    // 9 / 10 draw lists
    vpr[9].a_addr  = {4'd0, lw_a};
    vpr[9].a_d     = lw_d9;
    vpr[9].a_we    = lw_we;
    vpr[9].b_addr  = {4'd0, lr_a};
    vpr[10].a_addr = {4'd0, lw_a};
    vpr[10].a_d    = lw_d10;
    vpr[10].a_we   = lw_we;
    vpr[10].b_addr = {4'd0, lr_a};
    // 12 / 13 composed lines (palette index), 14 composition state
    vpr[12].a_addr = {6'd0, lb_wa};
    vpr[12].a_d    = lb_wd12;
    vpr[12].a_we   = lb_we && !lb_hit;
    vpr[12].b_addr = {6'd0, dline[1:0], hc[7:0]};
    vpr[13].a_addr = {6'd0, lb_wa};
    vpr[13].a_d    = lb_wd13;
    vpr[13].a_we   = lb_we && !lb_hit;
    vpr[13].b_addr = {6'd0, dline[1:0], hc[7:0]};
    vpr[14].a_addr = {6'd0, lb_wa};
    vpr[14].a_d    = lb_wd14;
    vpr[14].a_we   = lb_we14;
    vpr[14].b_addr = {6'd0, st_ra};
    // 15 cache way to replace next, per set (2-bit counter)
    vpr[15].a_addr = {7'd0, fw_wa};
    vpr[15].a_d    = fw_wd;
    vpr[15].a_we   = fw_we;
    vpr[15].b_addr = {7'd0, fw_ra};
end

//--------------------------------------------------------------------------- line scheduling

// t = V - 248 (0-263); line y is shown at t = y + 8
wire  [8:0] t_now = vc - 9'd248;

function automatic logic [9:0] due(input logic [7:0] y, input logic [8:0] t);
    logic [9:0] d;
    d = {2'b00, y} + 10'd8 - {1'b0, t};
    due = d[9] ? d + 10'd264 : d;
endfunction

logic  [7:0] s_y, d_y, d_cur;
logic  [7:0] sl_line [8];
logic  [7:0] sl_ok;
logic        s_busy_q;

wire  [9:0] s_dl   = due(s_y, t_now);
wire  [9:0] d_dl   = due(d_y, t_now);
wire        s_late = s_dl == 10'd0 || s_dl > 10'd232;
wire        d_late = d_dl == 10'd0 || d_dl > 10'd232;
wire        s_free = !(d_busy && d_cur[2:0] == s_y[2:0]);
wire        s_go   = !s_busy && !s_start && !s_late && s_dl <= LOOK[9:0] && s_free;
wire        d_ready = sl_ok[d_y[2:0]] && sl_line[d_y[2:0]] == d_y;
wire        d_go   = !d_busy && !d_start && !d_late && d_dl <= LEAD[9:0] && d_ready;

function automatic logic [7:0] nxt(input logic [7:0] y);
    nxt = y == 8'd239 ? 8'd16 : y + 8'd1;
endfunction

always_ff @(posedge clk) begin
    s_start  <= 1'b0;
    d_start  <= 1'b0;
    s_busy_q <= s_busy;
    if (s_busy_q && !s_busy) begin
        sl_ok[s_slot] <= 1'b1;
        h_fb[s_slot]  <= s_fb;
        h_ff[s_slot]  <= s_ff;
        h_ns[s_slot]  <= s_ns;
    end
    if (s_go) begin
        s_start         <= 1'b1;
        s_slot          <= s_y[2:0];
        s_vl            <= s_y ^ {8{flip}};
        sl_line[s_y[2:0]] <= s_y;
        sl_ok[s_y[2:0]] <= 1'b0;
        s_y             <= nxt(s_y);
    end else if (!s_busy && !s_start && s_late) s_y <= nxt(s_y);
    if (d_go) begin
        d_start <= 1'b1;
        d_slot  <= d_y[2:0];
        d_lbs   <= d_y[1:0];
        d_cur   <= d_y;
        d_y     <= nxt(d_y);
    end else if (!d_busy && !d_start && d_late) d_y <= nxt(d_y);
    if (reset) begin
        s_y   <= 8'd16;
        d_y   <= 8'd16;
        d_cur <= 8'd0;
        sl_ok <= 8'd0;
    end
end

//--------------------------------------------------------------------------- display

wire        act_h = hc[8];
wire        act_v = vc >= 9'd272 && vc <= 9'd495;
wire  [9:0] pidx  = {pr_o[13].b_q[1:0], pr_o[12].b_q};

assign pal_a = {pidx, ph == 3'd2};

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
            video_r <= {pal_hi[7:4], pal_hi[7:4]};
            video_g <= {pal_hi[3:0], pal_hi[3:0]};
            video_b <= {pal_lo[3:0], pal_lo[3:0]};
        end else begin
            video_r <= 8'd0;
            video_g <= 8'd0;
            video_b <= 8'd0;
        end
    end
end

//--------------------------------------------------------------------------- simulation-only line statistics
`ifdef VERILATOR
// Per window of 100 frames: lines the display reached before they were composed (late), lines a stage skipped,
// the longest drawer / scanner line (clocks, the line budget is 3072), drawer clocks waiting for a missing row, rows
// requested. Printed as "TECSTAT"; totals as "TECTOTAL".
int          st_frame = 0, w_late = 0, w_dskip = 0, w_sskip = 0, w_dmax = 0, w_smax = 0, w_stall = 0, w_req = 0;
int          t_late = 0, t_dskip = 0, t_sskip = 0, t_dmax = 0, t_smax = 0, t_stall = 0, t_req = 0;
int          d_clk = 0, s_clk = 0, l_stall = 0, slow_shown = 0;
// cross-port collisions: a used read on one side of a pool block meets a write of the same address on the other port
// in the same clock (undefined on Cyclone V, invisible in this model); per block, cumulative, must stay 0
int          coll [16];
initial for (int k = 0; k < 16; k = k + 1) coll[k] = 0;
wire         cw = !cpu_hold;
always_ff @(posedge clk) begin
    if (dd_rd && cd_we && dd_a == cd_wa) coll[1] <= coll[1] + 1;
    if (dt_rd && ct_we && dt_a == ct_wa) coll[3] <= coll[3] + 1;
    if (st_rd && ct_we && st_a == ct_wa) coll[11] <= coll[11] + 1;
    if (pal_we && cw && pal_rd && cpu_a == pal_a) coll[4] <= coll[4] + 1;
    if (spr_we && cw && spr_rd && cpu_a == spr_a) coll[5] <= coll[5] + 1;
    if (tx_we && cw && tx_rd && cpu_a == tx_a) coll[6] <= coll[6] + 1;
    if (fg_we && cw && tile_rd && cpu_a[9:0] == fg_a) coll[7] <= coll[7] + 1;
    if (bg_we && cw && tile_rd && cpu_a[9:0] == bg_a) coll[8] <= coll[8] + 1;
    if (lr_use && lw_we && lr_a == lw_a) coll[9] <= coll[9] + 1;
    if (lb_we && !lb_hit && lb_wa == {dline[1:0], hc[7:0]}) coll[12] <= coll[12] + 1;
    if (st_use && lb_we14 && st_ra == lb_wa) coll[14] <= coll[14] + 1;
end
logic [7:0]  done_line [4];
logic        d_busy_q = 1'b0;
always_ff @(posedge clk) begin
    d_busy_q <= d_busy;
    if (d_start) d_clk <= 0; else if (d_busy) d_clk <= d_clk + 1;
    if (d_start) l_stall <= 0; else if (d_stall) l_stall <= l_stall + 1;
    if (s_start) s_clk <= 0; else if (s_busy) s_clk <= s_clk + 1;
    if (d_busy_q && !d_busy) begin
        done_line[d_cur[1:0]] <= d_cur;
        if (d_clk > w_dmax) w_dmax <= d_clk;
        if (d_clk > 2765 && slow_shown < 40) begin
            slow_shown <= slow_shown + 1;
            $display("TECSLOW frame %0d line %0d: %0d clocks, %0d waiting for rows, %0d sprite segments", st_frame, d_cur,
                     d_clk, l_stall, h_ns[d_cur[2:0]]);
        end
    end
    if (s_busy_q && !s_busy && s_clk > w_smax) w_smax <= s_clk;
    if (!d_busy && !d_start && !d_go && d_late && !reset) w_dskip <= w_dskip + 1;
    if (!s_busy && !s_start && !s_go && s_late && !reset) w_sskip <= w_sskip + 1;
    if (d_stall) w_stall <= w_stall + 1;
    if ((s_req_valid && s_req_ready) || (d_req_valid && d_req_ready)) w_req <= w_req + 1;
    // line start of a shown line: is its composed slot this line?
    if (ph == 3'd0 && hc == 9'd128 && act_v && !reset)
        if (done_line[dline[1:0]] != dline[7:0] || (d_busy && d_cur == dline[7:0])) w_late <= w_late + 1;
    if (ph == 3'd7 && hc == 9'd511 && vc == 9'd495 && !reset) begin
        st_frame <= st_frame + 1;
        if ((st_frame + 1) % 100 == 0) begin
            $display("TECSTAT f=%0d late=%0d dskip=%0d sskip=%0d dmax=%0d smax=%0d stall=%0d req=%0d", st_frame + 1,
                     w_late, w_dskip, w_sskip, w_dmax, w_smax, w_stall, w_req);
            t_late  = t_late + w_late;   t_dskip = t_dskip + w_dskip; t_sskip = t_sskip + w_sskip;
            t_stall = t_stall + w_stall; t_req = t_req + w_req;
            if (w_dmax > t_dmax) t_dmax = w_dmax;
            if (w_smax > t_smax) t_smax = w_smax;
            $display("TECTOTAL f=%0d late=%0d dskip=%0d sskip=%0d dmax=%0d smax=%0d stall=%0d req=%0d", st_frame + 1,
                     t_late, t_dskip, t_sskip, t_dmax, t_smax, t_stall, t_req);
            $display("TECCOLL f=%0d b1=%0d b3=%0d b4=%0d b5=%0d b6=%0d b7=%0d b8=%0d b9/10=%0d b11=%0d b12/13=%0d b14=%0d",
                     st_frame + 1, coll[1], coll[3], coll[4], coll[5], coll[6], coll[7], coll[8], coll[9], coll[11],
                     coll[12], coll[14]);
            w_late <= 0; w_dskip <= 0; w_sskip <= 0; w_dmax <= 0; w_smax <= 0; w_stall <= 0; w_req <= 0;
        end
    end
end
`endif

endmodule
