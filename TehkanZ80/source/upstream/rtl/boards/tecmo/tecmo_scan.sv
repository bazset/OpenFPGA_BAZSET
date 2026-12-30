//============================================================================
//
//  tecmo_scan.sv - Tecmo board line scanner (TehkanZ80 variant 6)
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
//  Scans one line (v-space line vl: the picture before the flip mirror, see tecmo_video) several lines before it is
//  drawn: reads the video / sprite RAM, writes the line's draw list (one 32-bit entry per 8-pixel segment) into list
//  slot `slot` and asks the fill engine for every graphics row that is not in the cache yet (all 4 ways of its set
//  looked up).
//  List slot = 256 entries: 0-32 bg, 33-65 fg, 66-97 tx, 98-255 sprites (in drawing order: sprite 255 first). Entry
//  bytes 0 / 1 in RAM pool block 9, bytes 2 / 3 in block 10, address {slot, entry, byte[0]}.
//    tile:   [14:0] row (ra) within the layer's region, [15] half (4-byte half of the 8-byte row), [19:16] colour
//    sprite: same, plus [21:20] priority, [22] flip X, [31:23] x + 8 (0-263)
//  bg / fg: 16 x 16 tiles (4 8 x 8 quarters of 32 bytes: TL, TR, BL, BR), 32 x 16 map, code at map index, attribute at
//  index + 0x200 (rygar / silkworm: code + 256 * attr[2:0], colour attr[7:4]; gemini: code + 16 * attr[6:4], colour
//  attr[3:0]; rygar's 128K regions hold 1024 tiles, so code bit 10 is dropped). Map x of v-space pixel vx = vx +
//  scroll x + (game flip ? 208 : 48), map y = vl + scroll y.
//  tx: 8 x 8 tiles, 32 x 32 map, code + 256 * attr[1:0], colour attr[7:4], attribute at index + 0x400, no scroll.
//  Sprites: 256 x 8 bytes {bank / flip / enable, code, size, flags, y, x}; size 8 << size[1:0]; code = byte 1 +
//  (rygar: 16 * (bank & 0xf0), others: 32 * (bank & 0xf8)) with the low 2 x size bits cleared; the 8 x 8 tile of
//  column cx, row cy = code + {cy2, cx2, cy1, cx1, cy0, cx0}; y = byte 4 - 256 * flags[5], x = byte 5 - 256 * flags[4].
//  A line keeps at most 158 sprite segments (8 pixels each); more are dropped (#unverified hardware limit).

module tecmo_scan
(
    input  logic        clk,
    input  logic        reset,

    input  logic        start,
    input  logic  [2:0] slot,
    input  logic  [7:0] vl,
    input  logic        gflip,
    input  logic  [1:0] vt,            // 0 rygar, 1 silkworm, 2 gemini
    input  logic  [8:0] fg_sx,
    input  logic  [7:0] fg_sy,
    input  logic  [8:0] bg_sx,
    input  logic  [7:0] bg_sy,
    input  logic [16:0] ra_tx,         // region bases (ra)
    input  logic [16:0] ra_fg,
    input  logic [16:0] ra_bg,
    input  logic [16:0] ra_spr,
    output logic        busy,
    output logic  [2:0] fb,            // first bg / fg segment starts fb / ff pixels left of vx 0
    output logic  [2:0] ff,
    output logic  [7:0] nspr,          // sprite entries written

    output logic [10:0] tx_a,
    input  logic  [7:0] tx_q,
    output logic  [9:0] fg_a,
    input  logic  [7:0] fg_q,
    output logic  [9:0] bg_a,
    input  logic  [7:0] bg_q,
    output logic [10:0] spr_a,
    input  logic  [7:0] spr_q,
    output logic        tx_rd,         // the clock's tx / fg + bg / sprite read is used
    output logic        tile_rd,
    output logic        spr_rd,

    output logic        st_rd,
    output logic [10:0] st_a,
    input  logic  [7:0] st_q,

    output logic [11:0] lw_a,
    output logic  [7:0] lw_d9,
    output logic  [7:0] lw_d10,
    output logic        lw_we,

    output logic        req_valid,
    input  logic        req_ready,
    output logic [16:0] req_ra,
    input  logic        chk_hit
);

