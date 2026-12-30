//============================================================================
//
//  tecmo_draw.sv - Tecmo board line drawer (TehkanZ80 variant 6)
//  Copyright (C) 2026 Rodimus
//  Based on MAME tecmo.cpp (Nicola Salmoria; BSD-3-Clause)
//  Based on MAME tecmo_spr.cpp (David Haywood; BSD-3-Clause)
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
//  Draws one scanned line from its draw list (tecmo_scan) into composed-line slot lbs: bg, fg, tx, sprites 255 -> 0;
//  a reader stage (tags, 4 data bytes of the half row, tag again) and a writer stage (8 pixels) overlap.
//  Composed line: block 12 = palette index [7:0], block 13 = [9:8], block 14 = {taken, L} (L = topmost opaque layer:
//  0 none, 1 bg, 2 fg, 3 tx). Palette: sprites 0-255, tx 256-511, fg 512-767, bg 768-1023; nothing opaque = 0x100.
//  Sprites: the first opaque pixel wins; hidden behind tx (priority 1), fg / tx (2), any layer (3).
//  A tag must match before and after its data read; a missing row is requested and its tag polled (re-asked every
//  1024 clocks). Only vx 0-255 are written, at vx ^ {8{flip}}.
module tecmo_draw
(
    input  logic        clk,
    input  logic        reset,

    input  logic        start,
    input  logic  [2:0] slot,
    input  logic  [1:0] lbs,
    input  logic        flip,
    input  logic  [2:0] fb,
    input  logic  [2:0] ff,
    input  logic  [7:0] nspr,
    input  logic [16:0] ra_tx,
    input  logic [16:0] ra_fg,
    input  logic [16:0] ra_bg,
    input  logic [16:0] ra_spr,
    output logic        busy,

    output logic [11:0] lr_a,
    input  logic  [7:0] lr_q9,
    input  logic  [7:0] lr_q10,

    output logic        dt_rd,
    output logic [10:0] dt_a,
    input  logic  [7:0] dt_q,
    output logic        dd_rd,
    output logic [13:0] dd_a,
    input  logic  [7:0] dd_q,

    output logic  [9:0] lb_wa,
    output logic  [7:0] lb_wd12,
    output logic  [7:0] lb_wd13,
    output logic        lb_we,
    output logic  [7:0] lb_wd14,
    output logic        lb_we14,
    output logic  [9:0] st_ra,
    input  logic  [7:0] st_q,
    output logic        st_use,          // the clock's state read (block 14) is used
    output logic        lr_use,          // the clock's list read (blocks 9 / 10) is used

    output logic        d_req_valid,
    input  logic        d_req_ready,
    output logic [16:0] d_req_ra,

    output logic        stall           // a row was missing (one clock per waiting clock)
);

localparam logic [3:0]
    R_IDLE = 4'd0, R_N = 4'd1, R_TA = 4'd2, R_D1 = 4'd3, R_D2 = 4'd4, R_D3 = 4'd5, R_C = 4'd6, R_W = 4'd7,
    R_MISS = 4'd8, R_P0 = 4'd9, R_END = 4'd10;

logic  [3:0] rs;
logic  [1:0] rway;
logic  [2:0] tw;                         // way whose tag is read (tag scan), 4 = done
logic        tfound;
logic  [8:0] e, e_end;
logic [31:0] ent;
logic  [1:0] kind;                       // 0 bg, 1 fg, 2 tx, 3 sprite
logic [16:0] ra;
logic  [7:0] d0, d1, d2, d3;
logic [10:0] poll;

// line constants
logic  [2:0] l_slot;
logic  [1:0] l_lbs;
logic        l_flip;
logic  [2:0] l_fb, l_ff;

