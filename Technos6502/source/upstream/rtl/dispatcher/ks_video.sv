//============================================================================
//  ks_video - raster and picture of Renegade, Super Dodge Ball and U.S. Championship V'ball
//  Copyright (C) 2026 Rodimus
//
//  6 MHz dots, 384 x 272. Vertical counter 08-FF, then E8-FF; picture = 08-F7.
//  RAM pool port B: 1 sprite list and palette, 2 text map, 4 tile layer, 5 sprite line buffers
//============================================================================
module ks_video
(
    input  logic        clk,
    input  logic        reset,
    input  logic  [1:0] kind,           // 0 off, 1 Renegade, 2 Super Dodge Ball, 3 V'ball
    input  logic        crt_flip,
    input  logic  [3:0] h_adj, v_adj,
    input  ks_pkg::vid_i_t vi,
    output ks_pkg::vid_o_t vo,
    output logic        ce_pix,

    output logic  [1:0]       rr_req,
    output logic  [1:0][24:0] rr_addr,
    input  logic  [1:0]       rr_gnt,
    input  logic  [1:0]       rr_rdy,
    input  logic [63:0]       rr_q,

    output logic [17:0] rom_a,
    input  logic  [7:0] rom_d,

    output logic  [9:0] list_a,
    input  logic  [7:0] list_q,
    output logic [10:0] text_a,
    input  logic  [7:0] text_q,
    output logic [14:0] tile_a,
    output logic  [7:0] tile_d,
    output logic        tile_we,
    input  logic  [7:0] tile_q,
    output logic  [8:0] lw_a, lr_a,
    output logic  [7:0] lw_d,
    output logic        lw_we, lr_we,
    input  logic  [7:0] lr_q,

    output logic  [7:0] r, g, b,
    output logic        hs, vs, hblank, vblank,
    output logic  [1:0] late
);

localparam logic [17:0] CHARS    = 18'h18000;
localparam logic [17:0] SPD_PROM = 18'h1C000;
localparam logic [17:0] VB_PROM  = 18'h18000;

wire en   = kind != 2'd0;
wire ren  = kind == 2'd1;
wire spd  = kind == 2'd2;
wire vb   = kind == 2'd3;
wire flip = vi.flip ^ crt_flip;