localparam logic [4:0]
    S_IDLE = 5'd0,  S_TA  = 5'd1,  S_TB  = 5'd2,  S_TC  = 5'd3,  S_TBG = 5'd4,  S_TFG = 5'd5,  S_XA  = 5'd6,
    S_XB   = 5'd7,  S_XC  = 5'd8,  S_SA  = 5'd9,  S_SB  = 5'd10, S_SC  = 5'd11, S_SD  = 5'd12, S_SE  = 5'd13,
    S_SF   = 5'd14, S_SG  = 5'd15, S_SS  = 5'd16, S_SN  = 5'd17, S_EM0 = 5'd18, S_EM1 = 5'd19, S_EM2 = 5'd20,
    S_DONE = 5'd21, S_XE  = 5'd22, S_EM3 = 5'd23, S_EM4 = 5'd24, S_EM5 = 5'd25;

logic  [4:0] st, ret;
logic  [5:0] k;
logic  [7:0] n;

// per line
logic  [7:0] l_vl;
logic  [5:0] fcol0, bcol0;
logic  [7:0] fcy, bcy;

// tile job
logic  [7:0] fcode, bcode, fattr, battr;

// sprite job
logic  [7:0] s_b0, s_b3, s_b4, s_b2, s_b1;
logic  [9:0] s_d;
logic  [3:0] sc, sn;
logic [12:0] s_codeq;

// emit job
logic [31:0] em_e;
logic [16:0] em_ra;
logic  [7:0] em_i;

//--------------------------------------------------------------------------- per-line set-up

wire  [8:0] off   = gflip ? 9'd208 : 9'd48;
wire  [8:0] fm0   = off + fg_sx;
wire  [8:0] bm0   = off + bg_sx;

//--------------------------------------------------------------------------- tiles

wire  [5:0] fcx   = fcol0 + k;
wire  [5:0] bcx   = bcol0 + k;
wire  [8:0] fidx  = {fcy[7:4], fcx[5:1]};
wire  [8:0] bidx  = {bcy[7:4], bcx[5:1]};

