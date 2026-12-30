//============================================================================
//
//  bombjack_video.sv - Bomb Jack video: line renderer (text, background, sprites) and display
//  Copyright (C) 2026 Rodimus
//  Based on MAME bombjack.cpp (Mirko Buffoni, BSD-3-Clause)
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
//  Raster: H 128-511 (active 256-511), V 248-511 (sync 248-255, active 272-495); screen line y = V - 256.
//  The renderer builds screen line y (16-239) into line buffer slot y[1:0] (RAM pool block 12, 4 x 256 bytes of
//  palette index {color, pen}) up to LEAD lines before it is shown: background, text over it (pen 0 clear),
//  then sprites 31 down to 8 (pen 0 clear, the last drawn on top). It works in board coordinates: line vl = y ^ flip,
//  pixel vx, written at vx ^ flip. Graphics rows come from the slot cache (bombjack_fetch): text and background slots
//  are filled for the next 8-line band while the current band is drawn; every use checks the slot key and fetches
//  on a miss. Reads that meet a port-A write to the same address take the written byte.

module bombjack_video #(parameter int LEAD = 3)
(
    input  logic        clk,
    input  logic        reset,

    input  logic  [2:0] ph,
    input  logic  [8:0] hc,
    input  logic  [8:0] vc,

    input  logic        flip,
    input  logic  [4:0] bgreg,
    input  logic  [3:0] sctl0,
    input  logic  [3:0] sctl1,
    input  logic [19:0] base_fg,
    input  logic [19:0] base_bg,
    input  logic [19:0] base_map,
    input  logic [19:0] base_spr,
    input  logic        fg_wide,
    input  logic  [3:0] h_adj,
    input  logic  [3:0] v_adj,

    output logic [10:0] vram_a,
    input  logic  [7:0] vram_q,
    input  logic        vram_wwe,
    input  logic [10:0] vram_wa,
    input  logic  [7:0] vram_wd,

    output logic  [6:0] spr_a,
    input  logic  [7:0] spr_q,
    input  logic        spr_wwe,
    input  logic  [6:0] spr_wa,
    input  logic  [7:0] spr_wd,

    output logic  [7:0] pal_a,
    input  logic  [7:0] pal_q,

    output logic [12:0] sc_wa,
    output logic  [7:0] sc_wd,
    output logic        sc_we,
    output logic [12:0] sc_ra,
    input  logic  [7:0] sc_q,

    output logic  [9:0] lb_wa,
    output logic  [7:0] lb_wd,
    output logic        lb_we,
    output logic  [9:0] lb_ra,
    input  logic  [7:0] lb_q,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q,

    output logic        ce_pix,
    output logic  [7:0] video_r,
    output logic  [7:0] video_g,
    output logic  [7:0] video_b,
    output logic        video_hs,
    output logic        video_vs,
    output logic        video_hblank,
    output logic        video_vblank
);

//--------------------------------------------------------------------------- reads that meet a port-A write

logic       vfwd, sfwd, cfwd;
logic [7:0] vfwd_d, sfwd_d, cfwd_d;
wire  [7:0] vq = vfwd ? vfwd_d : vram_q;
wire  [7:0] oq = sfwd ? sfwd_d : spr_q;
wire  [7:0] cq = cfwd ? cfwd_d : sc_q;

always_ff @(posedge clk) begin
    vfwd   <= vram_wwe && vram_wa == vram_a;
    vfwd_d <= vram_wd;
    sfwd   <= spr_wwe && spr_wa == spr_a;
    sfwd_d <= spr_wd;
    cfwd   <= sc_we && sc_wa == sc_ra;
    cfwd_d <= sc_wd;
end

//--------------------------------------------------------------------------- fetch engine

logic        ext_valid, ext_ready, ext_wide, ext_idle;
logic  [7:0] ext_slot;
logic [19:0] ext_row0;
logic        hold_gen, gen_start, gen_set, f_idle;
logic  [4:0] gen_band;
logic  [3:0] gen_img;
logic  [9:0] bgkey0, bgkey1;

