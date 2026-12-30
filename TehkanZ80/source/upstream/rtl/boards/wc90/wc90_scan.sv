//============================================================================
//
//  wc90_scan.sv - Tecmo World Cup '90 board: line scanner (TehkanZ80 variants 9 / 10)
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
//  Scans one line (v-space line vl: the picture before the CRT flip mirror, see wc90_video) several lines before it
//  is drawn: reads the video / sprite RAM, writes the line's draw list (one 32-bit entry per 8-pixel segment) into
//  list slot `slot` and asks the fill engine for every graphics unit not in the cache yet (both ways looked up).
//  List slot = 256 entries: 0-32 bg, 33-65 fg, 66-98 tx, 99-255 sprites. Entry bytes 0 / 1 in RAM pool block 9,
//  bytes 2 / 3 in block 10, address {slot, entry, byte[0]}.
//    tile:            [13:0] unit within the layers 0x0800 + (fg / bg) or chars, [16:14] pixel row, [20:17] colour
//    wc90 sprites (127 first):
//      header:        [31] = 1, [3:0] colour, [5:4] priority, [6] flip X: one before the segments of each sprite
//      segment:       [31] = 0, [13:0] tile code, [16:14] pixel row, [25:17] x + 8 (0-263)
//      (a segment cannot hold its sprite's priority, colour and flip as well: 14 + 3 + 9 + 4 + 2 + 1 = 33 bits)
//    bootleg sprites (0 first): [13:0] {code, q}, [16:14] row, [20:17] colour, [21] on top (drawn over the tiles),
//      [22] flip X, [31:23] x + 8 (0-263)
//  bg / fg: 16 x 16 tiles, 64 x 32 map (1024 x 512), attribute at map index, code at index + 0x800: code = code byte +
//  256 * {attr[3], attr[1:0]} (twcup90t: attr[2:0]), colour attr[7:4]; bg codes + 0x800 (wc90: tiles3_4; bootleg:
//  the tile region's upper half). Unit {code, q}: q = {y half, x half}
//  (wc90's packed layout), {x half, y half} (bootleg's planar layout). tx: 8 x 8 tiles, 64 x 32 map (512 x 256), code
//  byte + 256 * attr[2:0], colour attr[7:4]. Map pixel of v-space pixel vx = (vx + scroll x, vl + scroll y), wrapped
//  to the map size.
//  Sprites: 128 x 16 bytes, bytes {0: priority [7:4], enable [2], flip Y [1], flip X [0]; 2 / 3: code; 4: colour [7:4],
//  y size [3:2], x size [1:0]; 6: y; 7: y bit 8 [0]; 8: x; 9: x bits 9-8 [1:0]}; size 8 << size; y = ((byte 6 + y
//  offset) & 0xff) - 256 * byte 7[0] (pac90: y offset 16), x = byte 8 + 256 * byte 9[1:0], - 1024 when >= 0x300; the 8 x 8
//  tile of column cx, row cy = code + {cy2, cx2, cy1, cx1, cy0, cx0}, 14 bits (16384 tiles). Priority >= 3 is never
//  drawn but its pixels still take their positions, so those sprites stay in the list.
//  pac90 loads 4096 sprite tiles: tiles above are left out (transparent pixels take nothing).
//  Bootleg sprites, wc90b: 256 x 8 bytes {code low / flips, y, x, flags, colour}; code = 64 * flags[5:0] + byte 0 >> 2,
//  flip X / Y = byte 0 bits 0 / 1, x = byte 2 - (flags[6] ? 0 : 256), y = 240 - byte 1, on top when flags[7].
//  eurogael: entries 1-127 of 4 bytes {code low, y, x, flags} (entry 0 is not a sprite), colour byte at + 0x200;
//  code = 256 * flags[3:0] + byte 0, flip X / Y = flags 6 / 7, x = byte 2 - (flags[5] ? 0 : 256), on top when
//  !flags[4], colour = 8 + colour byte [2:0] (#unverified decode).
//  A line keeps at most 157 sprite entries (headers + segments); more are dropped (#unverified hardware limit).

