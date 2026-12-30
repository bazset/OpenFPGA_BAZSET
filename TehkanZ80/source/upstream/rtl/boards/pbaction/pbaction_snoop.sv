//============================================================================
//
//  pbaction_snoop.sv - Z80 IM 2 acknowledge / RETI snoop for a daisy chain (TehkanZ80 variant 7)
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
//  inta = first clock of M1 + IORQ (the acknowledge cycle); reti = one clock after ED 4D was fetched as opcodes
//  (ED after CB, or CB after DD / FD, is not a prefix start). di = the byte the CPU reads.

module pbaction_snoop
(
    input  logic       clk,
    input  logic       reset,
    input  logic       m1_n,
    input  logic       mreq_n,
    input  logic       iorq_n,
    input  logic       rd_n,
    input  logic [7:0] di,
    output logic       inta,
    output logic       reti
);

wire        ack = !iorq_n && !m1_n;
wire        opf = !m1_n && !mreq_n && !rd_n;
logic       ack_d, opf_d, pf_ed, pf_cb, pf_ix;
logic [7:0] opc;

assign inta = ack && !ack_d;

always_ff @(posedge clk) begin
    ack_d <= ack;
    opf_d <= opf;
    reti  <= 1'b0;
    if (opf) opc <= di;
    if (opf_d && !opf) begin
        if (pf_ed) begin
            reti  <= opc == 8'h4D;
            pf_ed <= 1'b0;
            pf_ix <= 1'b0;
        end else if (pf_cb) begin
            pf_cb <= 1'b0;
            pf_ix <= 1'b0;
        end else begin
            pf_ed <= opc == 8'hED;
            pf_cb <= opc == 8'hCB && !pf_ix;
            pf_ix <= opc == 8'hDD || opc == 8'hFD;
        end
    end
    if (reset) begin
        pf_ed <= 1'b0;
        pf_cb <= 1'b0;
        pf_ix <= 1'b0;
        reti  <= 1'b0;
    end
end

endmodule
