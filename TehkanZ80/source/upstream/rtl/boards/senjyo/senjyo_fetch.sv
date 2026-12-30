//============================================================================
//
//  senjyo_fetch.sv - Senjyo / Star Force graphics row engine: DDR3 rows (rom_rows client) into the slot cache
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
//  A job = one 8 x 8 quadrant of a tile / sprite: the 8-byte rows of planes 0 / 1 / 2 (row, row + stride, row +
//  2 x stride) into slot bytes {slot, plane, 0-7} of the slot cache (RAM pool block 1, 512 slots x 32 bytes, 16K).
//  Jobs queue in an 8-deep FIFO (job_ready low = full); up to 4 rows in flight; rows come back in request order and
//  are written 8 bytes each; after plane 2 the job's code byte goes to slot byte {slot, 3, 0} (the tile code the
//  drawer colours the quadrant with, so pixels and colour always come from the same map read). done_cnt counts
//  finished jobs (all three rows and the code byte written).

module senjyo_fetch
(
    input  logic        clk,
    input  logic        reset,

    input  logic        job_valid,
    output logic        job_ready,
    input  logic  [8:0] job_slot,
    input  logic [16:0] job_row,         // index-0 byte address >> 3 of the plane 0 row
    input  logic  [1:0] job_stride,      // plane stride: 0 = 0x1000, 1 = 0x2000, 2 = 0x4000 bytes
    input  logic  [7:0] job_code,        // written to slot byte {slot, 3, 0}
    output logic [11:0] done_cnt,

    output logic [13:0] sc_wa,
    output logic  [7:0] sc_wd,
    output logic        sc_we,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q
);

// job FIFO
logic  [8:0] qs_slot   [8];
logic [16:0] qs_row    [8];
logic  [1:0] qs_stride [8];
logic  [7:0] qs_code   [8];
logic  [2:0] q_wp, q_rp;
logic  [3:0] q_cnt;
logic        pop_q;

assign job_ready = q_cnt < 4'd8;

always_ff @(posedge clk) begin
    if (job_valid && job_ready) begin
        qs_slot[q_wp]   <= job_slot;
        qs_row[q_wp]    <= job_row;
        qs_stride[q_wp] <= job_stride;
        qs_code[q_wp]   <= job_code;
        q_wp            <= q_wp + 3'd1;
    end
    if (pop_q) q_rp <= q_rp + 3'd1;
    q_cnt <= q_cnt + {3'd0, job_valid && job_ready} - {3'd0, pop_q};
    if (reset) begin
        q_wp  <= 3'd0;
        q_rp  <= 3'd0;
        q_cnt <= 4'd0;
    end
end

// issuer: three rows per job
localparam logic [1:0] I_IDLE = 2'd0, I_ROW = 2'd1, I_GNT = 2'd2;
logic  [1:0] ist;
logic  [8:0] j_slot;
logic [16:0] j_row;
logic  [1:0] j_stride, j_p;
logic  [7:0] j_code;
logic  [2:0] inflight;
logic        row_done;

wire [16:0] srows  = j_stride == 2'd0 ? 17'h00200 : j_stride == 2'd1 ? 17'h00400 : 17'h00800;
wire [16:0] j_addr = j_row + (j_p == 2'd0 ? 17'd0 : j_p == 2'd1 ? srows : {srows[15:0], 1'b0});

assign pop_q = ist == I_IDLE && q_cnt != 4'd0;

// destination and data FIFOs (rows in flight, in request order)
logic [8:0] d_slot [4];
logic [1:0] d_p    [4];
logic [7:0] d_code [4];
logic [63:0] dq    [4];
logic [1:0] d_wp, d_rp, dq_wp;
logic [2:0] dq_cnt;

always_ff @(posedge clk) begin
    row_req <= 1'b0;
    case (ist)
        I_IDLE:
            if (pop_q) begin
                j_slot   <= qs_slot[q_rp];
                j_row    <= qs_row[q_rp];
                j_stride <= qs_stride[q_rp];
                j_code   <= qs_code[q_rp];
                j_p      <= 2'd0;
                ist      <= I_ROW;
            end
        I_ROW:
            if (inflight < 3'd4) begin
                row_req  <= 1'b1;
                row_addr <= {5'd0, j_addr[16:0], 3'd0};
                ist      <= I_GNT;
            end
        default:
            if (row_gnt) begin
                d_slot[d_wp] <= j_slot;
                d_p[d_wp]    <= j_p;
                d_code[d_wp] <= j_code;
                d_wp         <= d_wp + 2'd1;
                if (j_p == 2'd2) ist <= I_IDLE;
                else begin
                    j_p <= j_p + 2'd1;
                    ist <= I_ROW;
                end
            end
    endcase
    if (reset) begin
        ist     <= I_IDLE;
        d_wp    <= 2'd0;
        row_req <= 1'b0;
    end
end

always_ff @(posedge clk) begin
    inflight <= inflight + {2'd0, row_req} - {2'd0, row_done};
    if (reset) inflight <= 3'd0;
end

always_ff @(posedge clk) begin
    if (row_rdy) begin
        dq[dq_wp] <= row_q;
        dq_wp     <= dq_wp + 2'd1;
    end
    dq_cnt <= dq_cnt + {2'd0, row_rdy} - {2'd0, row_done};
    if (reset) begin
        dq_wp  <= 2'd0;
        dq_cnt <= 3'd0;
    end
end

// writer: 8 bytes per row, then (plane 2) the code byte; the job is done after the code byte
logic        w_busy, w_cb;
logic  [2:0] wi;
logic [63:0] w_row;
logic  [8:0] w_slot;
logic  [1:0] w_p;
logic  [7:0] w_code;

assign row_done = !w_busy && dq_cnt != 3'd0;

always_ff @(posedge clk) begin
    if (row_done) begin
        w_row  <= dq[d_rp];
        w_slot <= d_slot[d_rp];
        w_p    <= d_p[d_rp];
        w_code <= d_code[d_rp];
        d_rp   <= d_rp + 2'd1;
        wi     <= 3'd0;
        w_busy <= 1'b1;
    end else if (w_cb) begin
        w_cb     <= 1'b0;
        w_busy   <= 1'b0;
        done_cnt <= done_cnt + 12'd1;
    end else if (w_busy) begin
        wi <= wi + 3'd1;
        if (wi == 3'd7) begin
            if (w_p == 2'd2) w_cb <= 1'b1;
            else w_busy <= 1'b0;
        end
    end
    if (reset) begin
        d_rp     <= 2'd0;
        w_busy   <= 1'b0;
        w_cb     <= 1'b0;
        done_cnt <= 12'd0;
    end
end

assign sc_we = w_busy;
assign sc_wa = w_cb ? {w_slot, 2'd3, 3'd0} : {w_slot, w_p, wi};
assign sc_wd = w_cb ? w_code : w_row[{wi, 3'b000} +: 8];

endmodule
