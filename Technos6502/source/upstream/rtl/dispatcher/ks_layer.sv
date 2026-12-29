//============================================================================
//  ks_layer - scrolling tile layer of the Renegade, Super Dodge Ball and V'ball boards, graphics in DDR3
//  Copyright (C) 2026 Rodimus
//
//  Port B of a 32K RAM pool block: 0000-1FFF tile RAM, 2000-2FFF graphics cache, 3000-30FF cache tags,
//  3400-35FF two line buffers, 3800-39FF scroll value of each line
//============================================================================
module ks_layer
(
    input  logic        clk,
    input  logic        reset,
    input  logic        en,
    input  logic        big,            // 1 = 16x16 tiles, 3 planes, 64 x 16; 0 = 8x8 tiles, 4 planes, 64 x 32 / 64
    input  logic        tall,           // 64 rows, attributes at 1000; else attributes at 0800 (big: 0400)
    input  logic        bank,
    input  logic [24:0] base,

    input  logic        start,          // first clock of a line
    input  logic        gflip,          // picture turned by the game
    input  logic        crt,            // picture turned by the OSD
    input  logic  [7:0] raster,         // line the CPU sees now
    input  logic        save,           // it is a picture line
    input  logic  [7:0] rline,          // line to draw, as shown on the tube
    input  logic  [9:0] sx,
    input  logic  [8:0] sy,
    input  logic        wbank,
    input  logic        dslot,          // port access belongs to the display
    input  logic  [7:0] dx,
    output logic  [6:0] dpix,
    output logic        late,

    output logic        rr_req,
    output logic [24:0] rr_addr,
    input  logic        rr_gnt,
    input  logic        rr_rdy,
    input  logic [63:0] rr_q,

    output logic [14:0] ra,
    output logic  [7:0] rd,
    output logic        rwe,
    input  logic  [7:0] rq
);

typedef enum logic [3:0] { CLEAR, IDLE, SAVE, LOAD, LOADW, LOOK, LOOKW, CMP, MISS, READ, READW, DRAW } st_t;
st_t st;

logic  [7:0] clr;
logic        pre;
logic  [5:0] slot;
logic  [3:0] n;
logic  [3:0] left;
logic  [8:0] my;
logic  [9:0] x0;
logic  [7:0] attr, code, tag0, tag1;
logic [63:0] px;
logic  [4:0] cnt;
logic  [9:0] wx;

