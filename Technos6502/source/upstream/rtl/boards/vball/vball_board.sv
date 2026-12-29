//============================================================================
//  vball_board - U.S. Championship V'ball (TA-0025)
//  Copyright (C) 2026 Rodimus
//
//  Based on MAME technos/vball.cpp (copyright-holders: Paul Hampson)
//
//  RAM pool: 0 work RAM, 1 sprites, 3 sound RAM, 4 tile map
//============================================================================
module vball_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic [63:0] in_ports,
    input  logic        ce_fm,          // 3.579545 MHz
    input  logic        ce_oki,         // 1.056 MHz

    output chip_pool_pkg::t65_i_t t65_0_i,
    input  chip_pool_pkg::t65_o_t t65_0_o,
    output chip_pool_pkg::z80_i_t z80_0_i,
    input  chip_pool_pkg::z80_o_t z80_0_o,
    output chip_pool_pkg::ym2151_i_t ym2151_0_i,
    input  chip_pool_pkg::ym2151_o_t ym2151_0_o,
    output chip_pool_pkg::okim6295_i_t okim6295_0_i,
    input  chip_pool_pkg::okim6295_o_t okim6295_0_o,

    output logic [17:0] rom1_a,
    input  logic  [7:0] rom1_d,
    output logic        ddr_byte_en,
    output logic [24:0] ddr_byte_addr,
    input  logic  [7:0] ddr_byte_q,
    input  logic        ddr_byte_rdy,

    output ram_pool_pkg::pram_i_t [5:0] pr_i,        // port A; port B of 0
    input  ram_pool_pkg::pram_o_t [5:0] pr_o,

    output ks_pkg::vid_i_t vid_i,
    input  ks_pkg::vid_o_t vid_o,

    output logic signed [15:0] audio,

    input  logic [15:0] hs_address,
    input  logic  [7:0] hs_data_in,
    output logic  [7:0] hs_data_out,
    input  logic        hs_write,
    input  logic        hs_access
);

wire run = !pause;

// ------------------------------------------------------------------ main CPU, 2 MHz
logic [4:0] div;
wire        ce = run && div == 5'd23;
always_ff @(posedge clk) if (reset) div <= '0; else if (run) div <= div == 5'd23 ? 5'd0 : div + 5'd1;
wire [15:0] ma  = t65_0_o.a;
wire  [7:0] md  = t65_0_o.dout;
wire        mwr = ce && !t65_0_o.rw;
wire        mrd = ce && t65_0_o.rw;
logic [7:0] mq;
logic       irq, nmi;
assign t65_0_i.res_n  = !reset;
assign t65_0_i.enable = ce;
assign t65_0_i.rdy    = 1'b1;
assign t65_0_i.irq_n  = !irq;
assign t65_0_i.nmi_n  = !nmi;
assign t65_0_i.di     = mq;

wire cs_ram = ma[15:11] == 5'd0;
wire cs_spr = ma[15:8]  == 8'h08;
wire cs_io  = ma[15:4]  == 12'h100;
wire cs_vid = ma[15:13] == 3'b001;
logic [7:0] hi, ctl, sxl, syl, latch, m_rom, s_rom;
logic       snd_nmi;
wire        snd_rd;

