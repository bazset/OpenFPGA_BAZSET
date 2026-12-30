//============================================================================
//
//  pbaction_fetch.sv - Pinball Action DDR3 row jobs into the band buffers (TehkanZ80 variant 7)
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
//  A job = one 8-byte DDR3 row (index-0 image, rows client 0; ra = byte address [20:3]) and where its bytes go.
//  Tile job (spr = 0): byte j -> band buffer block 8 at {slot, dst[7:0], j} (dst = {column, layer, plane}).
//  Sprite job (spr = 1): byte j -> line l = l0 + j (dir = 0) or l0 - j (dir = 1) of the band; written to block 1 at
//  {slot, dst[8:4] (sprite), l, dst[3:0] ({half, plane})} only when 0 <= l <= 7.
//  Jobs wait in a 16-deep queue; up to 4 rows in flight (rom_rows answers in request order); each returned row is
//  written in 8 clocks. done pulses with the slot of every finished job (the scanner's per-slot job counts).

module pbaction_fetch
(
    input  logic        clk,
    input  logic        reset,

    input  logic        job_valid,
    output logic        job_ready,
    input  logic        job_spr,
    input  logic [17:0] job_ra,
    input  logic  [1:0] job_slot,
    input  logic  [8:0] job_dst,
    input  logic  [6:0] job_l0,
    input  logic        job_dir,

    output logic        done,
    output logic  [1:0] done_slot,

    output logic [12:0] tb_wa,
    output logic [13:0] sb_wa,
    output logic  [7:0] wd,
    output logic        tb_we,
    output logic        sb_we,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q
);

// job queue: {spr, ra, slot, dst, l0, dir}
localparam int JW = 1 + 18 + 2 + 9 + 7 + 1;
logic [JW-1:0] q_j [16];
logic  [3:0]   q_wp, q_rp;
logic  [4:0]   q_cnt;
logic          pop_q;

assign job_ready = q_cnt < 5'd16;

always_ff @(posedge clk) begin
    if (job_valid && job_ready) begin
        q_j[q_wp] <= {job_spr, job_ra, job_slot, job_dst, job_l0, job_dir};
        q_wp      <= q_wp + 4'd1;
    end
    if (pop_q) q_rp <= q_rp + 4'd1;
    q_cnt <= q_cnt + {4'd0, job_valid && job_ready} - {4'd0, pop_q};
    if (reset) begin
        q_wp  <= 4'd0;
        q_rp  <= 4'd0;
        q_cnt <= 5'd0;
    end
end

// issuer
localparam logic [1:0] I_IDLE = 2'd0, I_ROW = 2'd1, I_GNT = 2'd2;
logic  [1:0]   ist;
logic [JW-1:0] j_cur;
logic  [2:0]   inflight;
logic          row_done;

wire  [17:0]   j_ra = j_cur[JW-2 -: 18];

// rows in flight: the job's destination fields, and the returned data, in request order
localparam int DW = JW - 18;
logic [DW-1:0] d_j [4];
logic [63:0]   dq [4];
logic  [1:0]   d_wp, d_rp, dq_wp;
logic  [2:0]   dq_cnt;

assign pop_q = ist == I_IDLE && q_cnt != 5'd0;

always_ff @(posedge clk) begin
    row_req <= 1'b0;
    case (ist)
        I_IDLE:
            if (pop_q) begin
                j_cur <= q_j[q_rp];
                ist   <= I_ROW;
            end
        I_ROW:
            if (inflight < 3'd4) begin
                row_req  <= 1'b1;
                row_addr <= {4'd0, j_ra, 3'd0};
                ist      <= I_GNT;
            end
        default:
            if (row_gnt) begin
                d_j[d_wp] <= {j_cur[JW-1], j_cur[DW-2:0]};
                d_wp      <= d_wp + 2'd1;
                ist       <= I_IDLE;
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

// writer: 8 bytes a row
logic          wbusy;
logic  [2:0]   wi;
logic [63:0]   w_row;
logic          w_spr, w_dir;
logic  [1:0]   w_slot;
logic  [8:0]   w_dst;
logic  [6:0]   w_l0;

assign row_done = !wbusy && dq_cnt != 3'd0;

always_ff @(posedge clk) begin
    done <= 1'b0;
    if (row_done) begin
        w_row <= dq[d_rp];
        {w_spr, w_slot, w_dst, w_l0, w_dir} <= d_j[d_rp];
        d_rp  <= d_rp + 2'd1;
        wi    <= 3'd0;
        wbusy <= 1'b1;
    end else if (wbusy) begin
        wi <= wi + 3'd1;
        if (wi == 3'd7) begin
            wbusy     <= 1'b0;
            done      <= 1'b1;
            done_slot <= w_slot;
        end
    end
    if (reset) begin
        d_rp  <= 2'd0;
        wbusy <= 1'b0;
        done  <= 1'b0;
    end
end

wire [6:0] w_l = w_dir ? w_l0 - {4'd0, wi} : w_l0 + {4'd0, wi};

assign wd    = w_row[{wi, 3'b000} +: 8];
assign tb_wa = {w_slot, w_dst[7:0], wi};
assign tb_we = wbusy && !w_spr;
assign sb_wa = {w_slot, w_dst[8:4], w_l[2:0], w_dst[3:0]};
assign sb_we = wbusy && w_spr && w_l[6:3] == 4'd0;

endmodule