// list prefetch: entry ne is read into nent while the reader works on entry e
logic  [1:0] lst;
logic  [8:0] ne;
logic  [7:0] nb0, nb2;
logic [31:0] nent;
logic  [1:0] nkind;
logic        nv;
wire  [1:0] kind_n = ne < 9'd33 ? 2'd0 : ne < 9'd66 ? 2'd1 : ne < 9'd98 ? 2'd2 : 2'd3;
wire [16:0] base_n = nkind == 2'd0 ? ra_bg : nkind == 2'd1 ? ra_fg : nkind == 2'd2 ? ra_tx : ra_spr;
wire  [8:0] set    = ra[8:0] ^ {ra[16:9], 1'b0};
wire  [7:0] vtag   = ra[16:9];
wire        half   = ent[15];

logic        w_busy;
logic  [3:0] wj;
logic  [1:0] w_kind;
logic [31:0] w_bytes;
logic  [9:0] w_x;
logic  [3:0] w_col;
logic  [1:0] w_pri;
logic        w_fx;
logic  [1:0] w_lbs;
logic        w_flip;

// writer hand-off
logic        wb_full;
logic  [1:0] wb_kind;
logic [31:0] wb_bytes;
logic  [9:0] wb_x;                       // v-space x of pixel 0 (signed, -8 .. 263)
logic  [3:0] wb_col;
logic  [1:0] wb_pri;
logic        wb_fx;

wire  [9:0] x0_e = kind == 2'd3 ? {1'b0, ent[31:23]} - 10'd8 :
                   kind == 2'd0 ? {e[6:0], 3'd0} - {7'd0, l_fb} :
                   kind == 2'd1 ? {e[6:0] - 7'd33, 3'd0} - {7'd0, l_ff} :
                                  {e[6:0] - 7'd66, 3'd0};

// hand-over to the writer: R_C (first clock after the last data byte and the closing tag read) or R_W (waiting
// for the writer, tag read again every clock)
wire        rd_take = (rs == R_C || rs == R_W) && dt_q == vtag && !wb_full;
wire  [7:0] rd_b3   = rs == R_C ? dd_q : d3;
wire        nxt_ok  = e + 9'd1 != e_end && nv;          // entry e + 1 already prefetched
wire        consume = (rs == R_N && e != e_end && nv) || (rd_take && nxt_ok);
wire  [1:0] way_now = tfound ? rway : 2'd3;

always_comb begin
    lr_a        = {l_slot, ne[7:0], lst == 2'd1};
    dt_rd       = 1'b0;
    dt_a        = {set, rway};
    dd_rd       = 1'b0;
    dd_a        = {set, rway, half, 2'd0};
    d_req_valid = 1'b0;
    d_req_ra    = ra;
    case (rs)
        R_TA: begin
            dt_rd = !tw[2];
            dt_a  = {set, tw[1:0]};
            // tag decision clock: the first data byte of the hit way is read in the same clock
            if (tw[2] && (tfound || dt_q == vtag)) begin
                dd_rd = 1'b1;
                dd_a  = {set, way_now, half, 2'd0};
            end
        end
        R_P0: begin dt_rd = !tw[2]; dt_a = {set, tw[1:0]}; end
        R_D1: begin dd_rd = 1'b1; dd_a = {set, rway, half, 2'd1}; end
        R_D2: begin dd_rd = 1'b1; dd_a = {set, rway, half, 2'd2}; end
        // last data byte and the closing tag read in one clock (the tag read is not before any data read)
        R_D3: begin dd_rd = 1'b1; dd_a = {set, rway, half, 2'd3}; dt_rd = 1'b1; end
        R_W: dt_rd = 1'b1;
        R_MISS: d_req_valid = 1'b1;
        default: ;
    endcase
end

assign stall = rs == R_MISS || rs == R_P0;