// interrupt every 8 lines of the picture, 16 dots before its third line: 30 a frame (1.72 kHz measured on a board)
always_ff @(posedge clk) begin
    if (vid_o.pph == 3'd0 && vid_o.hc == 9'd368 && vid_o.idx < 9'd240 && vid_o.idx[2:0] == 3'd1) irq <= 1'b1;
    if (vid_o.line_start && vid_o.idx == 9'd240) nmi <= 1'b1;
    if (snd_rd) snd_nmi <= 1'b0;
    if (mwr && cs_io) case (ma[3:0])
        4'h8:    hi  <= md;
        4'h9:    ctl <= md;
        4'hA:    nmi <= 1'b0;
        4'hB:    irq <= 1'b0;
        4'hC:    sxl <= md;
        4'hD:    begin latch <= md; snd_nmi <= 1'b1; end
        4'hE:    syl <= md;
        default: ;
    endcase
    if (reset) begin
        {irq, nmi, snd_nmi} <= '0;
        hi <= 8'h01;
        {ctl, sxl, syl, latch} <= '0;
    end
end
assign vid_i.flip = !hi[0];
assign vid_i.bank = !ctl[5];
assign vid_i.tpal = hi[4:2];
assign vid_i.spal = hi[7:5];
assign vid_i.sx   = {1'b0, hi[1], sxl} + 10'd4;
assign vid_i.sy   = {ctl[6], syl};

always_comb begin
    if      (ma[15] || ma[14]) mq = m_rom;
    else if (cs_ram)           mq = pr_o[0].a_q;
    else if (cs_spr)           mq = pr_o[1].a_q;
    else if (cs_vid)           mq = pr_o[4].a_q;
    else if (cs_io) case (ma[3:0])
        4'h0:    mq = in_ports[7:0];
        4'h1:    mq = in_ports[15:8];
        4'h2:    mq = {in_ports[23:20], vid_o.vblank, in_ports[18:16]};
        4'h3:    mq = in_ports[31:24];
        4'h4:    mq = in_ports[39:32];
        4'h5:    mq = in_ports[47:40];
        4'h6:    mq = in_ports[55:48];
        default: mq = 8'hFF;
    endcase
    else mq = 8'hFF;
end

// ------------------------------------------------------------------ sound CPU, Z80 at 3.579545 MHz
wire [15:0] za    = z80_0_o.a;
wire  [7:0] zdo   = z80_0_o.dout;
wire        zmem  = !z80_0_o.mreq_n && z80_0_o.rfsh_n;
wire        zwr   = zmem && !z80_0_o.wr_n;
wire        z_ram = za[15:11] == 5'b1000_0;
wire        z_ym  = za[15:1] == 15'h4400;
wire        z_oki = za[15:2] == 14'h2600;
logic       zwr_q;
always_ff @(posedge clk) zwr_q <= zwr;
assign snd_rd        = zmem && !z80_0_o.rd_n && za == 16'hA000;
assign z80_0_i.ce    = ce_fm && run;
assign z80_0_i.nmi_n = !snd_nmi;
assign z80_0_i.int_n = ym2151_0_o.irq_n;
assign z80_0_i.di    = !za[15] ? s_rom : z_ram ? pr_o[3].a_q : z_ym ? ym2151_0_o.dout : z_oki ? okim6295_0_o.dout : za == 16'hA000 ? latch : 8'hFF;

assign ym2151_0_i.rst  = reset;
assign ym2151_0_i.ce   = ce_fm && run;
assign ym2151_0_i.cs_n = !(zwr && z_ym);
assign ym2151_0_i.we_n = !(zwr && z_ym);
assign ym2151_0_i.rd_n = 1'b1;
assign ym2151_0_i.a0   = za[0];
assign ym2151_0_i.din  = zdo;
assign ym2151_0_i.ic_n = 1'b1;

assign okim6295_0_i.reset    = reset;
assign okim6295_0_i.cen      = ce_oki && run;
assign okim6295_0_i.pin7     = 1'b1;
assign okim6295_0_i.vrst     = 1'b0;
assign okim6295_0_i.wr       = zwr && !zwr_q && z_oki;
assign okim6295_0_i.din      = zdo;
assign okim6295_0_i.rom_data = ddr_byte_q;
assign okim6295_0_i.rom_ok   = ddr_byte_rdy;
assign ddr_byte_en   = okim6295_0_o.rom_rd;
assign ddr_byte_addr = {7'h06, okim6295_0_o.rom_addr};

// ------------------------------------------------------------------ program ROM port: one slot per CPU in turn
logic [1:0] slot, slot_q;

always_ff @(posedge clk) begin
    slot   <= slot == 2'd1 ? 2'd0 : slot + 2'd1;
    slot_q <= slot;
    case (slot_q)
        2'd0:    m_rom <= rom1_d;
        2'd1:    s_rom <= rom1_d;
        default: ;
    endcase
    if (reset) slot <= '0;
end
always_comb case (slot)
    2'd0: rom1_a = ma[15] ? {2'b00, ma} : {3'b000, ctl[0], ma[13:0]};
    default: rom1_a = {3'b010, za[14:0]};
endcase

// one speaker: YM2151 0.60 (both sides halved), MSM6295 1.0
wire signed [16:0] fm    = {ym2151_0_o.left[15], ym2151_0_o.left} + {ym2151_0_o.right[15], ym2151_0_o.right};
wire signed [25:0] fm_g  = fm * 9'sd77;
logic signed [18:0] mix;
always_ff @(posedge clk) mix <= {fm_g[25], fm_g[25:8]} + $signed(okim6295_0_o.sample[19:1]);
always_ff @(posedge clk) audio <= mix > 19'sd32767 ? 16'sd32767 : mix < -19'sd32768 ? -16'sd32768 : mix[15:0];

// ------------------------------------------------------------------ RAM pool
always_comb begin
    pr_i = '0;
    pr_i[0].a_addr = {5'd0, ma[10:0]};
    pr_i[0].a_d    = md;
    pr_i[0].a_we   = mwr && cs_ram;
    pr_i[0].b_addr = {3'd0, hs_address[12:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_access && hs_write;
    pr_i[1].a_addr = {8'd0, ma[7:0]};
    pr_i[1].a_d    = md;
    pr_i[1].a_we   = mwr && cs_spr;
    pr_i[3].a_addr = {5'd0, za[10:0]};
    pr_i[3].a_d    = zdo;
    pr_i[3].a_we   = zwr && z_ram;
    pr_i[4].a_addr = {3'd0, ma[12:0]};
    pr_i[4].a_d    = md;
    pr_i[4].a_we   = mwr && cs_vid;
end
assign hs_data_out = pr_o[0].b_q;

endmodule