module wc90_scan
(
    input  logic        clk,
    input  logic        reset,

    input  logic        start,
    input  logic  [2:0] slot,
    input  logic  [7:0] vl,
    input  logic        bl,            // bootleg board (variant 10)
    input  logic        eg,            // bootleg: eurogael sprite format
    input  logic        trk,           // twcup90t tile code
    input  logic        pac,           // pac90: sprite y offset 16, 4096 sprite tiles
    input  logic  [9:0] fg_sx,
    input  logic  [8:0] fg_sy,
    input  logic  [9:0] bg_sx,
    input  logic  [8:0] bg_sy,
    input  logic  [8:0] tx_sx,
    input  logic  [7:0] tx_sy,
    output logic        busy,
    output logic  [2:0] fb,            // first bg / fg / tx segment starts fb / ff / fx pixels left of vx 0
    output logic  [2:0] ff,
    output logic  [2:0] fx,
    output logic  [7:0] nspr,          // sprite entries written

    output logic [11:0] tx_a,          // map addresses (blocks 6 / 7 / 8 port B): code at + 0x800, attribute
    input  logic  [7:0] tx_q,
    output logic [11:0] fg_a,
    output logic [11:0] bg_a,
    input  logic  [7:0] fg_q,
    input  logic  [7:0] bg_q,
    output logic [10:0] spr_a,
    input  logic  [7:0] spr_q,
    output logic        tx_rd,         // the clock's tx / fg + bg / sprite read is used
    output logic        tile_rd,
    output logic        spr_rd,

    output logic        st_rd,
    output logic  [8:0] st_a,
    input  logic  [7:0] st_q,

    output logic [11:0] lw_a,
    output logic  [7:0] lw_d9,
    output logic  [7:0] lw_d10,
    output logic        lw_we,

    output logic        req_valid,
    input  logic        req_ready,
    output logic [15:0] req_u,
    input  logic        chk_hit
);

localparam logic [4:0]
    S_IDLE = 5'd0,  S_TA  = 5'd1,  S_TB  = 5'd2,  S_TC  = 5'd3,  S_TBG = 5'd4,  S_TFG = 5'd5,  S_XA  = 5'd6,
    S_XB   = 5'd7,  S_XC  = 5'd8,  S_XE  = 5'd9,  S_SA  = 5'd10, S_SB  = 5'd11, S_SC  = 5'd12, S_SD  = 5'd13,
    S_SE   = 5'd14, S_SF  = 5'd15, S_SG  = 5'd16, S_SH  = 5'd17, S_SI  = 5'd18, S_SS  = 5'd19, S_SN  = 5'd20,
    S_EM0  = 5'd21, S_EM1 = 5'd22, S_EM2 = 5'd23, S_EM3 = 5'd24, S_DONE = 5'd25,
    // bootleg sprites
    B_SA   = 5'd26, B_SB  = 5'd27, B_SC  = 5'd28, B_SD  = 5'd29, B_SE  = 5'd30, B_SF  = 5'd31;
// B_SS / B_SN (bootleg segment / next) share S_SS / S_SN's codes through `bl`

logic  [4:0] st, ret;
logic  [5:0] k;
logic  [7:0] n;

// per line
logic  [6:0] fcol0, bcol0;
logic  [5:0] xcol0;
logic  [8:0] fcy, bcy;
logic  [7:0] xcy;
logic  [7:0] l_vl;
logic        l_trk, l_pac, l_bl, l_eg;

// tile job
logic  [7:0] fcode, bcode, fattr, battr;

// sprite job: bytes 0, 4, 6, 7, 2, 3, 8, 9
logic  [7:0] s_b0, s_b4, s_b6, s_b2, s_b3, s_b8;
logic  [1:0] s_b9;
logic  [5:0] s_d;                      // line within the sprite (0-63)
logic  [3:0] sc;                       // column being emitted
logic        s_hdr;                    // header written for this sprite
// bootleg sprite job
logic  [7:0] t_b0, t_b1, t_b2, t_b3, t_b4;
logic  [4:0] t_d;
logic        tsc;

