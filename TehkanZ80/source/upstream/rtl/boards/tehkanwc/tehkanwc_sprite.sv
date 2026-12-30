//============================================================================
//
//  tehkanwc_sprite.sv - Tehkan World Cup sprite line engine (TehkanZ80 variant 4)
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
//  Sprite engine beside tehkanwc_video, with its own row cache and rows client. Line y is drawn into block 15 slot
//  y[1:0] ({0, colour[2:0], pen}, 0 = none) up to LEAD lines ahead; the display clears each pixel after showing it,
//  so a missed line shows no sprites. Per line: y scan of all 256 sprites into the hit list (block 14), prefetch,
//  wait for idle, draw the hits ascending (pen 0 clear, later on top); a draw-phase miss retries.
//  Sprites: 256 x {code, attr, x, y}, 16 x 16 x 4 bpp packed (128 B: quarters at 0 / 32 (right) / 64 (lower), row r
//  at 4r), code + 256 * attr[3], colour attr[2:0], flip X / Y attr[6] / [7], x = byte + 256 * attr[5] - 128, top = y.
module tehkanwc_sprite #(parameter int LEAD = 3)
(
    input  logic        clk,
    input  logic        reset,

    input  logic  [8:0] vc,
    input  logic        flip_x,
    input  logic        flip_y,
    input  logic [20:0] base_spr,

    output logic  [9:0] spr_a,
    input  logic  [7:0] spr_q,
    input  logic        spr_wwe,
    input  logic  [9:0] spr_wa,
    input  logic  [7:0] spr_wd,

    output logic  [7:0] hl_wa,
    output logic  [7:0] hl_wd,
    output logic        hl_we,
    output logic  [7:0] hl_ra,
    input  logic  [7:0] hl_q,

    output logic [11:0] cd_ra,
    input  logic  [7:0] cd_q,
    output logic [11:0] cd_wa,
    output logic  [7:0] cd_wd,
    output logic        cd_we,
    output logic  [8:0] ct_ra,
    input  logic  [7:0] ct_q,
    output logic  [8:0] ct_wa,
    output logic  [7:0] ct_wd,
    output logic        ct_we,

    output logic  [9:0] sb_wa,
    output logic  [7:0] sb_wd,
    output logic        sb_we,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q
);

//--------------------------------------------------------------------------- reads that meet a port-A write

logic       sfwd;
logic [7:0] sfwd_d;
wire  [7:0] oq = sfwd ? sfwd_d : spr_q;

always_ff @(posedge clk) begin
    sfwd   <= spr_wwe && spr_wa == spr_a;
    sfwd_d <= spr_wd;
end

//--------------------------------------------------------------------------- row cache fill engine

logic        req_valid, req_ready, f_idle;
logic [17:0] req_ra;

tehkanwc_fetch #(.SETW(9)) fetch
(
    .clk(clk), .reset(reset),
    .req_valid(req_valid), .req_ready(req_ready), .req_ra(req_ra), .idle(f_idle),
    .cd_wa(cd_wa), .cd_wd(cd_wd), .cd_we(cd_we), .ct_wa(ct_wa), .ct_wd(ct_wd), .ct_we(ct_we),
    .row_req(row_req), .row_addr(row_addr), .row_gnt(row_gnt), .row_rdy(row_rdy), .row_q(row_q)
);

//--------------------------------------------------------------------------- engine

localparam logic [3:0]
    S_IDLE = 4'd0,  S_LINE = 4'd1,  S_SCAN = 4'd2,  S_SH0 = 4'd3,  S_SV0 = 4'd4,  S_SV1 = 4'd5,
    S_SV2  = 4'd6,  S_SV3  = 4'd7,  S_SV4  = 4'd8,  S_SJ  = 4'd9,  S_SW  = 4'd10, S_NXT = 4'd11,
    S_WAIT = 4'd12, S_L    = 4'd13, S_LQ   = 4'd14, S_LW  = 4'd15;

logic  [3:0] st, ret_st;
logic  [7:0] next_y, y, vl;
logic        fx_l, draw, fin;
logic  [8:0] s9, hcnt, k;
logic  [3:0] j;

logic  [3:0] li, ln, qi;
logic  [7:0] lhit;
logic  [7:0] lbuf [8];
logic [17:0] prev_ra;
logic  [2:0] prev_k;
logic [17:0] ra_l, ra_r;
logic        r0;