bombjack_fetch fetch
(
    .clk(clk), .reset(reset),
    .ext_valid(ext_valid), .ext_ready(ext_ready), .ext_slot(ext_slot), .ext_row0(ext_row0), .ext_wide(ext_wide),
    .ext_idle(ext_idle),
    .hold_gen(hold_gen), .gen_start(gen_start), .gen_set(gen_set), .gen_band(gen_band), .gen_img(gen_img),
    .base_bg(base_bg), .base_map(base_map), .bgkey0(bgkey0), .bgkey1(bgkey1), .idle(f_idle),
    .sc_wa(sc_wa), .sc_wd(sc_wd), .sc_we(sc_we),
    .row_req(row_req), .row_addr(row_addr), .row_gnt(row_gnt), .row_rdy(row_rdy), .row_q(row_q)
);

//--------------------------------------------------------------------------- renderer

localparam logic [5:0]
    R_IDLE = 6'd0,  R_LINE = 6'd1,  R_BGW1 = 6'd2,  R_BGW2 = 6'd3,  R_BGW3 = 6'd4,
    R_TC0  = 6'd5,  R_TC1  = 6'd6,  R_TC2  = 6'd7,  R_TC3  = 6'd8,  R_TC4  = 6'd9,  R_TC5 = 6'd10,
    R_TF0  = 6'd11, R_TF1  = 6'd12, R_TF2  = 6'd13, R_TF3  = 6'd14,
    R_TB0  = 6'd15, R_TB1  = 6'd16, R_TB2  = 6'd17, R_TB3  = 6'd18,
    R_TP0  = 6'd19, R_TP1  = 6'd20, R_TP2  = 6'd21, R_TP3  = 6'd22, R_TW = 6'd23,
    R_S0   = 6'd24, R_S1   = 6'd25, R_S2   = 6'd26, R_S3   = 6'd27, R_S4 = 6'd28,
    R_SK0  = 6'd29, R_SK1  = 6'd30, R_SK2  = 6'd31, R_SK3  = 6'd32,
    R_SP0  = 6'd33, R_SP1  = 6'd34, R_SP2  = 6'd35, R_SP3  = 6'd36, R_SW = 6'd37,
    R_DEM  = 6'd38, R_DEMW = 6'd39, R_DONE = 6'd40;

logic  [5:0] st, ret_st;
logic  [7:0] next_y, y, vl;
logic        fl, bg_en;
logic  [3:0] img;
logic  [5:0] last_vb;
logic        last_fl;
logic  [4:0] nvb;
logic  [4:0] c, s;
logic  [2:0] j;
logic  [1:0] k;
logic  [7:0] code, attr, fp0, fp1, fp2, battr, bp0, bp1, bp2, key0, key1, pcode, pattr;
logic  [7:0] sy, scode, sattr, sx, sp0, sp1, sp2;
logic        s_large;
logic  [4:0] s_row;
logic  [7:0] dj_slot;
logic [19:0] dj_row0;
logic        dj_wide;

