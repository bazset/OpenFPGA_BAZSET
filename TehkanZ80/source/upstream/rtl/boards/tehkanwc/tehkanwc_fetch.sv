//============================================================================
//
//  tehkanwc_fetch.sv - Tehkan World Cup DDR3 row cache fill engine (TehkanZ80 variant 4)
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
//  Direct-mapped cache of 8-byte DDR3 rows (index-0 image, rows client 0). A row is named by ra = byte address
//  [20:3]. Set (SETW bits: 10 tile engine, 9 sprite engine) = ra[SETW-1:0] ^ {ra[SETW+4:SETW], 0...}; tag byte =
//  ra[SETW+7:SETW] (FF = empty; the index-0 image of every set ends below byte 0x100000, so ra[17] = 0 and no row
//  has that tag). Data: byte {set, k}; tags: byte {set} (tile engine blocks 8 / 11, sprite engine blocks 10 / 9). This engine owns port A of both; the renderer
//  reads port B. Requests (ra) wait in an 8-deep queue; up to 4 rows in flight (rom_rows answers in request order);
//  each returned row is written as 8 data bytes, then its tag. After reset every tag is cleared (2^SETW clocks), so no
//  row survives a download or a board change. idle = nothing queued, in flight, being written or cleared.

module tehkanwc_fetch #(parameter int SETW = 10)
(
    input  logic        clk,
    input  logic        reset,

    input  logic        req_valid,
    output logic        req_ready,
    input  logic [17:0] req_ra,
    output logic        idle,

    output logic [SETW+2:0] cd_wa,
    output logic  [7:0] cd_wd,
    output logic        cd_we,
    output logic [SETW-1:0] ct_wa,
    output logic  [7:0] ct_wd,
    output logic        ct_we,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q
);

function automatic logic [SETW-1:0] set_of(input logic [17:0] ra);
    set_of = ra[SETW-1:0] ^ {ra[SETW+4:SETW], {(SETW-5){1'b0}}};
endfunction

// request queue
logic [17:0] q_ra [8];
logic  [2:0] q_wp, q_rp;
logic  [3:0] q_cnt;
logic        pop_q;

assign req_ready = q_cnt < 4'd8;

always_ff @(posedge clk) begin
    if (req_valid && req_ready) begin
        q_ra[q_wp] <= req_ra;
        q_wp       <= q_wp + 3'd1;
    end
    if (pop_q) q_rp <= q_rp + 3'd1;
    q_cnt <= q_cnt + {3'd0, req_valid && req_ready} - {3'd0, pop_q};
    if (reset) begin
        q_wp  <= 3'd0;
        q_rp  <= 3'd0;
        q_cnt <= 4'd0;
    end
end

// issuer
localparam logic [1:0] I_IDLE = 2'd0, I_ROW = 2'd1, I_GNT = 2'd2;
logic  [1:0] ist;
logic [17:0] j_ra;
logic  [2:0] inflight;
logic        row_done;
logic        clr_busy;
logic [SETW-1:0] clr_cnt;

// rows in flight: destination ra and returned data, in request order
logic [17:0] d_ra [4];
logic [63:0] dq [4];
logic  [1:0] d_wp, d_rp, dq_wp;
logic  [2:0] dq_cnt;

assign pop_q = ist == I_IDLE && q_cnt != 4'd0;

always_ff @(posedge clk) begin
    row_req <= 1'b0;
    case (ist)
        I_IDLE:
            if (pop_q) begin
                j_ra <= q_ra[q_rp];
                ist  <= I_ROW;
            end
        I_ROW:
            if (inflight < 3'd4) begin
                row_req  <= 1'b1;
                row_addr <= {4'd0, j_ra, 3'd0};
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

// writer: 8 data bytes, then the tag
localparam logic [1:0] W_IDLE = 2'd0, W_BYTES = 2'd1, W_TAG = 2'd2;
logic  [1:0] wst;
logic  [2:0] wi;
logic [63:0] w_row;
logic [17:0] w_ra;

assign row_done = wst == W_IDLE && dq_cnt != 3'd0 && !clr_busy;

always_ff @(posedge clk) begin
    case (wst)
        W_IDLE:
            if (row_done) begin
                w_row <= dq[d_rp];
                w_ra  <= d_ra[d_rp];
                d_rp  <= d_rp + 2'd1;
                wi    <= 3'd0;
                wst   <= W_BYTES;
            end
        W_BYTES: begin
            wi <= wi + 3'd1;
            if (wi == 3'd7) wst <= W_TAG;
        end
        default:
            wst <= W_IDLE;
    endcase
    if (reset) begin
        d_rp <= 2'd0;
        wst  <= W_IDLE;
    end
end

always_ff @(posedge clk) begin
    if (clr_busy) begin
        clr_cnt <= clr_cnt + 1'b1;
        if (&clr_cnt) clr_busy <= 1'b0;
    end
    if (reset) begin
        clr_busy <= 1'b1;
        clr_cnt  <= '0;
    end
end

assign cd_wa = {set_of(w_ra), wi};
assign cd_wd = w_row[{wi, 3'b000} +: 8];
assign cd_we = wst == W_BYTES;
assign ct_wa = clr_busy ? clr_cnt : set_of(w_ra);
assign ct_wd = clr_busy ? 8'hFF : w_ra[SETW+7:SETW];
assign ct_we = clr_busy || wst == W_TAG;

assign idle = q_cnt == 4'd0 && ist == I_IDLE && inflight == 3'd0 && dq_cnt == 3'd0 && wst == W_IDLE && !clr_busy;

endmodule
