//============================================================================
//
//  wc90_draw.sv - Tecmo World Cup '90 board: line drawer (TehkanZ80 variants 9 / 10)
//  Copyright (C) 2026 Rodimus
//  Based on MAME wc90.cpp (Ernesto Corvi; BSD-3-Clause)
//  Based on MAME tecmo_spr.cpp (David Haywood; BSD-3-Clause)
//  Based on MAME wc90b.cpp (Ernesto Corvi; BSD-3-Clause)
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
//  Draws one scanned line from its draw list (wc90_scan) into composed-line slot lbs, entries in list order (bg, fg,
//  tx, sprites); a reader stage (tags, 4 data bytes, tag again) and a writer stage (8 pixels) overlap.
//  Pixel j of a row: wc90 4 bpp packed MSB first; bootleg planes 0-3, bit 7 - j, inverted per region (inv).
//  Composed line: block 12 = palette index [7:0], block 13 = [9:8], block 14 = composition state. Palette: sprites
//  0-255, tx 256-511, fg 512-767, bg 768-1023; bg opaque, fg / tx / sprites clear at pen 0 (wc90) or 15 (bootleg).
//  wc90 sprites {taken, L}: the first opaque pixel wins; hidden behind tx (priority 1), fg / tx (2), always (3).
//  Bootleg sprites {top, under, L}: the first opaque pixel of each class wins; an under pixel only where no sprite
//  landed, hidden by an opaque fg / tx.
//  A tag must match before and after its data read (wc90_fetch writes the empty tag first); a missing unit is
//  requested and its tag polled (re-asked every 1024 polls). Only vx 0-255 are written, at vx ^ {8{flip}}.
module wc90_draw
(
    input  logic        clk,
    input  logic        reset,

    input  logic        start,
    input  logic  [2:0] slot,
    input  logic  [1:0] lbs,
    input  logic        flip,
    input  logic        bl,              // bootleg board (variant 10)
    input  logic  [2:0] inv,             // bootleg inverted regions: [0] chars, [1] tiles, [2] sprites
    input  logic  [2:0] fb,
    input  logic  [2:0] ff,
    input  logic  [2:0] fx,
    input  logic  [7:0] nspr,
    output logic        busy,

    output logic [11:0] lr_a,
    input  logic  [7:0] lr_q9,
    input  logic  [7:0] lr_q10,

    output logic        dt_rd,
    output logic  [8:0] dt_a,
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
    output logic [15:0] d_req_u,

    output logic        stall           // a unit was missing (one clock per waiting clock)
);

localparam logic [3:0]
    R_IDLE = 4'd0, R_N = 4'd1, R_TA = 4'd2, R_D1 = 4'd3, R_D2 = 4'd4, R_D3 = 4'd5, R_C = 4'd6, R_W = 4'd7,
    R_MISS = 4'd8, R_P0 = 4'd9, R_END = 4'd10;

logic  [3:0] rs;
logic        rway;
logic  [1:0] tw;                         // way whose tag is read (tag scan), 2 = done
logic        tfound;
logic  [8:0] e, e_end;
logic [31:0] ent;
logic  [1:0] kind;                       // 0 bg, 1 fg, 2 tx, 3 sprite
logic [15:0] u;
logic  [7:0] d0, d1, d2, d3;
logic [10:0] poll;

// line constants
logic  [2:0] l_slot;
logic  [1:0] l_lbs;
logic        l_flip;
logic  [2:0] l_fb, l_ff, l_fx;

// list prefetch: entry ne is read into nent while the reader works on entry e
logic  [1:0] lst;
logic  [8:0] ne;
logic  [7:0] nb0, nb2;
logic [31:0] nent;
logic  [1:0] nkind;
logic        nv;
wire  [1:0] kind_n = ne < 9'd33 ? 2'd0 : ne < 9'd66 ? 2'd1 : ne < 9'd99 ? 2'd2 : 2'd3;

function automatic logic [15:0] unit_of(input logic [1:0] kd, input logic [13:0] lu);
    case (kd)
        2'd2:    unit_of = {2'd0, lu};                     // tx (chars)
        2'd3:    unit_of = 16'h4800 + {2'd0, lu};          // sprites
        default: unit_of = 16'h0800 + {2'd0, lu};          // bg / fg (bg: lu bit 13 set)
    endcase
endfunction