logic  [7:0] s_code, s_attr, s_x, s_y;
logic  [2:0] e_col;
logic        e_fx;
logic  [9:0] e_x0;

logic [17:0] ring_ra [4];
logic  [3:0] ring_v;
logic  [1:0] ring_wp;

// line scheduling: t = V - 248 (0-263); line y is shown at t = y + 8
wire  [8:0] t_now = vc - 9'd248;
wire  [9:0] d_raw = {2'b00, next_y} + 10'd8 - {1'b0, t_now};
wire  [9:0] delta = d_raw[9] ? d_raw + 10'd264 : d_raw;
wire        go    = delta != 10'd0 && delta <= LEAD[9:0];
wire        late  = delta == 10'd0 || delta > 10'd232;

wire  [2:0] lk    = st == S_LQ ? qi[2:0] : li[2:0];
wire        ksel  = draw ? lk[2] : lk[0];
wire [17:0] ra_k  = ksel ? ra_r : ra_l;
wire  [2:0] by_k  = draw ? {r0, lk[1:0]} : 3'd0;
wire  [8:0] set_k = ra_k[8:0] ^ {ra_k[13:9], 4'd0};

assign ct_ra = set_k;
assign cd_ra = {set_k, by_k};

wire        in_ring  = (ring_v[0] && ring_ra[0] == ra_k) || (ring_v[1] && ring_ra[1] == ra_k) ||
                       (ring_v[2] && ring_ra[2] == ra_k) || (ring_v[3] && ring_ra[3] == ra_k);
wire  [7:0] vmask    = draw ? 8'hFF : 8'h03;
wire        miss_any = |(~lhit & vmask);
wire        lq_need  = st == S_LQ && qi != ln && !lhit[qi[2:0]] && !in_ring;

assign req_valid = lq_need;
assign req_ra    = ra_k;

wire  [8:0] scan_d = {1'b0, vl} - {1'b0, oq};
wire  [8:0] spr_d  = {1'b0, vl} - {1'b0, s_y};
wire  [3:0] srow   = spr_d[3:0] ^ {4{s_attr[7]}};

wire  [3:0] pxe    = j ^ {4{e_fx}};
wire  [7:0] pbyte  = lbuf[pxe[3:1]];
wire  [3:0] pen    = pxe[0] ? pbyte[7:4] : pbyte[3:0];
wire  [9:0] spx    = e_x0 + {6'd0, j};

always_comb begin
    spr_a = {s9[7:0], 2'd3};
    hl_ra = k[7:0];
    case (st)
        S_SV0: spr_a = {hl_q, 2'd0};
        S_SV1: spr_a = {hl_q, 2'd1};
        S_SV2: spr_a = {hl_q, 2'd2};
        S_SV3: spr_a = {hl_q, 2'd3};
        default: ;
    endcase
end

always_ff @(posedge clk) begin
    sb_we <= 1'b0;
    hl_we <= 1'b0;
    fin   <= 1'b0;
    case (st)
        S_IDLE:
            if (go) begin
                y    <= next_y;
                vl   <= next_y ^ {8{flip_y}};
                fx_l <= flip_x;
                st   <= S_LINE;
            end else if (late) begin
                next_y <= next_y == 8'd239 ? 8'd16 : next_y + 8'd1;
            end
        S_LINE: begin
            s9     <= 9'd0;
            hcnt   <= 9'd0;
            draw   <= 1'b0;
            ring_v <= 4'd0;
            st     <= S_SCAN;
        end

        // scan: y byte of sprite s9 presented, sprite s9 - 1 tested
        S_SCAN: begin
            if (s9 != 9'd0 && scan_d[8:4] == 5'd0) begin
                hl_we <= 1'b1;
                hl_wa <= hcnt[7:0];
                hl_wd <= s9[7:0] - 8'd1;
                hcnt  <= hcnt + 9'd1;
            end
            s9 <= s9 + 9'd1;
            if (s9 == 9'd256) begin
                k  <= 9'd0;
                st <= S_NXT;
            end
        end

        // hit k: list entry, then code, attribute, x, y
        S_SH0: st <= S_SV0;
        S_SV0: st <= S_SV1;
        S_SV1: begin s_code <= oq; st <= S_SV2; end
        S_SV2: begin s_attr <= oq; st <= S_SV3; end
        S_SV3: begin s_x    <= oq; st <= S_SV4; end
        S_SV4: begin s_y    <= oq; st <= S_SJ;  end
        S_SJ: begin
            ra_l   <= base_spr[20:3] + {5'd0, s_attr[3], s_code, srow[3], 1'b0, srow[2:1]};
            ra_r   <= base_spr[20:3] + {5'd0, s_attr[3], s_code, srow[3], 1'b1, srow[2:1]};
            r0     <= srow[0];
            e_col  <= s_attr[2:0];
            e_fx   <= s_attr[6];
            e_x0   <= {1'b0, s_attr[5], s_x} - 10'd128;
            ln     <= draw ? 4'd8 : 4'd2;
            lhit   <= 8'd0;
            li     <= 4'd0;
            j      <= 4'd0;
            ret_st <= draw ? S_SW : S_NXT;
            st     <= S_L;
        end
        S_SW: begin
            sb_we <= pen != 4'd0 && spx[9:8] == 2'b00;
            sb_wa <= {y[1:0], spx[7:0] ^ {8{fx_l}}};
            sb_wd <= {1'b0, e_col, pen};
            j     <= j + 4'd1;
            if (j == 4'd15) st <= S_NXT;
        end

        // next hit (k = hits taken so far, counting from 0 on each pass)
        S_NXT:
            if (k >= hcnt) begin
                if (draw) begin
                    fin <= 1'b1;
                    next_y <= y == 8'd239 ? 8'd16 : y + 8'd1;
                    st <= S_IDLE;
                end else st <= S_WAIT;
            end else st <= S_SH0;

        S_WAIT:
            if (f_idle) begin
                draw   <= 1'b1;
                k      <= 9'd0;
                ring_v <= 4'd0;
                st     <= S_NXT;
            end

        // lookup: entry li presented, entry li - 1 captured (1-clock RAM read)
        S_L: begin
            prev_ra <= ra_k;
            prev_k  <= li[2:0];
            if (li != 4'd0 && !lhit[prev_k]) begin
                lbuf[prev_k] <= cd_q;
                lhit[prev_k] <= ct_q == prev_ra[16:9];
            end
            li <= li + 4'd1;
            if (li == ln) begin
                qi <= 4'd0;
                st <= S_LQ;
            end
        end
        S_LQ:
            if (qi == 4'd0 && !miss_any) begin
                k  <= k + 9'd1;
                st <= ret_st;
            end else if (qi == ln) begin
                if (draw) st <= S_LW;
                else begin
                    k  <= k + 9'd1;
                    st <= ret_st;
                end
            end else if (!lq_need || req_ready) begin
                qi <= qi + 4'd1;
                if (lq_need) begin
                    ring_ra[ring_wp] <= ra_k;
                    ring_v[ring_wp]  <= 1'b1;
                    ring_wp          <= ring_wp + 2'd1;
                end
            end
        default:   // S_LW
            if (f_idle) begin
                ring_v <= 4'd0;
                li     <= 4'd0;
                st     <= S_L;
            end
    endcase
    if (reset) begin
        st      <= S_IDLE;
        next_y  <= 8'd16;
        ring_v  <= 4'd0;
        ring_wp <= 2'd0;
    end
end

`ifdef VERILATOR
// sim only: sprite lines skipped, longest line (clocks), most hits on a line, per frame
int sk = 0, worst = 0, cur = 0, hmax = 0;
logic [8:0] vc_d;
always_ff @(posedge clk) begin
    vc_d <= vc;
    if (st != S_IDLE) cur <= cur + 1;
    if (st == S_IDLE && !go && late) sk <= sk + 1;
    if (fin) begin
        if (cur > worst) worst <= cur;
        if (int'(hcnt) > hmax) hmax <= int'(hcnt);
        cur <= 0;
    end
    if (vc == 9'd496 && vc_d == 9'd495) begin
        if (sk != 0 || worst > 2000) $display("TWCSPR skipped=%0d worst=%0d max_hits=%0d", sk, worst, hmax);
        sk <= 0; worst <= 0; hmax <= 0;
    end
end
`endif

endmodule
