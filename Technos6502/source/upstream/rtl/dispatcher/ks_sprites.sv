//============================================================================
//  ks_sprites - 16x16 and 16x32 sprites of the Renegade, Super Dodge Ball and V'ball boards, graphics in DDR3
//  Copyright (C) 2026 Rodimus
//============================================================================
module ks_sprites
(
    input  logic        clk,
    input  logic        reset,
    input  logic        en,
    input  logic        big,            // Renegade: 3 planes, 12-bit code, 2-bit colour, 96 entries; else 4 planes, 64 entries
    input  logic        xofs,           // one dot to the right (V'ball)
    input  logic [24:0] base,

    input  logic        start,
    input  logic  [7:0] line,
    input  logic        wbank,
    input  logic        step,           // every second clock: list address in the clock before it, data with it
    input  logic        dslot,
    input  logic  [7:0] dx,
    output logic  [6:0] dpix,
    output logic        late,

    output logic        rr_req,
    output logic [24:0] rr_addr,
    input  logic        rr_gnt,
    input  logic        rr_rdy,
    input  logic [63:0] rr_q,

    output logic  [8:0] la,             // sprite list
    input  logic  [7:0] lq,
    output logic  [8:0] wa,             // line buffer write
    output logic  [7:0] wd,
    output logic        wwe,
    output logic  [8:0] da,             // line buffer read / clear
    output logic        dwe,
    input  logic  [7:0] dq
);

typedef enum logic [2:0] { S_IDLE, S_PRE, S_Y, S_ATTR, S_LO, S_X, S_PUSH } sc_t;
sc_t         sc;
logic  [6:0] ent;
logic  [1:0] lb;
logic  [7:0] dy, attr, lo, x;
assign la = {ent, lb};

