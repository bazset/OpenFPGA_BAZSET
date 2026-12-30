//============================================================================
//
//  wc90_set.sv - Tecmo World Cup '90 board: unit cache set index (TehkanZ80 variants 9 / 10)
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
//  Set index of graphics unit u in the wc90_fetch unit cache (tag = u[15:8]); shared by the scanner, the drawer and
//  the fill engine. wc90: u[7:0] ^ u[15:8]. Bootleg: (u[7:0] x 0x9D) ^ (u[15:8] x 0x35) mod 256 (the plain XOR packs
//  the bootleg's tile numbers of one scanner window into few sets).

module wc90_set
(
    input  logic        bl,
    input  logic [15:0] u,
    output logic  [7:0] set
);

wire [7:0] lo = u[7:0];
wire [7:0] hi = u[15:8];
wire [7:0] lo_m = lo + {lo[5:0], 2'b00} + {lo[4:0], 3'b000} + {lo[3:0], 4'b0000} + {lo[0], 7'b0000000};   // x 0x9D
wire [7:0] hi_m = hi + {hi[5:0], 2'b00} + {hi[3:0], 4'b0000} + {hi[2:0], 5'b00000};                      // x 0x35

assign set = bl ? lo_m ^ hi_m : lo ^ hi;

endmodule