wire   [7:0] cline   = rline ^ {8{crt}};
wire   [7:0] mline   = cline ^ {8{gflip}};
wire   [8:0] my_line = {1'b0, mline} + (tall ? sy : 9'd0);
wire         up      = crt ^ gflip;
wire   [8:0] my_pre  = up ? my - 9'd8 : my + 9'd8;
wire   [5:0] col     = (big ? x0[9:4] : x0[8:3]) + slot;
wire         par     = my[3];
wire  [12:0] a_code  = big ? {3'b000, my[7:4], col} : {1'b0, tall & my[8], col[5], my[7:3], col[4:0]};
wire  [12:0] a_attr  = a_code | (big ? 13'h0400 : tall ? 13'h1000 : 13'h0800);
wire  [13:0] tcode   = big ? {2'b00, my[3], attr[2:0], code} : {bank, attr[4:0], code};
wire  [15:0] tag     = {2'b10, tcode};
wire   [2:0] colour  = attr[7:5];
wire   [6:0] tix     = big ? {1'b0, par, col[4:0]} : {par, col};
wire   [3:0] rows    = big ? 4'd8 : 4'd4;

logic  [3:0] asked, got;
logic  [2:0] wbyte;
logic  [1:0] bv;
logic [63:0] b0, b1;
logic        waitg;
logic  [2:0] kill, outst;
wire         rdy = rr_rdy && kill == 3'd0;
wire   [7:0] fb  = b0[{wbyte, 3'b000} +: 8];

// Renegade tiles: one plane at 0000 / 4000 (either nibble), two planes at 8000 + 4000 x set, second half at 18000
wire  [24:0] big_a = base + (attr[2] ? 25'h18000 : 25'd0) +
                     (asked[2] ? 25'h08000 + {9'd0, attr[1:0], 14'd0} : {10'd0, attr[1], 14'd0}) +
                     {11'd0, code, asked[1:0], my[3], 3'b000};
wire  [24:0] sml_a = base + {6'd0, tcode, asked[1:0], 3'b000};

wire   [7:0] sb  = px[{1'b0, cnt[2:1], 3'b000} +: 8];
wire   [7:0] ba  = px[{1'b0, cnt[3:2], 3'b000} +: 8];
wire   [7:0] bb  = px[{1'b1, cnt[3:2], 3'b000} +: 8];
wire   [3:0] pix = big ? {1'b0, ba[{attr[0], cnt[1:0]}], bb[{1'b1, cnt[1:0]}], bb[{1'b0, cnt[1:0]}]}
                       : cnt[0] ? {sb[7], sb[5], sb[3], sb[1]} : {sb[6], sb[4], sb[2], sb[0]};

logic [14:0] ea;
logic        ewe, erd;
logic  [7:0] ed;
always_comb begin
    ea  = '0;
    ed  = '0;
    ewe = 1'b0;
    erd = 1'b0;
    case (st)
        CLEAR: begin
            ewe = 1'b1;
            ea  = {7'b0110000, clr};
        end
        SAVE: begin
            ewe = 1'b1;
            ea  = {6'b011100, raster, n[0]};
            ed  = n[0] ? {6'd0, sx[9:8]} : sx[7:0];
        end
        LOAD: begin
            erd = 1'b1;
            ea  = {6'b011100, cline, n[0]};
        end
        LOOK: begin
            erd = 1'b1;
            case (n[1:0])
                2'd0:    ea = {2'b00, a_attr};
                2'd1:    ea = {2'b00, a_code};
                2'd2:    ea = {7'b0110000, tix, 1'b0};
                default: ea = {7'b0110000, tix, 1'b1};
            endcase
        end
        MISS: begin
            ewe = bv[0] || got == rows;
            ea  = got == rows ? {7'b0110000, tix, wbyte[0]}
                              : big ? {3'b010, par, col[4:0], got[2:0], wbyte} : {3'b010, tix, got[1:0], wbyte};
            ed  = got == rows ? (wbyte[0] ? tag[7:0] : tag[15:8]) : fb;
        end
        READ: begin
            erd = 1'b1;
            ea  = big ? {3'b010, par, col[4:0], n[2:0], my[2:0]} : {3'b010, tix, n[1:0], my[2:0]};
        end
        DRAW: begin
            ewe = wx[9:8] == 2'b00;
            ea  = {6'b011010, wbank, wx[7:0]};
            ed  = {1'b0, colour, pix};
        end
        default: ;
    endcase
end
assign ra  = dslot ? {6'b011010, ~wbank, dx} : ea;
assign rd  = ed;
assign rwe = ewe && !dslot;
wire go = !dslot;

logic       rv1;
logic [2:0] rn1;
logic       dv1;
always_ff @(posedge clk) begin
    rv1 <= erd && go;
    rn1 <= n[2:0];
    dv1 <= dslot;
    if (dv1) dpix <= rq[6:0];
end

wire  [5:0] last = big ? 6'd16 : 6'd32;

always_ff @(posedge clk) begin
    rr_req <= 1'b0;
    late   <= 1'b0;
    outst  <= outst + 3'(rr_req) - 3'(rr_rdy);
    if (rr_rdy && kill != 3'd0) kill <= kill - 3'd1;
    if (rr_gnt) waitg <= 1'b0;

    if (rv1) begin
        if (st == LOAD || st == LOADW) begin
            if (rn1[0]) x0[9:8] <= rq[1:0]; else x0[7:0] <= rq;
        end else if (st == LOOK || st == LOOKW) begin
            case (rn1[1:0])
                2'd0:    attr <= rq;
                2'd1:    code <= rq;
                2'd2:    tag0 <= rq;
                default: tag1 <= rq;
            endcase
        end else px[{rn1, 3'b000} +: 8] <= rq;
    end

    case (st)
        CLEAR: if (go) begin
            clr <= clr + 8'd1;
            if (clr == 8'hFF) st <= IDLE;
        end
        SAVE: if (go) begin
            n <= {3'd0, ~n[0]};
            if (n[0]) st <= crt ? LOAD : LOOK;
        end
        LOAD: if (go) begin
            n <= {3'd0, ~n[0]};
            if (n[0]) st <= LOADW;
        end
        LOADW: if (!rv1) st <= LOOK;
        LOOK: if (go) begin
            n <= n + 4'd1;
            if (n[1:0] == 2'd3) st <= LOOKW;
        end
        LOOKW: if (!rv1) st <= CMP;
        CMP: begin
            n     <= '0;
            asked <= '0;
            got   <= '0;
            wbyte <= '0;
            if ({tag0, tag1} != tag) begin
                if (pre && left == 4'd0) st <= IDLE;
                else begin
                    st <= MISS;
                    if (pre) left <= left - 4'd1;
                end
            end
            else if (pre) next_slot();
            else st <= READ;
        end
        MISS: begin
            if (asked < rows && !waitg && !rr_req && (asked - got) < 4'd2) begin
                rr_req  <= 1'b1;
                waitg   <= 1'b1;
                rr_addr <= big ? big_a : sml_a;
                asked   <= asked + 4'd1;
            end
            if (rdy) begin
                if (!bv[0] || (bv == 2'b01 && go && wbyte == 3'd7)) b0 <= rr_q; else b1 <= rr_q;
            end
            if (go && ewe) begin
                wbyte <= wbyte + 3'd1;
                if (got == rows) begin
                    if (wbyte[0]) begin
                        wbyte <= '0;
                        if (pre) next_slot(); else st <= READ;
                    end
                end
                else if (wbyte == 3'd7) begin
                    got <= got + 4'd1;
                    if (bv[1]) b0 <= b1;
                end
            end
            case ({rdy, go && bv[0] && got != rows && wbyte == 3'd7})
                2'b10:   bv <= {bv[0], 1'b1};
                2'b01:   bv <= {1'b0, bv[1]};
                default: ;
            endcase
        end
        READ: if (go) begin
            n <= n + 4'd1;
            if (n == rows - 4'd1) st <= READW;
        end
        READW: begin
            cnt <= '0;
            wx  <= big ? {slot, 4'd0} - {6'd0, x0[3:0]} : {1'b0, slot, 3'd0} - {7'd0, x0[2:0]};
            if (!rv1) st <= DRAW;
        end
        DRAW: if (go) begin
            cnt <= cnt + 5'd1;
            wx  <= wx + 10'd1;
            if (cnt == (big ? 5'd15 : 5'd7)) next_slot();
        end
        default: ;
    endcase

    if (start && st != CLEAR) begin
        late  <= st != IDLE && !pre;
        st    <= !en ? IDLE : save ? SAVE : crt ? LOAD : LOOK;
        pre   <= 1'b0;
        slot  <= '0;
        n     <= '0;
        bv    <= '0;
        my    <= my_line;
        x0    <= sx;
        left  <= 4'd6;
        kill  <= outst + 3'(rr_req) - 3'(rr_rdy);
    end
    if (reset) begin
        st    <= CLEAR;
        clr   <= '0;
        waitg <= 1'b0;
        kill  <= '0;
        outst <= '0;
        bv    <= '0;
    end
end

task automatic next_slot();
    n <= '0;
    if (slot != last) begin
        slot <= slot + 6'd1;
        st   <= LOOK;
    end else if (!pre) begin
        pre  <= 1'b1;
        slot <= '0;
        my   <= my_pre;
        st   <= LOOK;
    end else st <= IDLE;
endtask

endmodule
