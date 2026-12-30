//============================================================================
//
//  calorie_fetch.sv - Calorie Kun graphics row engine: DDR3 rows (rom_rows client) into the slot cache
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
//  Slot cache (RAM pool block 7): 256 slots of 32 bytes. Slot bytes 0-7 / 8-15 / 16-23 = the 8-byte rows of planes
//  0 / 1 / 2 (row0 + p * stride), 24-26 = key {valid, row0[19:3]}, 27 = extra low (bg attribute), 28 = extra high
//  (bg code low byte). Slots 0-63 text (2 band sets x 32 columns), 64-127 background (2 sets x 32 half tiles),
//  128-223 sprites. Plane strides: text 0x2000 (ext_wide = 0), background and sprites 0x4000 (ext_wide = 1).
//  Jobs: ext (renderer demand + text prefetch, 4-deep queue, served first) and the background generator (4 map rows
//  into registers, then the 32 half-tile slots of one band set; bgkey[set] is set when they are all written).
//  Up to 4 rows in flight; rows come back in request order and are written 8 bytes each, the key last.

module calorie_fetch
(
    input  logic        clk,
    input  logic        reset,

    input  logic        ext_valid,
    output logic        ext_ready,
    input  logic  [7:0] ext_slot,
    input  logic [19:0] ext_row0,
    input  logic        ext_wide,
    output logic        ext_idle,

    input  logic        hold_gen,
    input  logic        gen_start,
    input  logic        gen_set,
    input  logic  [4:0] gen_band,
    input  logic  [3:0] gen_img,
    input  logic [19:0] base_bg,
    input  logic [19:0] base_map,
    output logic  [9:0] bgkey0,
    output logic  [9:0] bgkey1,
    output logic        idle,

    output logic [12:0] sc_wa,
    output logic  [7:0] sc_wd,
    output logic        sc_we,

    output logic        row_req,
    output logic [24:0] row_addr,
    input  logic        row_gnt,
    input  logic        row_rdy,
    input  logic [63:0] row_q
);

// ext job queue
logic  [7:0] qs_slot [4];
logic [19:0] qs_row0 [4];
logic        qs_wide [4];
logic  [1:0] q_wp, q_rp;
logic  [2:0] q_cnt;

assign ext_ready = q_cnt < 3'd4;

// generator
localparam logic [2:0] G_IDLE = 3'd0, G_MAP = 3'd1, G_MAPW = 3'd2, G_SLOT = 3'd3, G_WAIT = 3'd4;
logic  [2:0] gst;
logic        g_set;
logic  [4:0] g_band;
logic  [3:0] g_img;
logic  [5:0] gi;
logic  [2:0] map_got;
logic [63:0] mapreg [4];
logic  [6:0] gen_out;

logic        gj_valid, gj_map, gj_ack;
logic  [7:0] gj_slot;
logic [19:0] gj_row0;
logic [15:0] gj_extra;
logic  [1:0] gj_mapk;

logic  [3:0] gt;
logic  [7:0] g_code, g_attr;
logic        g_xh, g_yh;
logic [63:0] g_crow, g_arow;
logic [19:0] g_maprow;