wire  [4:0] vb    = vl[7:3];
wire        set   = vb[0];
wire  [9:0] bgk   = set ? bgkey1 : bgkey0;
wire        bg_ok = bgk == {1'b1, img, vb};
wire  [9:0] nbgk  = nvb[0] ? bgkey1 : bgkey0;
wire        nbg_ok = nbgk == {1'b1, img, nvb};

// line scheduling: t = V - 248 (0-263); line y is shown at t = y + 8
wire  [8:0] t_now = vc - 9'd248;
wire  [9:0] d_raw = {2'b00, next_y} + 10'd8 - {1'b0, t_now};
wire  [9:0] delta = d_raw[9] ? d_raw + 10'd264 : d_raw;
wire        go    = delta != 10'd0 && delta <= LEAD[9:0];
wire        late  = delta == 10'd0 || delta > 10'd232;

// next band in drawing order (screen band 29 -> 2)
wire  [4:0] sband = next_y[7:3];
wire  [4:0] nsb   = sband == 5'd29 ? 5'd2 : sband + 5'd1;

// text
wire [19:0] fg_row0 = base_fg + {8'd0, attr[4], code, 3'd0};
wire  [2:0] fb      = vl[2:0] ^ {3{attr[7]}};
wire  [7:0] fs      = {2'b00, set, c};
wire  [7:0] bs      = {2'b01, set, c};
wire  [2:0] bb      = vl[2:0] ^ {3{battr[7]}};
wire  [2:0] bb_q    = vl[2:0] ^ {3{cq[7]}};
wire        pf_col  = c[4:2] == y[2:0];
wire [19:0] pf_row0 = base_fg + {8'd0, pattr[4], pcode, 3'd0};

// sprites
wire  [3:0] sidx   = s[4:1];
wire        rev    = sctl0 > sctl1;
wire  [3:0] slo    = rev ? sctl1 : sctl0;
wire  [3:0] shi    = rev ? sctl0 : sctl1;
wire        s_big  = sidx > slo && sidx <= shi;
wire  [7:0] ypos   = (s_big ? 8'd225 : 8'd241) - oq;
wire  [7:0] srow   = vl - ypos;
wire        svis   = s_big ? srow < 8'd32 : srow < 8'd16;
wire  [4:0] rr     = sattr[7] ? (s_large ? 5'd31 : 5'd15) - s_row : s_row;
wire  [1:0] kk     = sattr[6] ? (s_large ? 2'd3 : 2'd1) - k : k;
wire  [7:0] tile16 = s_large ? {scode[5:0], rr[4], kk[1]} : scode;
wire [19:0] s_row0 = base_spr + {7'd0, tile16, rr[3], kk[0], 3'd0};
wire  [4:0] s8     = s - 5'd8;
wire  [7:0] ss     = {1'b1, s8, k};

// key compare against {valid, row0[19:3]}
function automatic logic key_hit(input logic [7:0] k2, input logic [7:0] k1, input logic [7:0] k0,
                                 input logic [19:0] r0);
    key_hit = {k2, k1, k0} == {1'b1, 6'd0, r0[19:3]};
endfunction

// pixels
wire  [2:0] fsx  = j ^ {3{attr[6]}};
wire  [2:0] bsx  = j ^ {3{battr[6]}};
wire  [2:0] fbit = 3'd7 - fsx;
wire  [2:0] bbit = 3'd7 - bsx;
wire  [2:0] fpen = {fp0[fbit], fp1[fbit], fp2[fbit]};
wire  [2:0] bpen = {bp0[bbit], bp1[bbit], bp2[bbit]};
wire  [7:0] tpix = fpen != 3'd0 ? {1'b0, attr[3:0], fpen} : bg_en ? {1'b0, battr[3:0], bpen} : 8'd0;
wire  [7:0] tvx  = {c, j};
wire  [2:0] ssx  = sattr[6] ? 3'd7 - j : j;
wire  [2:0] sbit = 3'd7 - ssx;
wire  [2:0] spen = {sp0[sbit], sp1[sbit], sp2[sbit]};
wire  [7:0] svx  = sx + {3'd0, k, 3'd0} + {5'd0, j};

always_comb begin
    vram_a = {1'b0, vb, c};
    spr_a  = {s, 2'd2};
    sc_ra  = {fs, 5'd24};
    case (st)
        R_TC1:  vram_a = {1'b1, vb, c};
        R_TC2:  sc_ra  = {fs, 5'd24};
        R_TC3:  sc_ra  = {fs, 5'd25};
        R_TC4:  sc_ra  = {fs, 5'd26};
        R_TF0:  sc_ra  = {fs, 2'd0, fb};
        R_TF1:  sc_ra  = {fs, 2'd1, fb};
        R_TF2:  sc_ra  = {fs, 2'd2, fb};
        R_TF3:  sc_ra  = {bs, 5'd27};
        R_TB0:  sc_ra  = {bs, 2'd0, bb_q};
        R_TB1:  sc_ra  = {bs, 2'd1, bb};
        R_TB2:  sc_ra  = {bs, 2'd2, bb};
        R_TP0:  vram_a = {1'b0, nvb, c};
        R_TP1:  vram_a = {1'b1, nvb, c};
        R_S1:   spr_a  = {s, 2'd0};
        R_S2:   spr_a  = {s, 2'd1};
        R_S3:   spr_a  = {s, 2'd3};
        R_SK0:  sc_ra  = {ss, 5'd24};
        R_SK1:  sc_ra  = {ss, 5'd25};
        R_SK2:  sc_ra  = {ss, 5'd26};
        R_SP0:  sc_ra  = {ss, 2'd0, rr[2:0]};
        R_SP1:  sc_ra  = {ss, 2'd1, rr[2:0]};
        R_SP2:  sc_ra  = {ss, 2'd2, rr[2:0]};
        default: ;
    endcase
end

always_comb begin
    ext_valid = 1'b0;
    ext_slot  = dj_slot;
    ext_row0  = dj_row0;
    ext_wide  = dj_wide;
    if (st == R_DEM) ext_valid = 1'b1;
    if (st == R_TP3) begin
        ext_valid = 1'b1;
        ext_slot  = {2'b00, nvb[0], c};
        ext_row0  = pf_row0;
        ext_wide  = fg_wide;
    end
end

assign hold_gen = st == R_DEM || st == R_DEMW;

always_ff @(posedge clk) begin
    lb_we     <= 1'b0;
    gen_start <= 1'b0;
    case (st)
        R_IDLE:
            if (go) begin
                y       <= next_y;
                vl      <= next_y ^ {8{flip}};
                fl      <= flip;
                bg_en   <= bgreg[4];
                img     <= bgreg[3:0];
                nvb     <= flip ? 5'd31 - nsb : nsb;
                st      <= R_LINE;
            end else if (late) begin
                next_y  <= next_y == 8'd239 ? 8'd16 : next_y + 8'd1;
            end
        R_LINE:
            if (!bg_ok || last_vb != {1'b1, vb} || last_fl != fl) st <= R_BGW1;
            else st <= R_TC0;
        R_BGW1:
            if (f_idle) begin
                if (!bg_ok) begin
                    gen_start <= 1'b1;
                    gen_set   <= set;
                    gen_band  <= vb;
                    gen_img   <= img;
                    st        <= R_BGW2;
                end else st <= R_BGW3;
            end
        R_BGW2:
            st <= R_BGW1;
        R_BGW3: begin
            if (!nbg_ok) begin
                gen_start <= 1'b1;
                gen_set   <= nvb[0];
                gen_band  <= nvb;
                gen_img   <= img;
            end
            last_vb <= {1'b1, vb};
            last_fl <= fl;
            c       <= 5'd0;
            st      <= R_TC0;
        end

        R_TC0: st <= R_TC1;
        R_TC1: begin code <= vq; st <= R_TC2; end
        R_TC2: begin attr <= vq; st <= R_TC3; end
        R_TC3: begin key0 <= cq; st <= R_TC4; end
        R_TC4: begin key1 <= cq; st <= R_TC5; end
        R_TC5:
            if (key_hit(cq, key1, key0, fg_row0)) st <= R_TF0;
            else begin
                dj_slot <= fs;
                dj_row0 <= fg_row0;
                dj_wide <= fg_wide;
                ret_st  <= R_TF0;
                st      <= R_DEM;
            end
        R_TF0: st <= R_TF1;
        R_TF1: begin fp0 <= cq; st <= R_TF2; end
        R_TF2: begin fp1 <= cq; st <= R_TF3; end
        R_TF3: begin fp2 <= cq; st <= R_TB0; end
        R_TB0: begin battr <= cq; st <= R_TB1; end
        R_TB1: begin bp0 <= cq; st <= R_TB2; end
        R_TB2: begin bp1 <= cq; st <= R_TB3; end
        R_TB3: begin
            bp2 <= cq;
            j   <= 3'd0;
            st  <= pf_col ? R_TP0 : R_TW;
        end
        R_TP0: st <= R_TP1;
        R_TP1: begin pcode <= vq; st <= R_TP2; end
        R_TP2: begin pattr <= vq; st <= R_TP3; end
        R_TP3: if (ext_ready) st <= R_TW;
        R_TW: begin
            lb_we <= 1'b1;
            lb_wa <= {y[1:0], tvx ^ {8{fl}}};
            lb_wd <= tpix;
            j     <= j + 3'd1;
            if (j == 3'd7) begin
                c <= c + 5'd1;
                if (c == 5'd31) begin
                    s  <= 5'd31;
                    st <= R_S0;
                end else st <= R_TC0;
            end
        end

        R_S0: st <= R_S1;
        R_S1: begin
            sy      <= oq;
            s_large <= s_big;
            s_row   <= srow[4:0];
            if ((s_big && s[0]) || !svis) begin
                if (s == 5'd8) st <= R_DONE;
                else begin
                    s  <= s - 5'd1;
                    st <= R_S0;
                end
            end else st <= R_S2;
        end
        R_S2: begin scode <= oq; st <= R_S3; end
        R_S3: begin sattr <= oq; st <= R_S4; end
        R_S4: begin
            sx <= oq;
            k  <= 2'd0;
            st <= R_SK0;
        end
        R_SK0: st <= R_SK1;
        R_SK1: begin key0 <= cq; st <= R_SK2; end
        R_SK2: begin key1 <= cq; st <= R_SK3; end
        R_SK3:
            if (key_hit(cq, key1, key0, s_row0)) st <= R_SP0;
            else begin
                dj_slot <= ss;
                dj_row0 <= s_row0;
                dj_wide <= 1'b1;
                ret_st  <= R_SP0;
                st      <= R_DEM;
            end
        R_SP0: st <= R_SP1;
        R_SP1: begin sp0 <= cq; st <= R_SP2; end
        R_SP2: begin sp1 <= cq; st <= R_SP3; end
        R_SP3: begin
            sp2 <= cq;
            j   <= 3'd0;
            st  <= R_SW;
        end
        R_SW: begin
            lb_we <= spen != 3'd0;
            lb_wa <= {y[1:0], svx ^ {8{fl}}};
            lb_wd <= {1'b0, sattr[3:0], spen};
            j     <= j + 3'd1;
            if (j == 3'd7) begin
                if (k == (s_large ? 2'd3 : 2'd1)) begin
                    if (s == 5'd8) st <= R_DONE;
                    else begin
                        s  <= s - 5'd1;
                        st <= R_S0;
                    end
                end else begin
                    k  <= k + 2'd1;
                    st <= R_SK0;
                end
            end
        end

        R_DEM:  if (ext_ready) st <= R_DEMW;
        R_DEMW: if (ext_idle) st <= ret_st;

        default: begin
            next_y <= y == 8'd239 ? 8'd16 : y + 8'd1;
            st     <= R_IDLE;
        end
    endcase
    if (reset) begin
        st      <= R_IDLE;
        next_y  <= 8'd16;
        last_vb <= 6'd0;
        last_fl <= 1'b0;
    end
end

//--------------------------------------------------------------------------- display

wire  [8:0] dline  = vc - 9'd256;
wire        act_h  = hc[8];
wire        act_v  = vc >= 9'd272 && vc <= 9'd495;
logic [7:0] pal_lo, pal_hi;

assign lb_ra = {dline[1:0], hc[7:0]};
assign pal_a = {lb_q[6:0], ph == 3'd2};

wire  [9:0] hd  = {1'b0, hc} - 10'd176 - {{6{h_adj[3]}}, h_adj};
wire  [9:0] vd0 = {1'b0, t_now} - {{6{v_adj[3]}}, v_adj};
wire  [9:0] vd  = vd0[9] ? vd0 + 10'd264 : vd0 >= 10'd264 ? vd0 - 10'd264 : vd0;

always_ff @(posedge clk) begin
    ce_pix <= ph == 3'd6;
    if (ph == 3'd2) pal_lo <= pal_q;
    if (ph == 3'd3) pal_hi <= pal_q;
    if (ce_pix) begin
        video_hblank <= !act_h;
        video_vblank <= !act_v;
        video_hs     <= hd < 10'd32;
        video_vs     <= vd < 10'd8;
        if (act_h && act_v) begin
            video_r <= {pal_lo[3:0], pal_lo[3:0]};
            video_g <= {pal_lo[7:4], pal_lo[7:4]};
            video_b <= {pal_hi[3:0], pal_hi[3:0]};
        end else begin
            video_r <= 8'd0;
            video_g <= 8'd0;
            video_b <= 8'd0;
        end
    end
end

endmodule