// emit job
logic [31:0] em_e;
logic [15:0] em_u;
logic  [7:0] em_i;
logic        em_lk;                    // the entry needs a cache lookup (not a header)

//--------------------------------------------------------------------------- tiles

wire  [6:0] fcx  = fcol0 + {1'b0, k};
wire  [6:0] bcx  = bcol0 + {1'b0, k};
wire  [5:0] xcx  = xcol0 + k;

function automatic logic [10:0] tcode(input logic [7:0] c, input logic [7:0] a, input logic t);
    tcode = t ? {a[2:0], c} : {a[3], a[1:0], c};    // twcup90t: attr & 7; else (attr & 3) + ((attr >> 1) & 4)
endfunction

wire [10:0] fc11 = tcode(fcode, fattr, l_trk);
wire [10:0] bc11 = tcode(bcode, battr, l_trk);
wire  [1:0] f_q  = l_bl ? {fcx[0], fcy[3]} : {fcy[3], fcx[0]};
wire  [1:0] b_q  = l_bl ? {bcx[0], bcy[3]} : {bcy[3], bcx[0]};
wire [13:0] f_u  = {1'b0, fc11, f_q};
wire [13:0] b_u  = {1'b1, bc11, b_q};                 // bg: code + 0x800
wire [31:0] f_ent = {11'd0, fattr[7:4], fcy[2:0], f_u};
wire [31:0] b_ent = {11'd0, battr[7:4], bcy[2:0], b_u};

wire [10:0] x_code = {fattr[2:0], fcode};
wire [31:0] x_ent  = {11'd0, fattr[7:4], xcy[2:0], 3'd0, x_code};

//--------------------------------------------------------------------------- sprites

// S_SE: byte 7 is on spr_q, bytes 0 / 4 / 6 are taken
wire  [7:0] q_yo   = s_b6 + (l_pac ? 8'd16 : 8'd0);
wire  [9:0] q_dd   = {2'b00, l_vl} - ({2'b00, q_yo} - {1'b0, spr_q[0], 8'd0});
wire  [1:0] q_ysz  = s_b4[3:2];
wire        q_vis  = q_dd[9:6] == 4'd0 && {1'b0, q_dd[5:0]} < (7'd8 << q_ysz);    // 0 <= line < 8 << y size
wire  [1:0] s_xsz  = s_b4[1:0];
wire  [1:0] s_ysz  = s_b4[3:2];
wire  [3:0] s_nx   = 4'd1 << s_xsz;
wire  [5:0] s_hm1  = (6'd8 << s_ysz) - 6'd1;           // height - 1 (7, 15, 31, 63)
wire        s_fx   = s_b0[0];
wire        s_fy   = s_b0[1];
wire  [5:0] s_r    = s_fy ? s_hm1 - s_d : s_d;           // row inside the sprite
wire  [2:0] s_tc   = s_fx ? s_nx[2:0] - 3'd1 - sc[2:0] : sc[2:0];   // tile column of the segment at column sc
wire  [2:0] s_tr   = s_r[5:3];
wire  [5:0] s_mort = {s_tr[2], s_tc[2], s_tr[1], s_tc[1], s_tr[0], s_tc[0]};
wire [15:0] s_tile = {s_b3, s_b2} + {10'd0, s_mort};
wire  [9:0] s_xraw = {s_b9, s_b8};
wire [10:0] s_xpos = s_xraw >= 10'h300 ? {1'b1, s_xraw} - 11'd1024 : {1'b0, s_xraw};   // signed
wire [10:0] s_x8   = s_xpos + {4'd0, sc[2:0], 3'd0} + 11'd8;
wire        s_xvis = !s_x8[10] && s_x8 != 11'd0 && s_x8 < 11'd264;
wire        s_tok  = !l_pac || s_tile[13:12] == 2'd0;    // pac90: 4096 tiles loaded
wire [31:0] s_seg  = {6'd0, s_x8[8:0], s_r[2:0], s_tile[13:0]};
wire  [1:0] s_pri  = s_b0[7:6] != 2'd0 ? 2'd3 : s_b0[5:4];   // byte 0 >> 4; 3 and above: never drawn
wire [31:0] s_head = {1'b1, 24'd0, s_b0[0], s_pri, s_b4[7:4]};

//--------------------------------------------------------------------------- bootleg sprites

wire  [7:0] t_cnt  = l_eg ? 8'd127 : 8'd255;               // last sprite index
// wc90b: byte n*8 + b; eurogael: byte n*4 + b, colour at 0x200 + n*4
function automatic logic [10:0] sad(input logic e, input logic [7:0] i, input logic [2:0] b);
    sad = e ? (b == 3'd4 ? {2'b01, i[6:0], 2'b00} : {2'b00, i[6:0], b[1:0]}) : {i, b};
endfunction

wire [11:0] t_code = l_eg ? {t_b3[3:0], t_b0} : {t_b3[5:0], t_b0[7:2]};
wire        t_fx   = l_eg ? t_b3[6] : t_b0[0];
wire        t_fy   = l_eg ? t_b3[7] : t_b0[1];
wire        t_hix  = l_eg ? t_b3[5] : t_b3[6];
wire        t_top  = l_eg ? !t_b3[4] : t_b3[7];
wire  [3:0] t_col  = l_eg ? {1'b1, t_b4[2:0]} : t_b4[7:4];
// line within the sprite: vl - (240 - y) = vl + y - 240
wire  [9:0] tq_dd  = {2'b00, l_vl} + {2'b00, spr_q} - 10'd240;    // B_SB: from the y byte being read
wire        tq_vis = tq_dd[9:4] == 6'd0;
wire  [9:0] t_dd   = {2'b00, l_vl} + {2'b00, t_b1} - 10'd240;
wire  [3:0] t_r    = t_fy ? ~t_d[3:0] : t_d[3:0];
wire        t_xh   = t_fx ? !tsc : tsc;
wire [13:0] t_u    = {t_code, t_xh, t_r[3]};
wire  [9:0] t_x    = {2'b00, t_b2} - (t_hix ? 10'd0 : 10'd256) + {6'd0, tsc, 3'd0};
wire  [9:0] t_x8   = t_x + 10'd8;
wire        t_xvis = !t_x8[9] && t_x8 != 10'd0 && t_x8 < 10'd264;
wire [31:0] t_ent  = {t_x8[8:0], t_fx, t_top, t_col, t_r[2:0], t_u};

//--------------------------------------------------------------------------- emit: list write + cache lookup

wire  [7:0] em_set;
wc90_set em_hash(.bl(bl), .u(em_u), .set(em_set));
wire        em_tq  = st_q == em_u[15:8];
logic       em_h;                              // way 0 holds the unit
wire        em_hit = em_h || em_tq;            // S_EM2: way 0 or way 1

assign req_u = em_u;

always_comb begin
    tx_a      = {1'b0, xcy[7:3], xcx};
    fg_a      = {1'b0, fcy[8:4], fcx[6:1]};
    bg_a      = {1'b0, bcy[8:4], bcx[6:1]};
    spr_a     = l_bl ? sad(l_eg, n, 3'd0) : {n[6:0], 4'd0};
    st_rd     = 1'b0;
    st_a      = {em_set, 1'b0};
    lw_a      = {slot, em_i, 1'b0};
    lw_d9     = em_e[7:0];
    lw_d10    = em_e[23:16];
    lw_we     = 1'b0;
    req_valid = 1'b0;
    case (st)
        S_TA: begin
            fg_a = {1'b1, fcy[8:4], fcx[6:1]};
            bg_a = {1'b1, bcy[8:4], bcx[6:1]};
        end
        S_XA:  tx_a = {1'b1, xcy[7:3], xcx};
        S_SA:  spr_a = {n[6:0], 4'd0};
        S_SB:  spr_a = {n[6:0], 4'd4};
        S_SC:  spr_a = {n[6:0], 4'd6};
        S_SD:  spr_a = {n[6:0], 4'd7};
        S_SE:  spr_a = {n[6:0], 4'd2};
        S_SF:  spr_a = {n[6:0], 4'd3};
        S_SG:  spr_a = {n[6:0], 4'd8};
        S_SH:  spr_a = {n[6:0], 4'd9};
        B_SA:  spr_a = sad(l_eg, n, 3'd1);
        B_SB:  spr_a = sad(l_eg, n, 3'd0);
        B_SC:  spr_a = sad(l_eg, n, 3'd2);
        B_SD:  spr_a = sad(l_eg, n, 3'd3);
        B_SE:  spr_a = sad(l_eg, n, 3'd4);
        S_EM0: begin
            lw_we = 1'b1;
            st_rd = em_lk;
        end
        S_EM1: begin
            lw_a   = {slot, em_i, 1'b1};
            lw_d9  = em_e[15:8];
            lw_d10 = em_e[31:24];
            lw_we  = 1'b1;
            st_rd  = em_lk;
            st_a   = {em_set, 1'b1};
        end
        S_EM2: req_valid = em_lk && !em_hit && !chk_hit;
        S_EM3: req_valid = 1'b1;
        default: ;
    endcase
end

assign busy    = st != S_IDLE;
assign tx_rd   = st == S_XA || st == S_XB;
assign tile_rd = st == S_TA || st == S_TB;
assign spr_rd  = st == S_SA || st == S_SB || st == S_SC || st == S_SD || st == S_SE || st == S_SF || st == S_SG ||
                 st == S_SH || st == B_SA || st == B_SB || st == B_SC || st == B_SD || st == B_SE;

always_ff @(posedge clk) begin
    case (st)
        S_IDLE:
            if (start) begin
                l_vl  <= vl;
                l_trk <= trk;
                l_pac <= pac;
                l_bl  <= bl;
                l_eg  <= bl && eg;
                fcy   <= {1'b0, vl} + fg_sy;
                bcy   <= {1'b0, vl} + bg_sy;
                xcy   <= vl + tx_sy;
                fcol0 <= fg_sx[9:3];
                bcol0 <= bg_sx[9:3];
                xcol0 <= tx_sx[8:3];
                ff    <= fg_sx[2:0];
                fb    <= bg_sx[2:0];
                fx    <= tx_sx[2:0];
                nspr  <= 8'd0;
                k     <= 6'd0;
                st    <= S_TA;
            end

        // bg / fg segment k (both maps read together: code at + 0x800, then attribute)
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
            em_u  <= 16'h0800 + {2'd0, b_u};
            em_i  <= {2'd0, k};
            em_lk <= 1'b1;
            ret   <= S_TFG;
            st    <= S_EM0;
        end
        S_TFG: begin
            em_e  <= f_ent;
            em_u  <= 16'h0800 + {2'd0, f_u};
            em_i  <= 8'd33 + {2'd0, k};
            em_lk <= 1'b1;
            k     <= k + 6'd1;
            ret   <= k == 6'd32 ? S_XA : S_TA;
            if (k == 6'd32) k <= 6'd0;
            st    <= S_EM0;
        end

        // tx segment k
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
            em_u  <= {5'd0, x_code};
            em_i  <= 8'd66 + {2'd0, k};
            em_lk <= 1'b1;
            k     <= k + 6'd1;
            ret   <= k == 6'd32 ? (l_bl ? B_SA : S_SA) : S_XA;
            n     <= l_bl ? (l_eg ? 8'd1 : 8'd0) : 8'd127;
            st    <= S_EM0;
        end

        // sprites 127 -> 0 (the first drawn wins a pixel); enable, size and y are read first and a sprite not on the
        // line is left after them
        S_SA: st <= S_SB;
        S_SB: begin
            s_b0 <= spr_q;
            st   <= spr_q[2] ? S_SC : S_SN;
        end
        S_SC: begin s_b4 <= spr_q; st <= S_SD; end
        S_SD: begin s_b6 <= spr_q; st <= S_SE; end
        S_SE: begin
            s_d  <= q_dd[5:0];
            st   <= q_vis ? S_SF : S_SN;
        end
        S_SF: begin s_b2 <= spr_q; st <= S_SG; end
        S_SG: begin s_b3 <= spr_q; st <= S_SH; end
        S_SH: begin s_b8 <= spr_q; st <= S_SI; end
        S_SI: begin
            s_b9  <= spr_q[1:0];
            sc    <= 4'd0;
            s_hdr <= 1'b0;
            st    <= S_SS;
        end
        S_SS:
            if (l_bl) begin
                // bootleg: the 2 columns of the 16-pixel sprite
                if (nspr == 8'd157) st <= S_SN;
                else begin
                    tsc <= 1'b1;
                    if (tsc) st <= S_SN;
                    if (t_xvis) begin
                        em_e  <= t_ent;
                        em_u  <= 16'h4800 + {2'd0, t_u};
                        em_i  <= 8'd99 + nspr;
                        em_lk <= 1'b1;
                        nspr  <= nspr + 8'd1;
                        ret   <= tsc ? S_SN : S_SS;
                        st    <= S_EM0;
                    end
                end
            end else if (sc == s_nx || nspr >= 8'd157) st <= S_SN;
            else if (s_xvis && s_tok) begin
                if (!s_hdr) begin
                    // header before the sprite's first segment (room for it and one segment)
                    if (nspr >= 8'd156) st <= S_SN;
                    else begin
                        em_e  <= s_head;
                        em_i  <= 8'd99 + nspr;
                        em_lk <= 1'b0;
                        nspr  <= nspr + 8'd1;
                        s_hdr <= 1'b1;
                        ret   <= S_SS;
                        st    <= S_EM0;
                    end
                end else begin
                    em_e  <= s_seg;
                    em_u  <= 16'h4800 + {2'd0, s_tile[13:0]};
                    em_i  <= 8'd99 + nspr;
                    em_lk <= 1'b1;
                    nspr  <= nspr + 8'd1;
                    sc    <= sc + 4'd1;
                    ret   <= S_SS;
                    st    <= S_EM0;
                end
            end else sc <= sc + 4'd1;
        S_SN:
            if (l_bl) begin
                // bootleg: lowest index first (it wins a pixel)
                if (n == t_cnt) st <= S_DONE;
                else begin
                    n  <= n + 8'd1;
                    st <= B_SA;
                end
            end else if (n == 8'd0) st <= S_DONE;
            else begin
                n  <= n - 8'd1;
                st <= S_SA;
            end

        // bootleg sprite n: y is read first and a sprite not on the line is left after it
        B_SA: st <= B_SB;
        B_SB: begin
            t_b1 <= spr_q;
            st   <= tq_vis ? B_SC : S_SN;
        end
        B_SC: begin t_b0 <= spr_q; st <= B_SD; end
        B_SD: begin t_b2 <= spr_q; st <= B_SE; end
        B_SE: begin
            t_b3 <= spr_q;
            st   <= B_SF;
        end
        B_SF: begin
            t_b4 <= spr_q;
            t_d  <= t_dd[4:0];
            tsc  <= 1'b0;
            st   <= S_SS;
        end

        // tags of ways 0 / 1 read in S_EM0 / S_EM1, each compared in the next clock (headers: list write only)
        S_EM0: begin em_h <= 1'b0; st <= S_EM1; end
        S_EM1: begin em_h <= em_tq; st <= em_lk ? S_EM2 : ret; end
        S_EM2: st <= (!em_hit && !chk_hit && !req_ready) ? S_EM3 : ret;
        S_EM3: if (req_ready) st <= ret;

        default: st <= S_IDLE;
    endcase
    if (reset) st <= S_IDLE;
end

`ifdef VERILATOR
// Simulation only: +sudump=N [+suevery=K] prints "SU <scan> <line> <unit>" per cache lookup (600 scans, or 240 every K)
int su_n = 0, su_at = -1, su_ev = 0;
initial begin
    void'($value$plusargs("sudump=%d", su_at));
    void'($value$plusargs("suevery=%d", su_ev));
end
always_ff @(posedge clk) begin
    if (st == S_IDLE && start) su_n <= su_n + 1;
    if (su_at >= 0 && su_n >= su_at && (su_ev > 0 ? (su_n - su_at) % su_ev < 240 : su_n < su_at + 600) &&
        st == S_EM0 && em_lk)
        $display("SU %0d %0d %04x", su_n, l_vl, em_u);
end
`endif

endmodule