// sprite header (list entry [31] = 1): colour / priority / flip of the segments after it
logic  [3:0] h_col;
logic  [1:0] h_pri;
logic        h_fx;
wire         nhdr = !l_bl && nkind == 2'd3 && nent[31];
logic        l_bl;

wire  [7:0] set;
wc90_set u_hash(.bl(bl), .u(u), .set(set));
wire  [7:0] vtag   = u[15:8];
wire  [2:0] prow   = ent[16:14];

logic        w_busy;
logic  [3:0] wj;
logic  [1:0] w_kind;
logic [31:0] w_bytes;
logic  [9:0] w_x;
logic  [3:0] w_col;
logic  [1:0] w_pri;
logic        w_top;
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
logic        wb_top;
logic        wb_fx;

wire  [9:0] x0_e = kind == 2'd3 ? {1'b0, l_bl ? ent[31:23] : ent[25:17]} - 10'd8 :
                   kind == 2'd0 ? {e[6:0], 3'd0} - {7'd0, l_fb} :
                   kind == 2'd1 ? {e[6:0] - 7'd33, 3'd0} - {7'd0, l_ff} :
                                  {e[6:0] - 7'd66, 3'd0} - {7'd0, l_fx};

// hand-over to the writer: R_C (first clock after the last data byte and the closing tag read) or R_W (waiting
// for the writer, tag read again every clock)
wire        rd_take = (rs == R_C || rs == R_W) && dt_q == vtag && !wb_full;
wire  [7:0] rd_b3   = rs == R_C ? dd_q : d3;
wire        nxt_ok  = e + 9'd1 != e_end && nv && !nhdr; // entry e + 1 already prefetched (and not a header)
wire        consume = (rs == R_N && e != e_end && nv) || (rd_take && nxt_ok);
wire        way_now = tfound ? rway : 1'b1;

always_comb begin
    lr_a        = {l_slot, ne[7:0], lst == 2'd1};
    dt_rd       = 1'b0;
    dt_a        = {set, rway};
    dd_rd       = 1'b0;
    dd_a        = {set, rway, prow, 2'd0};
    d_req_valid = 1'b0;
    d_req_u     = u;
    case (rs)
        R_TA: begin
            dt_rd = !tw[1];
            dt_a  = {set, tw[0]};
            // tag decision clock: the first data byte of the hit way is read in the same clock
            if (tw[1] && (tfound || dt_q == vtag)) begin
                dd_rd = 1'b1;
                dd_a  = {set, way_now, prow, 2'd0};
            end
        end
        R_P0: begin dt_rd = !tw[1]; dt_a = {set, tw[0]}; end
        R_D1: begin dd_rd = 1'b1; dd_a = {set, rway, prow, 2'd1}; end
        R_D2: begin dd_rd = 1'b1; dd_a = {set, rway, prow, 2'd2}; end
        // last data byte and the closing tag read in one clock (the tag read is not before any data read)
        R_D3: begin dd_rd = 1'b1; dd_a = {set, rway, prow, 2'd3}; dt_rd = 1'b1; end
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
                l_bl   <= bl;
                l_lbs  <= lbs;
                l_flip <= flip;
                l_fb   <= fb;
                l_ff   <= ff;
                l_fx   <= fx;
                e      <= 9'd0;
                e_end  <= 9'd99 + {1'b0, nspr};
                rs     <= R_N;
            end
        R_N:
            if (e == e_end) rs <= R_END;
            else if (nv && nhdr) begin
                h_col <= nent[3:0];
                h_pri <= nent[5:4];
                h_fx  <= nent[6];
                e     <= e + 9'd1;
            end else if (nv) begin
                ent    <= nent;
                kind   <= nkind;
                u      <= unit_of(nkind, nent[13:0]);
                tw     <= 2'd0;
                tfound <= 1'b0;
                rs     <= R_TA;
            end
        // the 2 ways' tags, way tw presented, way tw - 1 compared (the hit way's tag is read again after the data)
        R_TA: begin
            tw <= tw + 2'd1;
            if (tw == 2'd1 && dt_q == vtag) begin
                tfound <= 1'b1;
                rway   <= 1'b0;
            end
            if (tw == 2'd2) begin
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
                    u      <= unit_of(nkind, nent[13:0]);
                    tw     <= 2'd0;
                    tfound <= 1'b0;
                    rs     <= R_TA;
                end else rs <= R_N;
            end
        end
        R_MISS:
            if (d_req_ready) begin
                poll   <= 11'd0;
                tw     <= 2'd0;
                tfound <= 1'b0;
                rs     <= R_P0;
            end
        // polling: both tags again until one is the unit's (then the full read again), re-asked every 1024 scans
        R_P0: begin
            tw <= tw + 2'd1;
            if (tw == 2'd2) begin
                tw <= 2'd0;
                if (tfound || dt_q == vtag) begin
                    tfound <= 1'b0;
                    rs     <= R_TA;
                end else if (poll[10]) rs <= R_MISS;
                else poll <= poll + 11'd1;
            end else if (tw == 2'd1 && dt_q == vtag) tfound <= 1'b1;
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

// w_bytes = {byte 3, byte 2, byte 1, byte 0} of the pixel row
function automatic logic [3:0] nib(input logic [31:0] b, input logic [2:0] j);
    nib = b[{j[2:1], ~j[0], 2'b00} +: 4];
endfunction

// bootleg: w_bytes = {plane 3, plane 2, plane 1, plane 0}
function automatic logic [3:0] planar(input logic [31:0] b, input logic [2:0] j);
    planar = {b[{2'd0, ~j}], b[{2'd1, ~j}], b[{2'd2, ~j}], b[{2'd3, ~j}]};
endfunction

wire  [2:0] wj3   = wj[2:0];
wire  [2:0] pj    = (w_kind == 2'd3 && w_fx) ? ~wj3 : wj3;
wire        w_inv = w_kind == 2'd3 ? inv[2] : w_kind == 2'd2 ? inv[0] : inv[1];
wire  [3:0] pen   = l_bl ? planar(w_bytes, pj) ^ {4{w_inv}} : nib(w_bytes, pj);
wire        clear = pen == {4{l_bl}};
wire  [9:0] vx    = w_x + {6'd0, wj};
wire        vx_ok = !vx[9] && !vx[8];
wire  [7:0] pos   = vx[7:0] ^ {8{w_flip}};

// stage B state (forwarded when the clock's write is at the same position)
logic       fw_v;
logic [7:0] fw_d;
wire  [7:0] sb_state = fw_v ? fw_d : st_q;
wire  [1:0] sb_l     = sb_state[1:0];
wire        sb_under = sb_state[2];        // wc90: taken
wire        sb_topt  = sb_state[3];
wire        sb_wr    = l_bl ? sb_v && (w_top ? !sb_topt : !sb_topt && !sb_under) : sb_v && !sb_under;
wire        sb_hide  = l_bl ? !w_top && sb_l[1] :
                       (w_pri == 2'd1 && sb_l == 2'd3) || (w_pri == 2'd2 && sb_l[1]) || w_pri == 2'd3;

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
            2'd0: begin                                    // bg: opaque
                lb_wd13 = 8'd3;
                lb_wd14 = 8'd1;
                lb_we   = 1'b1;
                lb_we14 = 1'b1;
            end
            2'd1: begin
                lb_wd13 = 8'd2;
                lb_wd14 = 8'd2;
                lb_we   = !clear;
                lb_we14 = !clear;
            end
            default: begin
                lb_wd13 = 8'd1;
                lb_wd14 = 8'd3;
                lb_we   = !clear;
                lb_we14 = !clear;
            end
        endcase
    end
    if (w_kind == 2'd3 && sb_wr) begin
        lb_wa   = {w_lbs, sb_pos};
        lb_wd12 = {w_col, sb_pen};
        lb_wd13 = 8'd0;
        lb_we   = !sb_hide;
        lb_wd14 = l_bl ? {4'd0, sb_topt | w_top, sb_under | !w_top, sb_l} : {5'd0, 1'b1, sb_l};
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
        wb_col   <= kind == 2'd3 && !l_bl ? h_col : ent[20:17];
        wb_pri   <= h_pri;
        wb_top   <= ent[21];
        wb_fx    <= l_bl ? ent[22] : h_fx;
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
            w_top   <= wb_top;
            w_fx    <= wb_fx;
            w_lbs   <= l_lbs;
            w_flip  <= l_flip;
        end
    end else begin
        wj <= wj + 4'd1;
        if (w_kind == 2'd3) begin
            sb_v   <= wj[3] == 1'b0 && vx_ok && !clear;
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