logic [2:0] pph;
logic [8:0] hc, idx;
logic       start, bank;
wire        line_tick = pph == 3'd7 && hc == 9'd383;
assign ce_pix = pph == 3'd7;
always_ff @(posedge clk) begin
    start <= line_tick;
    if (line_tick) bank <= ~bank;
    if (reset) begin
        pph   <= '0;
        hc    <= '0;
        idx   <= '0;
        start <= 1'b0;
        bank  <= 1'b0;
    end else begin
        pph <= pph + 3'd1;
        if (pph == 3'd7) begin
            hc <= hc == 9'd383 ? 9'd0 : hc + 9'd1;
            if (hc == 9'd383) idx <= idx == 9'd271 ? 9'd0 : idx + 9'd1;
        end
    end
end
assign vo.pph        = pph;
assign vo.hc         = hc;
wire [8:0] idx_n = idx == 9'd271 ? 9'd0 : idx + 9'd1;
assign vo.idx        = idx_n;             // the CPU sees the line being drawn; it is shown one line later
assign vo.line_start = start;
assign vo.vblank     = idx_n >= 9'd240;

wire [7:0] vc    = idx   < 9'd248 ? idx[7:0] + 8'd8 : idx[7:0] - 8'd16;
wire [7:0] vc_n  = idx_n < 9'd248 ? idx_n[7:0] + 8'd8 : idx_n[7:0] - 8'd8;     // the blank lines lead into line 08
wire       dslot = pph == 3'd0 && !hc[8];
wire [7:0] dx    = hc[7:0] ^ {8{flip}};

logic [6:0] bg_p, spr_p;
ks_layer layer
(
    .clk(clk), .reset(reset), .en(en), .big(ren), .tall(vb), .bank(vi.bank), .base(25'h0080000),
    .start(start), .gflip(vi.flip), .crt(crt_flip), .raster(vc_n), .save(idx_n < 9'd240), .rline(vc_n), .sx(vi.sx), .sy(vi.sy),
    .wbank(bank), .dslot(dslot), .dx(dx), .dpix(bg_p), .late(late[0]),
    .rr_req(rr_req[0]), .rr_addr(rr_addr[0]), .rr_gnt(rr_gnt[0]), .rr_rdy(rr_rdy[0]), .rr_q(rr_q),
    .ra(tile_a), .rd(tile_d), .rwe(tile_we), .rq(tile_q)
);
logic [8:0] spr_a;
ks_sprites spr
(
    .clk(clk), .reset(reset), .en(en), .big(ren), .xofs(vb), .base(25'h0100000),
    .start(start), .line(vc_n ^ {8{flip}}), .wbank(bank), .step(pph[0]), .dslot(dslot), .dx(dx), .dpix(spr_p), .late(late[1]),
    .rr_req(rr_req[1]), .rr_addr(rr_addr[1]), .rr_gnt(rr_gnt[1]), .rr_rdy(rr_rdy[1]), .rr_q(rr_q),
    .la(spr_a), .lq(list_q), .wa(lw_a), .wd(lw_d), .wwe(lw_we), .da(lr_a), .dwe(lr_we), .dq(lr_q)
);

// Renegade text: the character of the next dot
wire  [7:0] tx = (hc == 9'd383 ? 8'd0 : hc[7:0] + 8'd1) ^ {8{flip}};
wire  [7:0] ty = (hc == 9'd383 ? vc_n : vc) ^ {8{flip}};
logic [7:0] t_code, t_attr, t_row;
logic [1:0] t_col;
logic       t_px;
assign text_a = {pph == 3'd4, ty[7:3], tx[7:3]};
always_ff @(posedge clk) begin
    if (pph == 3'd4) t_code <= text_q;
    if (pph == 3'd5) t_attr <= text_q;
    if (pph == 3'd7) begin
        t_row <= rom_d;
        t_col <= t_attr[7:6];
        t_px  <= tx[0];
    end
end
wire [2:0] t_pen = !ren ? 3'd0 : t_px ? {t_row[5], t_row[3], t_row[1]} : {t_row[4], t_row[2], t_row[0]};

logic [9:0] ci;
always_ff @(posedge clk) if (pph == 3'd2) begin
    if (t_pen != 3'd0)              ci <= {5'd0, t_col, t_pen};
    else if (spr_p[3:0] != 4'd0)    ci <= ren ? {5'b00100, spr_p[5:4], spr_p[2:0]} : spd ? {1'b1, vi.spal[1:0], spr_p} : {vi.spal, spr_p};
    else                            ci <= ren ? {4'b0011, bg_p[6:4], bg_p[2:0]} : spd ? {1'b0, vi.tpal[1:0], bg_p} : {vi.tpal, bg_p};
end
logic is_spr;
always_ff @(posedge clk) if (pph == 3'd2) is_spr <= spr_p[3:0] != 4'd0;

assign list_a = pph[0] ? {1'b1, pph == 3'd5, ci[7:0]} : {1'b0, spr_a};
always_comb begin
    if (ren)      rom_a = CHARS + {3'd0, t_attr[1:0], t_code, tx[2:1], ty[2:0]};
    else if (spd) rom_a = SPD_PROM + {7'd0, pph == 3'd5, ci};
    else          rom_a = VB_PROM + {5'd0, pph == 3'd5 ? 2'd2 : pph == 3'd4 ? 2'd1 : 2'd0, is_spr, ci};
end

function automatic logic [7:0] w4(input logic [3:0] v);
    w4 = (v[0] ? 8'h0E : 8'h00) + (v[1] ? 8'h1F : 8'h00) + (v[2] ? 8'h43 : 8'h00) + (v[3] ? 8'h8F : 8'h00);
endfunction

wire  [7:0] cq = ren ? list_q : rom_d;
logic [7:0] lo;
wire [8:0] hs_at = 9'd296 + {{5{h_adj[3]}}, h_adj};
wire [8:0] vs_at = 9'd254 + {{5{v_adj[3]}}, v_adj};
always_ff @(posedge clk) begin
    if (pph == 3'd4) lo <= cq;
    if (pph == 3'd5 && vb) lo[7:4] <= cq[3:0];
    if (pph == 3'd6) begin
        r      <= spd ? w4(lo[3:0]) : {2{lo[3:0]}};
        g      <= spd ? w4(lo[7:4]) : {2{lo[7:4]}};
        b      <= spd ? w4(cq[3:0]) : {2{cq[3:0]}};
        hblank <= hc[8];
        vblank <= idx >= 9'd240;
        hs     <= hc >= hs_at && hc < hs_at + 9'd28;
        if (hc == hs_at) vs <= idx >= vs_at && idx < vs_at + 9'd3;
    end
end

endmodule
