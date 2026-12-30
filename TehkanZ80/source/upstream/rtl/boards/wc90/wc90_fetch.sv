//============================================================================
//
//  wc90_fetch.sv - Tecmo World Cup '90 board: graphics unit cache fill engine (TehkanZ80 variants 9 / 10)
//  Copyright (C) 2026 Rodimus
//  Based on MAME wc90.cpp (Ernesto Corvi; BSD-3-Clause)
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
//  2-way set-associative cache of graphics units (rows client 0). A unit = one 8 x 8 block of one layer, 32 bytes =
//  4 consecutive DDR3 rows (pixel row r at bytes 4 r .. 4 r + 3).
//    wc90: 4 bpp packed. u = chars code, fg 0x0800 + {code, q}, bg 0x2800 + {code, q}, sprites 0x4800 + code
//      (q = {y half, x half}); offset 32 x (u - layer base).
//    bootleg: planes byte-interleaved by the MRA (row r's 4 bytes = planes 0-3). u = chars code, tiles 0x0800 +
//      {code, q} (bg code | 0x800), sprites 0x4800 + {code, q} (q = {x half, y half}); offset in a plane x 4: chars
//      code x 32, sprites {code, q} x 32, tiles {code[11:8], q, code[7:0]} x 32 (the tile bitswap, on the read path).
//    An unloaded region (base 0xFFFFFF) gives units of zeros.
//  Set = wc90_set; tag = u[15:8] (0xFF = empty). Data: block 1 {set, way, r, p}; tags: block 11 (scanner) and
//  block 3 (drawer) {set, way}; ways replaced in turn (block 15). Owns port A of blocks 1, 3, 11 and both of 15.
//  Scanner requests through a 16-deep queue, drawer misses through a priority slot; up to 8 rows in flight; the last
//  16 requested units are remembered so none is asked twice. A unit is written as empty tag, 32 bytes, tag; a write
//  colliding with a read waits a clock. Reset clears every tag (512 clocks).
module wc90_fetch
(
    input  logic        clk,
    input  logic        reset,
    input  logic        bl,             // bootleg board (variant 10)

    input  logic [23:0] rb_chr,         // index-0 byte address of the chars / tiles1_2 / tiles3_4 / sprites regions
                                        // (bl: chargfx / tilegfx / - / spritegfx)
    input  logic [23:0] rb_t12,
    input  logic [23:0] rb_t34,
    input  logic [23:0] rb_spr,

    // scanner requests (queued)
    input  logic        s_req_valid,
    output logic        s_req_ready,
    input  logic [15:0] s_req_u,
    // drawer request (priority slot)
    input  logic        d_req_valid,
    output logic        d_req_ready,
    input  logic [15:0] d_req_u,
    // recently requested check
    input  logic [15:0] chk_u,
    output logic        chk_hit,

    // readers this clock (collision interlock)
    input  logic        rd_data,        // drawer reads block 1 at rd_data_a
    input  logic [13:0] rd_data_a,
    input  logic        rd_dtag,        // drawer reads block 3 at rd_dtag_a
    input  logic  [8:0] rd_dtag_a,
    input  logic        rd_stag,        // scanner reads block 11 at rd_stag_a
    input  logic  [8:0] rd_stag_a,

    output logic [13:0] cd_wa,
    output logic  [7:0] cd_wd,
    output logic        cd_we,
    output logic  [8:0] ct_wa,
    output logic  [7:0] ct_wd,
    output logic        ct_we,
    output logic  [7:0] fw_ra,          // block 15 (way to replace next, per set)
    input  logic  [7:0] fw_q,
    output logic  [7:0] fw_wa,
    output logic  [7:0] fw_wd,
    output logic        fw_we,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q,

    output logic        busy
);

// (set index: wc90_set, shared with the scanner and the drawer)

//--------------------------------------------------------------------------- scanner queue

logic [15:0] q_u [16];
logic  [3:0] q_wp, q_rp;
logic  [4:0] q_cnt;
logic        pop_q;

assign s_req_ready = q_cnt < 5'd16;

always_ff @(posedge clk) begin
    if (s_req_valid && s_req_ready) begin
        q_u[q_wp] <= s_req_u;
        q_wp      <= q_wp + 4'd1;
    end
    if (pop_q) q_rp <= q_rp + 4'd1;
    q_cnt <= q_cnt + {4'd0, s_req_valid && s_req_ready} - {4'd0, pop_q};
    if (reset) begin
        q_wp  <= 4'd0;
        q_rp  <= 4'd0;
        q_cnt <= 5'd0;
    end
