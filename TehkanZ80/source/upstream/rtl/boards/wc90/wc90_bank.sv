//============================================================================
//
//  wc90_bank.sv - Tecmo World Cup '90 board: CPU bank window row buffer (TehkanZ80 variants 9 / 10)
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
//  One CPU's banked ROM window read from DDR3 through a rows client: an 8-byte row buffer. A read in the window whose
//  row is not in the buffer asks for the row and holds the CPU (wait = 1) until it is there.

module wc90_bank
(
    input  logic        clk,
    input  logic        reset,
    input  logic        rd,             // CPU read in the window this clock
    input  logic [23:0] addr,           // index-0 byte address of the byte read
    output logic        wait_o,
    output logic  [7:0] q,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q
);

logic        bw_v;
logic [20:0] bw_ra;
logic [63:0] bw_q;
logic  [1:0] bst;
wire         hit = bw_v && bw_ra == addr[23:3];

assign wait_o = rd && !hit;
assign q      = bw_q[{addr[2:0], 3'b000} +: 8];

always_ff @(posedge clk) begin
    row_req <= 1'b0;
    case (bst)
        2'd0:
            if (rd && !hit) begin
                row_req  <= 1'b1;
                row_addr <= {1'b0, addr[23:3], 3'd0};
                bw_ra    <= addr[23:3];
                bw_v     <= 1'b0;
                bst      <= 2'd1;
            end
        2'd1: if (row_gnt) bst <= 2'd2;
        default:
            if (row_rdy) begin
                bw_q <= row_q;
                bw_v <= 1'b1;
                bst  <= 2'd0;
            end
    endcase
    if (reset) begin
        bst  <= 2'd0;
        bw_v <= 1'b0;
    end
end

endmodule
