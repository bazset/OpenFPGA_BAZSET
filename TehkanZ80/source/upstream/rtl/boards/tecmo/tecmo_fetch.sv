//============================================================================
//
//  tecmo_fetch.sv - Tecmo board DDR3 row cache fill engine (TehkanZ80 variant 6)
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
//  4-way set-associative cache of 8-byte DDR3 rows (rows client 0). ra = (index-0 byte address - 0x80000) >> 3;
//  set = ra[8:0] ^ {ra[16:9], 1'b0}; tag byte from ra[16:9] (0xFF = empty). Data: block 1 {set, way, k}; tags:
//  block 11 (scanner) and block 3 (drawer) {set, way}; ways replaced in turn (2-bit counter per set, block 15). Owns
//  port A of blocks 1, 3, 11 and both ports of 15.
//  Scanner requests through a 16-deep queue, drawer misses through a priority slot; up to 4 rows in flight; the last
//  16 requested rows are remembered. A row is written as empty tag, 8 bytes, tag; a write colliding with a read
//  waits a clock. Reset clears every tag (2048 clocks).
module tecmo_fetch
(
    input  logic        clk,
    input  logic        reset,

    // scanner requests (queued)
    input  logic        s_req_valid,
    output logic        s_req_ready,
    input  logic [16:0] s_req_ra,
    // drawer request (priority slot)
    input  logic        d_req_valid,
    output logic        d_req_ready,
    input  logic [16:0] d_req_ra,
    // recently requested check
    input  logic [16:0] chk_ra,
    output logic        chk_hit,

    // readers this clock (collision interlock)
    input  logic        rd_data,        // drawer reads block 1 at rd_data_a
    input  logic [13:0] rd_data_a,
    input  logic        rd_dtag,        // drawer reads block 3 at rd_dtag_a
    input  logic [10:0] rd_dtag_a,
    input  logic        rd_stag,        // scanner reads block 11 at rd_stag_a
    input  logic [10:0] rd_stag_a,

    output logic [13:0] cd_wa,
    output logic  [7:0] cd_wd,
    output logic        cd_we,
    output logic [10:0] ct_wa,
    output logic  [7:0] ct_wd,
    output logic        ct_we,
    output logic  [8:0] fw_ra,          // block 15 (way to replace next, per set)
    input  logic  [7:0] fw_q,
    output logic  [8:0] fw_wa,
    output logic  [7:0] fw_wd,
    output logic        fw_we,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q,

    output logic        busy
);