function automatic logic [10:0] code16(input logic [7:0] c, input logic [7:0] a, input logic [1:0] t);
    case (t)
        2'd2:    code16 = {a[6:4], c};
        2'd1:    code16 = {a[2:0], c};
        default: code16 = {1'b0, a[1:0], c};
    endcase
endfunction

wire [10:0] fc11  = code16(fcode, fattr, vt);
wire [10:0] bc11  = code16(bcode, battr, vt);
wire  [3:0] fcolr = vt == 2'd2 ? fattr[3:0] : fattr[7:4];
wire  [3:0] bcolr = vt == 2'd2 ? battr[3:0] : battr[7:4];
wire [14:0] f_ra  = {fc11, fcy[3], fcx[0], fcy[2:1]};
wire [14:0] b_ra  = {bc11, bcy[3], bcx[0], bcy[2:1]};
wire [31:0] f_ent = {12'd0, fcolr, fcy[0], f_ra};
wire [31:0] b_ent = {12'd0, bcolr, bcy[0], b_ra};

// tx
wire  [9:0] xidx  = {l_vl[7:3], k[4:0]};
wire [14:0] x_ra  = {1'b0, fattr[1:0], fcode, l_vl[2:1]};
wire [31:0] x_ent = {12'd0, fattr[7:4], l_vl[0], x_ra};

//--------------------------------------------------------------------------- sprites

wire  [1:0] s_sz   = s_b2[1:0];
wire  [9:0] s_ypos = {2'b00, s_b4} - {1'b0, s_b3[5], 8'd0};
wire  [9:0] s_dd   = {2'b00, l_vl} - s_ypos;
wire  [9:0] s_h    = 10'd8 << s_sz;
wire        s_vis  = !s_dd[9] && s_dd < s_h;
wire  [3:0] s_n    = 4'd1 << s_sz;
// code with the low 2 x size bits cleared
wire [12:0] s_code0 = vt == 2'd0 ? {1'b0, s_b0[7:4], s_b1} : {s_b0[7:3], s_b1};
wire  [5:0] s_lowm  = 6'b111111 << {s_sz, 1'b0};
wire [12:0] s_code  = {s_code0[12:6], s_code0[5:0] & s_lowm};
// segment sc: tile column / row inside the sprite
wire  [5:0] s_r     = s_b0[1] ? (s_h[5:0] - 6'd1 - s_d[5:0]) : s_d[5:0];
wire  [2:0] s_tc    = s_b0[0] ? (sn[2:0] - 3'd1 - sc[2:0]) : sc[2:0];
wire  [2:0] s_tr    = s_r[5:3];
wire  [5:0] s_mort  = {s_tr[2], s_tc[2], s_tr[1], s_tc[1], s_tr[0], s_tc[0]};
wire [12:0] s_tile  = s_codeq | {7'd0, s_mort};
wire [14:0] s_ra    = {s_tile, s_r[2:1]};
wire  [9:0] s_xpos  = {2'b00, s_b1} - {1'b0, s_b3[4], 8'd0};       // s_b1 holds byte 5 (x) by S_SS
wire  [9:0] s_x     = s_xpos + {3'd0, sc[2:0], 3'd0};
wire  [9:0] s_x8    = s_x + 10'd8;
wire        s_xvis  = !s_x8[9] && s_x8 != 10'd0 && s_x8 < 10'd264;
wire [31:0] s_ent   = {s_x8[8:0], s_b0[0], s_b3[7:6], s_b3[3:0], s_r[0], s_ra};

//--------------------------------------------------------------------------- emit: list write + cache lookup

wire  [8:0] em_set = em_ra[8:0] ^ {em_ra[16:9], 1'b0};
wire        em_tq  = st_q == em_ra[16:9];
logic       em_h;                              // a way read so far holds the row
logic [1:0] em_w;                              // way read in this clock (S_EM0-3)
wire        em_hit = em_h || em_tq;            // S_EM4: ways 0-2 or way 3

assign req_ra = em_ra;

always_comb begin
    tx_a      = {1'b0, xidx};
    fg_a      = {1'b0, fidx};
    bg_a      = {1'b0, bidx};
    spr_a     = {n, 3'd0};
    st_rd     = 1'b0;
    st_a      = {em_set, em_w};
    lw_a      = {slot, em_i, 1'b0};
    lw_d9     = em_e[7:0];
    lw_d10    = em_e[23:16];
    lw_we     = 1'b0;
    req_valid = 1'b0;
    case (st)
        S_TB: begin
            fg_a = {1'b1, fidx};
            bg_a = {1'b1, bidx};
        end
        S_XB: tx_a = {1'b1, xidx};
        S_SB: spr_a = {n, 3'd4};
        S_SC: spr_a = {n, 3'd3};
        S_SD: spr_a = {n, 3'd2};
        S_SE: spr_a = {n, 3'd1};
        S_SF: spr_a = {n, 3'd5};
        S_EM0: begin
            lw_we = 1'b1;
            st_rd = 1'b1;
        end
        S_EM1: begin
            lw_a      = {slot, em_i, 1'b1};
            lw_d9     = em_e[15:8];
            lw_d10    = em_e[31:24];
            lw_we     = 1'b1;
            st_rd     = 1'b1;
        end
        S_EM2, S_EM3: st_rd = 1'b1;
        S_EM4: req_valid = !em_hit && !chk_hit;
        S_EM5: req_valid = 1'b1;
        default: ;
    endcase
end

assign busy    = st != S_IDLE;
assign tx_rd   = st == S_XA || st == S_XB;
assign tile_rd = st == S_TA || st == S_TB;
assign spr_rd  = st == S_SA || st == S_SB || st == S_SC || st == S_SD || st == S_SE || st == S_SF;

always_ff @(posedge clk) begin
    case (st)
        S_IDLE:
            if (start) begin
                l_vl  <= vl;
                fcy   <= vl + fg_sy;
                bcy   <= vl + bg_sy;
                fcol0 <= fm0[8:3];
                bcol0 <= bm0[8:3];
                ff    <= fm0[2:0];
                fb    <= bm0[2:0];
                nspr  <= 8'd0;
                k     <= 6'd0;
                st    <= S_TA;
            end

        // bg / fg segment k (both maps read together)
        S_TA: st <= S_TB;
        S_TB: begin
            fcode <= fg_q;
            bcode <= bg_q;
            st    <= S_TC;
        end
        S_TC: begin
            fattr <= fg_q;
            battr <= bg_q;
            st    <= S_TBG;
        end
        S_TBG: begin
            em_e  <= b_ent;
            em_ra <= ra_bg + {2'd0, b_ra};
            em_i  <= {2'd0, k};
            ret   <= S_TFG;
            st    <= S_EM0;
        end
        S_TFG: begin
            em_e  <= f_ent;
            em_ra <= ra_fg + {2'd0, f_ra};
            em_i  <= 8'd33 + {2'd0, k};
            k     <= k + 6'd1;
            ret   <= k == 6'd32 ? S_XA : S_TA;
            if (k == 6'd32) k <= 6'd0;
            st    <= S_EM0;
        end

        // tx column k
        S_XA: st <= S_XB;
        S_XB: begin
            fcode <= tx_q;
            st    <= S_XC;
        end
        S_XC: begin
            fattr <= tx_q;
            st    <= S_XE;
        end
        S_XE: begin
            em_e  <= x_ent;
            em_ra <= ra_tx + {2'd0, x_ra};
            em_i  <= 8'd66 + {2'd0, k};
            k     <= k + 6'd1;
            ret   <= k == 6'd31 ? S_SA : S_XA;
            n     <= 8'd255;
            st    <= S_EM0;
        end

        // sprites 255 -> 0
        S_SA: st <= S_SB;
        S_SB: begin
            s_b0 <= spr_q;
            st   <= spr_q[2] ? S_SC : S_SN;
        end
        S_SC: begin s_b4 <= spr_q; st <= S_SD; end
        S_SD: begin s_b3 <= spr_q; st <= S_SE; end
        S_SE: begin s_b2 <= spr_q; st <= S_SF; end
        S_SF: begin
            s_d  <= s_dd;
            s_b1 <= spr_q;                                   // code (byte 1)
            st   <= s_vis ? S_SG : S_SN;
        end
        S_SG: begin
            s_codeq <= s_code;
            s_b1    <= spr_q;                                // x (byte 5) from here on
            sc      <= 4'd0;
            sn      <= s_n;
            st      <= S_SS;
        end
        S_SS:
            if (sc == sn || nspr == 8'd158) st <= S_SN;
            else begin
                sc <= sc + 4'd1;
                if (s_xvis) begin
                    em_e  <= s_ent;
                    em_ra <= ra_spr + {2'd0, s_ra};
                    em_i  <= 8'd98 + nspr;
                    nspr  <= nspr + 8'd1;
                    ret   <= S_SS;
                    st    <= S_EM0;
                end
            end
        S_SN:
            if (n == 8'd0) st <= S_DONE;
            else begin
                n  <= n - 8'd1;
                st <= S_SA;
            end

        // tags of ways 0-3 read in S_EM0-3 (em_w), each compared in the next clock
        S_EM0: begin
            em_h <= 1'b0;
            em_w <= 2'd1;
            st   <= S_EM1;
        end
        S_EM1: begin em_h <= em_tq; em_w <= 2'd2; st <= S_EM2; end
        S_EM2: begin em_h <= em_h || em_tq; em_w <= 2'd3; st <= S_EM3; end
        S_EM3: begin em_h <= em_h || em_tq; em_w <= 2'd0; st <= S_EM4; end
        S_EM4: st <= (!em_hit && !chk_hit && !req_ready) ? S_EM5 : ret;
        S_EM5: if (req_ready) st <= ret;

        default: st <= S_IDLE;
    endcase
    if (reset) begin
        st   <= S_IDLE;
        n    <= 8'd255;
        em_w <= 2'd0;
    end
end

endmodule