wire         hit  = dy[7:4] == 4'h0 || (lq[7] && dy[7:4] == 4'hF);
wire         upper = dy[7:4] == 4'hF;
wire  [11:0] code = {big ? attr[3:0] : {1'b0, attr[2:0]}, lo[7:1], attr[7] ? !upper : lo[0]};
wire   [7:0] x1   = x + {7'd0, xofs};
wire   [8:0] sx   = {x1 > 8'd248, x1};
wire         last = ent == (big ? 7'd95 : 7'd63);

// pieces: {code, line in tile, x, flip, colour}
localparam int PW = 12 + 4 + 9 + 1 + 3;
(* ramstyle = "logic" *) logic [PW-1:0] pf [0:7];
logic  [2:0] pw, pr;
logic  [3:0] pn;
wire  [PW-1:0] pin = {code, dy[3:0], sx, big ? attr[6] : !attr[6], big ? {1'b0, attr[5:4]} : attr[5:3]};
logic [PW-1:0] plast;
logic          plast_v;
wire         ppush = sc == S_PUSH && step && !pn[3] && !(plast_v && plast == pin);     // a repeat changes nothing
logic        ppop;

always_ff @(posedge clk) begin
    if (step) case (sc)
        S_PRE:  sc <= S_Y;               // the first address needs its own list clock
        S_Y:    begin dy <= line - (8'd240 - lq); lb <= 2'd1; sc <= S_ATTR; end
        S_ATTR: begin
            attr <= lq;
            if (hit) begin lb <= 2'd2; sc <= S_LO; end else advance();
        end
        S_LO:   begin lo <= lq; lb <= 2'd3; sc <= S_X; end
        S_X:    begin x <= lq; sc <= S_PUSH; end
        S_PUSH: if (!pn[3]) advance();
        default: ;
    endcase
    if (start) begin
        ent <= '0;
        lb  <= '0;
        sc  <= en ? S_PRE : S_IDLE;
    end
    if (reset) sc <= S_IDLE;
end

task automatic advance();
    ent <= ent + 7'd1;
    lb  <= 2'd0;
    sc  <= last ? S_IDLE : S_Y;
endtask

// ------------------------------------------------------------------ graphics rows: 4 pixels each, Renegade two per 4 pixels
wire [PW-1:0] ph = pf[pr];
wire  [11:0] h_code = ph[28:17];
wire   [3:0] h_fy   = ph[16:13];
wire   [8:0] h_x    = ph[12:4];
wire         h_fx   = ph[3];
logic  [1:0] col;
logic        half;
logic        waitg;
wire   [8:0] cx     = h_x + {5'd0, h_fx ? ~col : col, 2'b00};
wire   [8:0] cx3    = cx + 9'd3;
wire         off    = cx[8] && cx3[8];
wire  [24:0] big_a  = base + {7'd0, h_code[11:10], 16'd0} + {8'd0, h_code[11:10], 15'd0} +
                      (half ? 25'h08000 + {9'd0, h_code[9:8], 14'd0} : {10'd0, h_code[9], 14'd0}) +
                      {11'd0, h_code[7:0], col, h_fy[3], 3'b000};
wire  [24:0] sml_a  = base + {6'd0, h_code, col, h_fy[3:2], 3'b000};

// {live, half, nibble, x, flip, line, colour} per read in flight; results wait for the writer
(* ramstyle = "logic" *) logic [18:0] mf [0:3];
(* ramstyle = "logic" *) logic [15:0] rf_d [0:3];
(* ramstyle = "logic" *) logic [12:0] rf_m [0:3];
logic  [3:0] ml;
logic  [1:0] mw, mr;
logic  [1:0] rw, rr;
logic  [2:0] rn, credit;
logic  [3:0] pa;
wire         ask    = pn != 4'd0 && !waitg && !rr_req && (off || credit != 3'd4);
wire         col_ok = off || !big || half;
wire  [18:0] mh     = mf[mr];
wire   [7:0] rbyte  = rr_q[{mh[5:3], 3'b000} +: 8];
wire  [15:0] rsel   = big ? {4'd0, pa, rbyte} : rr_q[{mh[4:3], 4'b0000} +: 16];
wire         rgood  = rr_rdy && ml[mr] && !start;
wire         rpush  = rgood && (!big || mh[17]);
logic  [1:0] pc;
wire  [12:0] wm     = rf_m[rr];
wire  [15:0] wrow   = rf_d[rr];
wire   [1:0] pb     = wm[3] ? ~pc : pc;
wire   [3:0] pix    = big ? {1'b0, wrow[{2'b10, pb}], wrow[{2'b01, pb}], wrow[{2'b00, pb}]}
                          : {wrow[{2'b11, pb}], wrow[{2'b10, pb}], wrow[{2'b01, pb}], wrow[{2'b00, pb}]};
wire   [8:0] wpx    = wm[12:4] + {7'd0, pc};
wire         wbusy  = rn != 3'd0;
wire         rpop   = wbusy && pc == 2'd3;
assign ppop = ask && col_ok && col == 2'd3;
assign wa   = {wbank, wpx[7:0]};
assign wd   = {1'b0, wm[2:0], pix};
assign wwe  = wbusy && !wpx[8] && pix != 4'd0;

always_ff @(posedge clk) begin
    rr_req <= 1'b0;
    late   <= 1'b0;
    if (rr_gnt) waitg <= 1'b0;
    if (ppush) begin
        pf[pw]  <= pin;
        pw      <= pw + 3'd1;
        plast   <= pin;
        plast_v <= 1'b1;
    end
    if (ppop) pr <= pr + 3'd1;
    pn <= pn + 4'(ppush) - 4'(ppop);
    if (ask) begin
        if (col_ok) begin
            col  <= col + 2'd1;
            half <= 1'b0;
        end else half <= 1'b1;
        if (!off) begin
            rr_req  <= 1'b1;
            waitg   <= 1'b1;
            rr_addr <= big ? big_a : sml_a;
            mf[mw]  <= {1'b0, half, h_code[8], cx, h_fx, h_fy[2:0], ph[2:0]};
            ml[mw]  <= 1'b1;
            mw      <= mw + 2'd1;
        end
    end
    if (rr_rdy) mr <= mr + 2'd1;
    if (rgood && !mh[17]) pa <= mh[16] ? rbyte[7:4] : rbyte[3:0];
    if (rpush) begin
        rf_d[rw] <= rsel;
        rf_m[rw] <= {mh[15:7], mh[6], mh[2:0]};
        rw       <= rw + 2'd1;
    end
    rn     <= rn + 3'(rpush) - 3'(rpop);
    credit <= credit + 3'(ask && !off) - 3'(rpop) - 3'(rr_rdy && !rpush);
    if (wbusy) pc <= pc + 2'd1;
    if (rpop) rr <= rr + 2'd1;

    if (start) begin
        late <= sc != S_IDLE || pn != 4'd0 || credit != 3'd0;
        {pn, pr, pw, col, half, pc, rn, rw, rr} <= '0;
        ml     <= '0;
        plast_v <= 1'b0;
        credit <= credit - rn - 3'(rr_rdy) + 3'(ask && !off);
    end
    if (reset) begin
        {pn, pr, pw, col, half, pc, rn, rw, rr, mw, mr, credit} <= '0;
        ml    <= '0;
        waitg <= 1'b0;
    end
end

logic dv1;
assign da  = {~wbank, dx};
assign dwe = dv1;
always_ff @(posedge clk) begin
    dv1 <= dslot;
    if (dv1) dpix <= dq[6:0];
end

endmodule