assign gt      = gi[4:1];
assign g_crow  = mapreg[{1'b0, gt[3]}];
assign g_arow  = mapreg[{1'b1, gt[3]}];
assign g_code  = g_crow[{gt[2:0], 3'b000} +: 8];
assign g_attr  = g_arow[{gt[2:0], 3'b000} +: 8];
assign g_xh    = gi[0] ^ g_attr[6];
assign g_yh    = g_band[0] ^ g_attr[7];
assign g_maprow = base_map + {7'd0, g_img, 9'd0} + {12'd0, g_band[4:1], 4'd0} + {11'd0, gi[1], 4'd0, gi[0], 3'd0};

always_comb begin
    gj_valid = 1'b0;
    gj_map   = 1'b0;
    gj_slot  = 8'd0;
    gj_row0  = 20'd0;
    gj_extra = 16'd0;
    gj_mapk  = gi[1:0];
    if (gst == G_MAP) begin
        gj_valid = 1'b1;
        gj_map   = 1'b1;
        gj_row0  = g_maprow;
    end else if (gst == G_SLOT) begin
        gj_valid = 1'b1;
        gj_slot  = {2'b01, g_set, gi[4:0]};
        gj_row0  = base_bg + {6'd0, g_attr[4], g_code, 5'd0} + {15'd0, g_yh, g_xh, 3'd0};
        gj_extra = {g_code, g_attr};
    end
end

// issuer
localparam logic [1:0] I_IDLE = 2'd0, I_ROW = 2'd1, I_GNT = 2'd2;
logic  [1:0] ist;
logic  [7:0] j_slot;
logic [19:0] j_row0;
logic        j_wide, j_map, j_gen;
logic [15:0] j_extra;
logic  [1:0] j_mapk, j_p;
logic  [2:0] inflight;
logic        pop_q;
logic  [6:0] ext_out;

// destination and data FIFOs (rows in flight, in request order)
logic  [7:0] d_slot  [4];
logic  [1:0] d_p     [4];
logic        d_map   [4];
logic  [1:0] d_mapk  [4];
logic        d_last  [4];
logic        d_gen   [4];
logic [16:0] d_key   [4];
logic [15:0] d_extra [4];
logic [63:0] dq      [4];
logic  [1:0] d_wp, dq_wp, d_rp;
logic  [2:0] dq_cnt;

// writer
localparam logic [1:0] W_IDLE = 2'd0, W_BYTES = 2'd1, W_KEY = 2'd2;
logic  [1:0] wst;
logic  [2:0] wi;
logic [63:0] w_row;
logic  [7:0] w_slot;
logic  [1:0] w_p;
logic        w_last, w_gen;
logic [16:0] w_key;
logic [15:0] w_extra;
logic        row_done;
logic  [7:0] clr_cnt;
logic        clr_busy;

wire [19:0] stride = j_wide ? 20'h04000 : 20'h02000;
wire [19:0] j_addr = j_row0 + (j_p == 2'd0 ? 20'd0 : j_p == 2'd1 ? stride : {stride[18:0], 1'b0});

assign gj_ack = (ist == I_IDLE) && q_cnt == 3'd0 && gj_valid && !hold_gen && !clr_busy;
assign pop_q  = (ist == I_IDLE) && q_cnt != 3'd0 && !clr_busy;
assign ext_idle = q_cnt == 3'd0 && ext_out == 7'd0;
assign idle     = ext_idle && gst == G_IDLE && ist == I_IDLE && inflight == 3'd0 && wst == W_IDLE && !clr_busy;

always_ff @(posedge clk) begin
    row_req <= 1'b0;
    if (ist == I_IDLE) begin
        if (pop_q) begin
            j_slot  <= qs_slot[q_rp];
            j_row0  <= qs_row0[q_rp];
            j_wide  <= qs_wide[q_rp];
            j_map   <= 1'b0;
            j_gen   <= 1'b0;
            j_extra <= 16'd0;
            j_p     <= 2'd0;
            ist     <= I_ROW;
        end else if (gj_ack) begin
            j_slot  <= gj_slot;
            j_row0  <= gj_row0;
            j_wide  <= 1'b1;
            j_map   <= gj_map;
            j_gen   <= 1'b1;
            j_extra <= gj_extra;
            j_mapk  <= gj_mapk;
            j_p     <= 2'd0;
            ist     <= I_ROW;
        end
    end else if (ist == I_ROW) begin
        if (inflight < 3'd4) begin
            row_req  <= 1'b1;
            row_addr <= {5'd0, j_addr[19:3], 3'd0};
            ist      <= I_GNT;
        end
    end else if (ist == I_GNT) begin
        if (row_gnt) begin
            d_slot[d_wp]  <= j_slot;
            d_p[d_wp]     <= j_p;
            d_map[d_wp]   <= j_map;
            d_mapk[d_wp]  <= j_mapk;
            d_last[d_wp]  <= j_map || j_p == 2'd2;
            d_gen[d_wp]   <= j_gen;
            d_key[d_wp]   <= j_row0[19:3];
            d_extra[d_wp] <= j_extra;
            d_wp          <= d_wp + 2'd1;
            if (j_map || j_p == 2'd2) ist <= I_IDLE;
            else begin
                j_p <= j_p + 2'd1;
                ist <= I_ROW;
            end
        end
    end
    if (reset) begin
        ist  <= I_IDLE;
        d_wp <= 2'd0;
    end
end

// rows in flight: issued (row_req) and not yet taken by the writer
always_ff @(posedge clk) begin
    inflight <= inflight + {2'd0, row_req} - {2'd0, row_done};
    if (reset) inflight <= 3'd0;
end

// ext queue and ext job count
always_ff @(posedge clk) begin
    if (ext_valid && ext_ready) begin
        qs_slot[q_wp] <= ext_slot;
        qs_row0[q_wp] <= ext_row0;
        qs_wide[q_wp] <= ext_wide;
        q_wp          <= q_wp + 2'd1;
    end
    if (pop_q) q_rp <= q_rp + 2'd1;
    q_cnt <= q_cnt + {2'd0, ext_valid && ext_ready} - {2'd0, pop_q};
    ext_out <= ext_out + {6'd0, pop_q} - {6'd0, wst == W_KEY && wi == 3'd4 && !w_gen};
    if (reset) begin
        q_wp    <= 2'd0;
        q_rp    <= 2'd0;
        q_cnt   <= 3'd0;
        ext_out <= 7'd0;
    end
end

// returned rows
always_ff @(posedge clk) begin
    if (row_rdy) begin
        dq[dq_wp] <= row_q;
        dq_wp     <= dq_wp + 2'd1;
    end
    dq_cnt <= dq_cnt + {2'd0, row_rdy} - {2'd0, row_done};
    if (reset) begin
        dq_wp  <= 2'd0;
        dq_cnt <= 3'd0;
    end
end

// writer
assign row_done = wst == W_IDLE && dq_cnt != 3'd0 && !clr_busy;

always_ff @(posedge clk) begin
    if (row_done) begin
        d_rp <= d_rp + 2'd1;
        if (d_map[d_rp]) begin
            mapreg[d_mapk[d_rp]] <= dq[d_rp];
        end else begin
            w_row   <= dq[d_rp];
            w_slot  <= d_slot[d_rp];
            w_p     <= d_p[d_rp];
            w_last  <= d_last[d_rp];
            w_gen   <= d_gen[d_rp];
            w_key   <= d_key[d_rp];
            w_extra <= d_extra[d_rp];
            wi      <= 3'd0;
            wst     <= W_BYTES;
        end
    end else if (wst == W_BYTES) begin
        wi <= wi + 3'd1;
        if (wi == 3'd7) begin
            wi  <= 3'd0;
            wst <= w_last ? W_KEY : W_IDLE;
        end
    end else if (wst == W_KEY) begin
        wi <= wi + 3'd1;
        if (wi == 3'd4) wst <= W_IDLE;
    end
    if (reset) begin
        d_rp <= 2'd0;
        wst  <= W_IDLE;
    end
end

always_comb begin
    sc_we = 1'b0;
    sc_wa = {w_slot, w_p, wi};
    sc_wd = w_row[{wi, 3'b000} +: 8];
    if (clr_busy) begin
        sc_we = 1'b1;
        sc_wa = {clr_cnt, 5'd26};
        sc_wd = 8'd0;
    end else if (wst == W_BYTES) begin
        sc_we = 1'b1;
    end else if (wst == W_KEY) begin
        sc_we = 1'b1;
        sc_wa = {w_slot, 5'd24 + {2'd0, wi}};
        case (wi)
            3'd0:    sc_wd = w_key[7:0];
            3'd1:    sc_wd = w_key[15:8];
            3'd2:    sc_wd = {1'b1, 6'd0, w_key[16]};
            3'd3:    sc_wd = w_extra[7:0];
            default: sc_wd = w_extra[15:8];
        endcase
    end
end

always_ff @(posedge clk) begin
    if (clr_busy) begin
        clr_cnt <= clr_cnt + 8'd1;
        if (clr_cnt == 8'd255) clr_busy <= 1'b0;
    end
    if (reset) begin
        clr_busy <= 1'b1;
        clr_cnt  <= 8'd0;
    end
end

// generator
always_ff @(posedge clk) begin
    gen_out <= gen_out + {6'd0, gj_ack && gst == G_SLOT} - {6'd0, wst == W_KEY && wi == 3'd4 && w_gen};
    if (row_done && d_map[d_rp]) map_got <= map_got + 3'd1;
    case (gst)
        G_IDLE:
            if (gen_start) begin
                g_set   <= gen_set;
                g_band  <= gen_band;
                g_img   <= gen_img;
                gi      <= 6'd0;
                map_got <= 3'd0;
                if (gen_set) bgkey1[9] <= 1'b0; else bgkey0[9] <= 1'b0;
                gst     <= G_MAP;
            end
        G_MAP:
            if (gj_ack) begin
                gi <= gi + 6'd1;
                if (gi == 6'd3) gst <= G_MAPW;
            end
        G_MAPW:
            if (map_got == 3'd4) begin
                gi  <= 6'd0;
                gst <= G_SLOT;
            end
        G_SLOT:
            if (gj_ack) begin
                gi <= gi + 6'd1;
                if (gi == 6'd31) gst <= G_WAIT;
            end
        default:
            if (gen_out == 7'd0) begin
                if (g_set) bgkey1 <= {1'b1, g_img, g_band};
                else       bgkey0 <= {1'b1, g_img, g_band};
                gst <= G_IDLE;
            end
    endcase
    if (reset) begin
        gst     <= G_IDLE;
        gen_out <= 7'd0;
        bgkey0  <= 10'd0;
        bgkey1  <= 10'd0;
    end
end

endmodule