end

//--------------------------------------------------------------------------- drawer slot

logic        dp_v;
logic [15:0] dp_u;
logic        pop_d;

assign d_req_ready = !dp_v;

always_ff @(posedge clk) begin
    if (pop_d) dp_v <= 1'b0;
    if (d_req_valid && d_req_ready) begin
        dp_v <= 1'b1;
        dp_u <= d_req_u;
    end
    if (reset) dp_v <= 1'b0;
end

//--------------------------------------------------------------------------- recently requested units

logic [15:0] rr_u [16];
logic [15:0] rr_v;
logic  [3:0] rr_wp;

always_comb begin
    chk_hit = 1'b0;
    for (int k = 0; k < 16; k = k + 1)
        if (rr_v[k] && rr_u[k] == chk_u) chk_hit = 1'b1;
end

always_ff @(posedge clk) begin
    if (d_req_valid && d_req_ready) begin
        rr_u[rr_wp] <= d_req_u;
        rr_v[rr_wp] <= 1'b1;
        rr_wp       <= rr_wp + 4'd1;
    end else if (s_req_valid && s_req_ready) begin
        rr_u[rr_wp] <= s_req_u;
        rr_v[rr_wp] <= 1'b1;
        rr_wp       <= rr_wp + 4'd1;
    end
    if (reset) begin
        rr_v  <= 16'd0;
        rr_wp <= 4'd0;
    end
end

//--------------------------------------------------------------------------- unit -> its DDR3 row j_p (0-3)

logic [15:0] j_u;
logic  [1:0] j_p;

function automatic logic [1:0] layer_of(input logic [15:0] u);       // 0 chars, 1 fg tiles, 2 bg tiles, 3 sprites
    layer_of = u < 16'h0800 ? 2'd0 : u < 16'h2800 ? 2'd1 : u < 16'h4800 ? 2'd2 : 2'd3;
endfunction

// bootleg: both tile ranges are the one tilegfx region
function automatic logic [23:0] base_of(input logic [1:0] ly, input logic b);
    base_of = ly == 2'd0 ? rb_chr : (ly == 2'd1 || b) && ly != 2'd3 ? rb_t12 : ly == 2'd2 ? rb_t34 : rb_spr;
endfunction

