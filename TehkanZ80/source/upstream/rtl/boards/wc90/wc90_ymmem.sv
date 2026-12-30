//============================================================================
//
//  wc90_ymmem.sv - Tecmo World Cup '90 board: YM2608 memories from DDR3 (TehkanZ80 variant 9)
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
//  The YM2608's two memories, read from DDR3 through one rows client (one row request at a time):
//    rhythm ROM (ra_*, 8K, the chip's internal ADPCM-A samples, region ym2608): 6 row buffers of 8 bytes, replaced in
//      turn. The 6 rhythm channels each read their sample bytes in order, so a channel misses once per 8 bytes (16
//      samples); a hit answers in the next clock. The chip finishes an FM sample only when its rhythm reads are
//      answered (ym2608sv contract): at prescaler 6 (the only one the game uses) a sample is 144 chip clocks = 864 clk.
//    ADPCM-B memory (mb_*, region ymsnd, 128K, zero-filled past the dump by the MRA): one row
//      buffer. Writes (record mode) are acknowledged and dropped: the memory is ROM here.
//  A region the set does not load (base 0xFFFFFF) reads 0.

module wc90_ymmem
(
    input  logic        clk,
    input  logic        reset,

    input  logic [23:0] rb_rhy,         // index-0 byte address of region ym2608 / ymsnd
    input  logic [23:0] rb_adb,

    input  logic        ra_req,
    input  logic [12:0] ra_addr,
    output logic        ra_ack,
    output logic  [7:0] ra_data,

    input  logic        mb_req,
    input  logic        mb_we,
    input  logic [23:0] mb_addr,
    output logic        mb_ack,
    output logic  [7:0] mb_rdata,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q
);

//--------------------------------------------------------------------------- rhythm row buffers

logic  [5:0] rv;
logic  [9:0] rt [6];                    // ra_addr[12:3] of each buffer
logic [63:0] rd [6];
logic  [2:0] r_next;                    // buffer replaced next

logic  [2:0] r_hw;
logic        r_hit;
always_comb begin
    r_hit = 1'b0;
    r_hw  = 3'd0;
    for (int i = 0; i < 6; i = i + 1)
        if (rv[i] && rt[i] == ra_addr[12:3]) begin
            r_hit = 1'b1;
            r_hw  = i[2:0];
        end
end

//--------------------------------------------------------------------------- ADPCM-B row buffer

logic        bv;
logic [13:0] bt;                        // mb_addr[16:3]
logic [63:0] bd;
wire         b_hit = bv && bt == mb_addr[16:3];

//--------------------------------------------------------------------------- answers and row requests

localparam logic [1:0] M_IDLE = 2'd0, M_GNT = 2'd1, M_RDY = 2'd2;
logic  [1:0] mst;
logic        m_rhy;                     // the row in flight is a rhythm row

wire r_abs = rb_rhy == 24'hFFFFFF;
wire b_abs = rb_adb == 24'hFFFFFF;

always_ff @(posedge clk) begin
    row_req <= 1'b0;
    // a request stays up until acknowledged; the chip drops it the clock after the acknowledge
    ra_ack <= 1'b0;
    mb_ack <= 1'b0;
    if (ra_req && !ra_ack && (r_hit || r_abs)) begin
        ra_ack  <= 1'b1;
        ra_data <= r_abs ? 8'h00 : rd[r_hw][{ra_addr[2:0], 3'b000} +: 8];
    end
    if (mb_req && !mb_ack && (mb_we || b_hit || b_abs)) begin
        mb_ack   <= 1'b1;
        mb_rdata <= b_abs ? 8'h00 : bd[{mb_addr[2:0], 3'b000} +: 8];
    end
    case (mst)
        M_IDLE:
            if (ra_req && !ra_ack && !r_hit && !r_abs) begin
                row_req  <= 1'b1;
                row_addr <= {1'b0, rb_rhy + {11'd0, ra_addr[12:3], 3'd0}};
                rt[r_next] <= ra_addr[12:3];
                rv[r_next] <= 1'b0;
                m_rhy    <= 1'b1;
                mst      <= M_GNT;
            end else if (mb_req && !mb_ack && !mb_we && !b_hit && !b_abs) begin
                row_req  <= 1'b1;
                row_addr <= {1'b0, rb_adb + {7'd0, mb_addr[16:3], 3'd0}};
                bt       <= mb_addr[16:3];
                bv       <= 1'b0;
                m_rhy    <= 1'b0;
                mst      <= M_GNT;
            end
        M_GNT: if (row_gnt) mst <= M_RDY;
        default:
            if (row_rdy) begin
                if (m_rhy) begin
                    rd[r_next] <= row_q;
                    rv[r_next] <= 1'b1;
                    r_next     <= r_next == 3'd5 ? 3'd0 : r_next + 3'd1;
                end else begin
                    bd <= row_q;
                    bv <= 1'b1;
                end
                mst <= M_IDLE;
            end
    endcase
    if (reset) begin
        mst    <= M_IDLE;
        rv     <= 6'd0;
        bv     <= 1'b0;
        r_next <= 3'd0;
        ra_ack <= 1'b0;
        mb_ack <= 1'b0;
    end
end

endmodule