always_ff @(posedge clk) begin
    case (rs)
        R_IDLE:
            if (start) begin
                l_slot <= slot;
                l_lbs  <= lbs;
                l_flip <= flip;
                l_fb   <= fb;
                l_ff   <= ff;
                e      <= 9'd0;
                e_end  <= 9'd98 + {1'b0, nspr};
                rs     <= R_N;
            end
        R_N:
            if (e == e_end) rs <= R_END;
            else if (nv) begin
                ent    <= nent;
                kind   <= nkind;
                ra     <= base_n + {2'd0, nent[14:0]};
                tw     <= 3'd0;
                tfound <= 1'b0;
                rs     <= R_TA;
            end
        // the 4 ways' tags, way tw presented, way tw - 1 compared (the hit way's tag is read again after the data)
        R_TA: begin
            tw <= tw + 3'd1;
            if (tw != 3'd0 && !tfound && dt_q == vtag) begin
                tfound <= 1'b1;
                rway   <= tw[1:0] - 2'd1;
            end
            if (tw == 3'd4) begin
                rway <= way_now;
                rs   <= (tfound || dt_q == vtag) ? R_D1 : R_MISS;
            end
        end
        R_D1: begin
            d0 <= dd_q;
            rs <= R_D2;
        end
        R_D2: begin d1 <= dd_q; rs <= R_D3; end
        R_D3: begin d2 <= dd_q; rs <= R_C; end
        R_C, R_W: begin
            if (rs == R_C) d3 <= dd_q;
            if (dt_q != vtag) rs <= R_MISS;
            else if (wb_full) rs <= R_W;
            else begin
                e <= e + 9'd1;
                if (nxt_ok) begin
                    ent    <= nent;
                    kind   <= nkind;
                    ra     <= base_n + {2'd0, nent[14:0]};
                    tw     <= 3'd0;
                    tfound <= 1'b0;
                    rs     <= R_TA;
                end else rs <= R_N;
            end
        end
        R_MISS:
            if (d_req_ready) begin
                poll   <= 11'd0;
                tw     <= 3'd0;
                tfound <= 1'b0;
                rs     <= R_P0;
            end
        // polling: the 4 tags again until one is the row's (then the full read again), re-asked every 1024 scans
        R_P0: begin
            tw <= tw + 3'd1;
            if (tw == 3'd4) begin
                tw <= 3'd0;
                if (tfound || dt_q == vtag) begin
                    tfound <= 1'b0;
                    rs     <= R_TA;
                end else if (poll[10]) rs <= R_MISS;
                else poll <= poll + 11'd1;
            end else if (tw != 3'd0 && dt_q == vtag) tfound <= 1'b1;
        end
        R_END:
            if (!wb_full && !w_busy) rs <= R_IDLE;
        default: rs <= R_IDLE;
    endcase
    if (reset) rs <= R_IDLE;
end

// list prefetch (blocks 9 / 10 port B): 0 present byte 0, 1 present byte 1 / take bytes 0 / 2, 2 take bytes 1 / 3
always_ff @(posedge clk) begin
    if (consume) nv <= 1'b0;
    case (lst)
        2'd0:
            if (rs != R_IDLE && !nv && ne != e_end) lst <= 2'd1;
        2'd1: begin
            nb0 <= lr_q9;
            nb2 <= lr_q10;
            lst <= 2'd2;
        end
        default: begin
            nent  <= {lr_q10, nb2, lr_q9, nb0};
            nkind <= kind_n;
            nv    <= 1'b1;
            ne    <= ne + 9'd1;
            lst   <= 2'd0;
        end
    endcase
    if (rs == R_IDLE) begin
        ne  <= 9'd0;
        nv  <= 1'b0;
        lst <= 2'd0;
    end
    if (reset) begin
        lst <= 2'd0;
        nv  <= 1'b0;
    end
end

//--------------------------------------------------------------------------- writer

// sprite read-modify-write: stage B (pixel wj - 1) decides on the state read in stage A
logic        sb_v;
logic  [3:0] sb_pen;
logic  [7:0] sb_pos;

function automatic logic [3:0] nib(input logic [31:0] b, input logic [2:0] j);
    nib = b[{j[2:1], ~j[0], 2'b00} +: 4];
endfunction

wire  [2:0] wj3   = wj[2:0];
wire  [2:0] pj    = (w_kind == 2'd3 && w_fx) ? ~wj3 : wj3;
wire  [3:0] pen   = nib(w_bytes, pj);
wire  [9:0] vx    = w_x + {6'd0, wj};
wire        vx_ok = !vx[9] && !vx[8];
wire  [7:0] pos   = vx[7:0] ^ {8{w_flip}};

// stage B state (forwarded when the clock's write is at the same position)
logic       fw_v;
logic [7:0] fw_d;
wire  [7:0] sb_state = fw_v ? fw_d : st_q;
wire  [1:0] sb_l     = sb_state[1:0];
wire        sb_hide  = (w_pri == 2'd1 && sb_l == 2'd3) || (w_pri == 2'd2 && sb_l[1]) || (w_pri == 2'd3 && sb_l != 2'd0);
wire        sb_wr    = sb_v && !sb_state[2];

// tile segments: read the other half of the slot pair, never the address being written
assign st_ra  = {w_lbs ^ {1'b0, w_kind != 2'd3}, pos};
assign st_use = w_busy && w_kind == 2'd3 && wj[3] == 1'b0;
assign lr_use = lst != 2'd2 && (lst == 2'd1 || (rs != R_IDLE && !nv && ne != e_end));

always_comb begin
    lb_wa   = {w_lbs, pos};
    lb_wd12 = {w_col, pen};
    lb_wd13 = 8'd0;
    lb_we   = 1'b0;
    lb_wd14 = 8'd0;
    lb_we14 = 1'b0;
    if (w_busy && w_kind != 2'd3 && wj[3] == 1'b0 && vx_ok) begin
        case (w_kind)
            2'd0: begin
                lb_wd12 = pen != 4'd0 ? {w_col, pen} : 8'h00;
                lb_wd13 = pen != 4'd0 ? 8'd3 : 8'd1;
                lb_wd14 = pen != 4'd0 ? 8'd1 : 8'd0;
                lb_we   = 1'b1;
                lb_we14 = 1'b1;
            end
            2'd1: begin
                lb_wd13 = 8'd2;
                lb_wd14 = 8'd2;
                lb_we   = pen != 4'd0;
                lb_we14 = pen != 4'd0;
            end
            default: begin
                lb_wd13 = 8'd1;
                lb_wd14 = 8'd3;
                lb_we   = pen != 4'd0;
                lb_we14 = pen != 4'd0;
            end
        endcase
    end
    if (w_kind == 2'd3 && sb_wr) begin
        lb_wa   = {w_lbs, sb_pos};
        lb_wd12 = {w_col, sb_pen};
        lb_wd13 = 8'd0;
        lb_we   = !sb_hide;
        lb_wd14 = {5'd0, 1'b1, sb_l};
        lb_we14 = 1'b1;
    end
end

always_ff @(posedge clk) begin
    // the reader hands an entry over in R_C
    if (rd_take) begin
        wb_full  <= 1'b1;
        wb_kind  <= kind;
        wb_bytes <= {rd_b3, d2, d1, d0};
        wb_x     <= x0_e;
        wb_col   <= ent[19:16];
        wb_pri   <= ent[21:20];
        wb_fx    <= ent[22];
    end
    fw_v <= lb_we14 && st_ra == lb_wa;
    fw_d <= lb_wd14;
    sb_v <= 1'b0;
    if (!w_busy) begin
        if (wb_full) begin
            wb_full <= 1'b0;
            w_busy  <= 1'b1;
            wj      <= 4'd0;
            w_kind  <= wb_kind;
            w_bytes <= wb_bytes;
            w_x     <= wb_x;
            w_col   <= wb_col;
            w_pri   <= wb_pri;
            w_fx    <= wb_fx;
            w_lbs   <= l_lbs;
            w_flip  <= l_flip;
        end
    end else begin
        wj <= wj + 4'd1;
        if (w_kind == 2'd3) begin
            sb_v   <= wj[3] == 1'b0 && vx_ok && pen != 4'd0;
            sb_pen <= pen;
            sb_pos <= pos;
            if (wj == 4'd8) w_busy <= 1'b0;
        end else if (wj == 4'd7) w_busy <= 1'b0;
    end
    if (reset) begin
        wb_full <= 1'b0;
        w_busy  <= 1'b0;
        sb_v    <= 1'b0;
        fw_v    <= 1'b0;
    end
end

assign busy = rs != R_IDLE;

endmodule