wire  [1:0] j_ly   = layer_of(j_u);
wire        j_btil = bl && (j_ly == 2'd1 || j_ly == 2'd2);
wire [15:0] j_l    = j_u - (j_ly == 2'd0 ? 16'h0000 : j_ly == 2'd1 || j_btil ? 16'h0800 :
                            j_ly == 2'd2 ? 16'h2800 : 16'h4800);
wire [13:0] j_n    = j_btil ? {j_l[13:10], j_l[1:0], j_l[9:2]} : j_l[13:0];
wire [23:0] j_addr = base_of(j_ly, bl) + {5'd0, j_n, 5'd0} + {19'd0, j_p, 3'd0};

//--------------------------------------------------------------------------- issuer: 4 rows per unit

localparam logic [1:0] I_IDLE = 2'd0, I_ROW = 2'd1, I_GNT = 2'd2;
logic  [1:0] ist;
logic  [3:0] inflight;
logic        unit_done;

logic [15:0] d_u [8];
logic [63:0] dq [8];
logic  [2:0] d_wp, d_rp;
logic  [2:0] dq_wp, dq_rp;
logic  [4:0] dq_cnt;

assign pop_d = ist == I_IDLE && dp_v;
assign pop_q = ist == I_IDLE && !dp_v && q_cnt != 5'd0;

always_ff @(posedge clk) begin
    row_req <= 1'b0;
    case (ist)
        I_IDLE:
            if (pop_d) begin
                j_u <= dp_u;
                j_p <= 2'd0;
                ist <= I_ROW;
            end else if (pop_q) begin
                j_u <= q_u[q_rp];
                j_p <= 2'd0;
                ist <= I_ROW;
            end
        I_ROW:
            if ({1'b0, inflight} + dq_cnt < 5'd8) begin        // rows in flight + rows waiting fit dq
                row_req  <= 1'b1;
                row_addr <= {1'b0, j_addr[23:3], 3'd0};
                ist      <= I_GNT;
            end
        default:
            if (row_gnt) begin
                j_p <= j_p + 2'd1;
                if (j_p == 2'd3) begin
                    d_u[d_wp] <= j_u;
                    d_wp      <= d_wp + 3'd1;
                    ist       <= I_IDLE;
                end else ist <= I_ROW;
            end
    endcase
    if (reset) begin
        ist  <= I_IDLE;
        d_wp <= 3'd0;
    end
end

wire row_back = row_rdy;
always_ff @(posedge clk) begin
    inflight <= inflight + {3'd0, row_req} - {3'd0, row_back};
    if (row_rdy) begin
        dq[dq_wp] <= row_q;
        dq_wp     <= dq_wp + 3'd1;
    end
    dq_cnt <= dq_cnt + {4'd0, row_rdy} - (unit_done ? 5'd4 : 5'd0);
    if (unit_done) dq_rp <= dq_rp + 3'd4;
    if (reset) begin
        inflight <= 4'd0;
        dq_wp    <= 3'd0;
        dq_rp    <= 3'd0;
        dq_cnt   <= 5'd0;
    end
end

//--------------------------------------------------------------------------- writer: way, tag empty, 32 bytes, tag

localparam logic [2:0] W_IDLE = 3'd0, W_WAY = 3'd1, W_INV = 3'd2, W_BYTES = 3'd3, W_TAG = 3'd4;
logic   [2:0] wst;
logic   [4:0] wi;                       // {r, p}
logic [255:0] w_rows;                   // rows 3..0 of the unit (byte {r, p} = byte 4 r + p)
logic  [15:0] w_u;
logic         w_way;
logic         clr_busy;
logic   [8:0] clr_cnt;

wire  [1:0] w_ly     = layer_of(d_u[d_rp]);
wire        w_absent = base_of(w_ly, bl) == 24'hFFFFFF;
wire        way_n   = wst == W_INV ? fw_q[0] : w_way;
wire  [7:0] w_set;
wc90_set w_hash(.bl(bl), .u(w_u), .set(w_set));
wire  [8:0] w_ta    = clr_busy ? clr_cnt : {w_set, way_n};
wire [13:0] w_da    = {w_set, way_n, wi};
wire        t_block = (rd_dtag && rd_dtag_a == w_ta) || (rd_stag && rd_stag_a == w_ta);
wire        d_block = rd_data && rd_data_a == w_da;
wire        t_go    = !t_block;
wire        d_go    = !d_block;

assign unit_done = wst == W_IDLE && dq_cnt >= 5'd4 && !clr_busy;

always_ff @(posedge clk) begin
    case (wst)
        W_IDLE:
            if (unit_done) begin
                w_rows <= w_absent ? 256'd0 : {dq[dq_rp + 3'd3], dq[dq_rp + 3'd2], dq[dq_rp + 3'd1], dq[dq_rp]};
                w_u    <= d_u[d_rp];
                d_rp   <= d_rp + 3'd1;
                wi     <= 5'd0;
                wst    <= W_WAY;
            end
        W_WAY:
            wst <= W_INV;
        W_INV:
            if (t_go) begin
                w_way <= fw_q[0];
                wst   <= W_BYTES;
            end
        W_BYTES:
            if (d_go) begin
                wi <= wi + 5'd1;
                if (wi == 5'd31) wst <= W_TAG;
            end
        default:
            if (t_go) wst <= W_IDLE;
    endcase
    if (reset) begin
        d_rp <= 3'd0;
        wst  <= W_IDLE;
    end
end

always_ff @(posedge clk) begin
    if (clr_busy && t_go) begin
        clr_cnt <= clr_cnt + 9'd1;
        if (clr_cnt == 9'd511) clr_busy <= 1'b0;
    end
    if (reset) begin
        clr_busy <= 1'b1;
        clr_cnt  <= 9'd0;
    end
end

assign cd_wa = w_da;
assign cd_wd = w_rows[{wi, 3'b000} +: 8];
assign cd_we = wst == W_BYTES && d_go;
assign ct_wa = w_ta;
assign ct_wd = (clr_busy || wst == W_INV) ? 8'hFF : w_u[15:8];
assign ct_we = (clr_busy || wst == W_INV || wst == W_TAG) && t_go;

// way counter: read in W_WAY / W_INV, stepped at the tag write (never the same clock as the read)
assign fw_ra = w_set;
assign fw_wa = clr_busy ? clr_cnt[7:0] : w_set;
assign fw_wd = clr_busy ? 8'd0 : {7'd0, !w_way};
assign fw_we = clr_busy ? (t_go && !clr_cnt[8]) : (wst == W_TAG && t_go);

assign busy = clr_busy || q_cnt != 5'd0 || dp_v || ist != I_IDLE || inflight != 4'd0 || dq_cnt != 5'd0 ||
              wst != W_IDLE;

endmodule