function automatic logic [8:0] set_of(input logic [16:0] ra);
    set_of = ra[8:0] ^ {ra[16:9], 1'b0};
endfunction

//--------------------------------------------------------------------------- scanner queue

logic [16:0] q_ra [16];
logic  [3:0] q_wp, q_rp;
logic  [4:0] q_cnt;
logic        pop_q;

assign s_req_ready = q_cnt < 5'd16;

always_ff @(posedge clk) begin
    if (s_req_valid && s_req_ready) begin
        q_ra[q_wp] <= s_req_ra;
        q_wp       <= q_wp + 4'd1;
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
logic [16:0] dp_ra;
logic        pop_d;

assign d_req_ready = !dp_v;

always_ff @(posedge clk) begin
    if (pop_d) dp_v <= 1'b0;
    if (d_req_valid && d_req_ready) begin
        dp_v  <= 1'b1;
        dp_ra <= d_req_ra;
    end
    if (reset) dp_v <= 1'b0;
end

//--------------------------------------------------------------------------- recently requested rows

logic [16:0] rr_ra [16];
logic [15:0] rr_v;
logic  [3:0] rr_wp;

always_comb begin
    chk_hit = 1'b0;
    for (int k = 0; k < 16; k = k + 1)
        if (rr_v[k] && rr_ra[k] == chk_ra) chk_hit = 1'b1;
end

always_ff @(posedge clk) begin
    if (d_req_valid && d_req_ready) begin
        rr_ra[rr_wp] <= d_req_ra;
        rr_v[rr_wp]  <= 1'b1;
        rr_wp        <= rr_wp + 4'd1;
    end else if (s_req_valid && s_req_ready) begin
        rr_ra[rr_wp] <= s_req_ra;
        rr_v[rr_wp]  <= 1'b1;
        rr_wp        <= rr_wp + 4'd1;
    end
    if (reset) begin
        rr_v  <= 16'd0;
        rr_wp <= 4'd0;
    end
end

//--------------------------------------------------------------------------- issuer

localparam logic [1:0] I_IDLE = 2'd0, I_ROW = 2'd1, I_GNT = 2'd2;
logic  [1:0] ist;
logic [16:0] j_ra;
logic  [2:0] inflight;
logic        row_done;

logic [16:0] d_ra [4];
logic [63:0] dq [4];
logic  [1:0] d_wp, d_rp, dq_wp;
logic  [2:0] dq_cnt;

assign pop_d = ist == I_IDLE && dp_v;
assign pop_q = ist == I_IDLE && !dp_v && q_cnt != 5'd0;

always_ff @(posedge clk) begin
    row_req <= 1'b0;
    case (ist)
        I_IDLE:
            if (pop_d) begin
                j_ra <= dp_ra;
                ist  <= I_ROW;
            end else if (pop_q) begin
                j_ra <= q_ra[q_rp];
                ist  <= I_ROW;
            end
        I_ROW:
            if (inflight < 3'd4) begin
                row_req  <= 1'b1;
                row_addr <= 25'h0080000 + {5'd0, j_ra, 3'd0};
                ist      <= I_GNT;
            end
        default:
            if (row_gnt) begin
                d_ra[d_wp] <= j_ra;
                d_wp       <= d_wp + 2'd1;
                ist        <= I_IDLE;
            end
    endcase
    if (reset) begin
        ist  <= I_IDLE;
        d_wp <= 2'd0;
    end
end

always_ff @(posedge clk) begin
    inflight <= inflight + {2'd0, row_req} - {2'd0, row_done};
    if (row_rdy) begin
        dq[dq_wp] <= row_q;
        dq_wp     <= dq_wp + 2'd1;
    end
    dq_cnt <= dq_cnt + {2'd0, row_rdy} - {2'd0, row_done};
    if (reset) begin
        inflight <= 3'd0;
        dq_wp    <= 2'd0;
        dq_cnt   <= 3'd0;
    end
end

//--------------------------------------------------------------------------- writer: way, tag 0, 8 data bytes, tag

localparam logic [2:0] W_IDLE = 3'd0, W_WAY = 3'd1, W_INV = 3'd2, W_BYTES = 3'd3, W_TAG = 3'd4;
logic  [2:0] wst;
logic  [2:0] wi;
logic [63:0] w_row;
logic [16:0] w_ra;
logic  [1:0] w_way;
logic        clr_busy;
logic [10:0] clr_cnt;

wire   [1:0] way_n   = wst == W_INV ? fw_q[1:0] : w_way;
wire   [8:0] w_set   = set_of(w_ra);
wire  [10:0] w_ta    = clr_busy ? clr_cnt : {w_set, way_n};
wire  [13:0] w_da    = {w_set, way_n, wi};
wire         t_block = (rd_dtag && rd_dtag_a == w_ta) || (rd_stag && rd_stag_a == w_ta);
wire         d_block = rd_data && rd_data_a == w_da;
wire         t_go    = !t_block;
wire         d_go    = !d_block;

assign row_done = wst == W_IDLE && dq_cnt != 3'd0 && !clr_busy;

always_ff @(posedge clk) begin
    case (wst)
        W_IDLE:
            if (row_done) begin
                w_row <= dq[d_rp];
                w_ra  <= d_ra[d_rp];
                d_rp  <= d_rp + 2'd1;
                wi    <= 3'd0;
                wst   <= W_WAY;
            end
        W_WAY:
            wst <= W_INV;
        W_INV:
            if (t_go) begin
                w_way <= fw_q[1:0];
                wst   <= W_BYTES;
            end
        W_BYTES:
            if (d_go) begin
                wi <= wi + 3'd1;
                if (wi == 3'd7) wst <= W_TAG;
            end
        default:
            if (t_go) wst <= W_IDLE;
    endcase
    if (reset) begin
        d_rp <= 2'd0;
        wst  <= W_IDLE;
    end
end

always_ff @(posedge clk) begin
    if (clr_busy && t_go) begin
        clr_cnt <= clr_cnt + 11'd1;
        if (clr_cnt == 11'd2047) clr_busy <= 1'b0;
    end
    if (reset) begin
        clr_busy <= 1'b1;
        clr_cnt  <= 11'd0;
    end
end

assign cd_wa = w_da;
assign cd_wd = w_row[{wi, 3'b000} +: 8];
assign cd_we = wst == W_BYTES && d_go;
assign ct_wa = w_ta;
assign ct_wd = (clr_busy || wst == W_INV) ? 8'hFF : w_ra[16:9];
assign ct_we = (clr_busy || wst == W_INV || wst == W_TAG) && t_go;

// way counter: read in W_WAY / W_INV, stepped at the tag write (never the same clock as the read)
assign fw_ra = w_set;
assign fw_wa = clr_busy ? clr_cnt[8:0] : w_set;
assign fw_wd = clr_busy ? 8'd0 : {6'd0, w_way + 2'd1};
assign fw_we = clr_busy ? (t_go && clr_cnt[10:9] == 2'd0) : (wst == W_TAG && t_go);

assign busy = clr_busy || q_cnt != 5'd0 || dp_v || ist != I_IDLE || inflight != 3'd0 || dq_cnt != 3'd0 ||
              wst != W_IDLE;

endmodule
