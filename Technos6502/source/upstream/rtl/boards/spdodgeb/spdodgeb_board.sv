//============================================================================
//  spdodgeb_board - Super Dodge Ball / Nekketsu Koukou Dodgeball Bu
//  Copyright (C) 2026 Rodimus
//
//  Based on MAME technos/spdodgeb.cpp (copyright-holders: Paul Hampson, Nicola Salmoria)
//
//  RAM pool: 0 work RAM, 1 sprites, 2 3 sound RAM, 4 tile map
//============================================================================
module spdodgeb_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic [63:0] in_ports,

    output chip_pool_pkg::t65_i_t t65_0_i,
    input  chip_pool_pkg::t65_o_t t65_0_o,
    output chip_pool_pkg::m6809_i_t m6809_0_i,
    input  chip_pool_pkg::m6809_o_t m6809_0_o,
    output chip_pool_pkg::ym3526_i_t ym3526_0_i,
    input  chip_pool_pkg::ym3526_o_t ym3526_0_o,
    output chip_pool_pkg::m680x_i_t m680x_0_i,
    input  chip_pool_pkg::m680x_o_t m680x_0_o,
    output chip_pool_pkg::msm5205_i_t msm5205_0_i,
    input  chip_pool_pkg::msm5205_o_t msm5205_0_o,
    output chip_pool_pkg::msm5205_i_t msm5205_1_i,
    input  chip_pool_pkg::msm5205_o_t msm5205_1_o,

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
// ------------------------------------------------------------------ sound CPU, 6809 at 1.5 MHz
logic [4:0] sdiv;
always_ff @(posedge clk) if (reset) sdiv <= '0; else if (run) sdiv <= sdiv + 5'd1;
wire [15:0] sa    = m6809_0_o.a;
wire  [7:0] sdo   = m6809_0_o.dout;
wire        s_end = run && sdiv == 5'd30 && m6809_0_o.drive;
wire        s_wr  = s_end && !m6809_0_o.rw;
wire        s_rd  = s_end && m6809_0_o.rw;
logic [7:0] sq, sq_r;
logic       snd_irq;
wire        cs_ym = sa[15:1] == 15'h1400;
always_ff @(posedge clk) sq_r <= sq;
assign m6809_0_i.reset_n   = !reset;
assign m6809_0_i.halt_n    = 1'b1;
assign m6809_0_i.cen4      = 1'b0;
assign m6809_0_i.e         = sdiv[4];
assign m6809_0_i.q         = sdiv[4] ^ sdiv[3];
assign m6809_0_i.nmi_n     = 1'b1;
assign m6809_0_i.firq_n    = ym3526_0_o.irq_n;
assign m6809_0_i.irq_n     = !snd_irq;
assign m6809_0_i.mrdy      = 1'b1;
assign m6809_0_i.dmabreq_n = 1'b1;
assign m6809_0_i.tsc       = 1'b0;
assign m6809_0_i.d         = sq_r;

logic [3:0] ym_div;
always_ff @(posedge clk) if (reset) ym_div <= '0; else if (run) ym_div <= ym_div + 4'd1;
assign ym3526_0_i.rst  = reset;
assign ym3526_0_i.ce   = run && ym_div == 4'd15;
assign ym3526_0_i.cs_n = !(s_wr && cs_ym);
assign ym3526_0_i.we_n = !(s_wr && cs_ym);
assign ym3526_0_i.rd_n = 1'b1;
assign ym3526_0_i.a0   = sa[0];
assign ym3526_0_i.din  = sdo;
assign ym3526_0_i.ic_n = 1'b1;
assign ym3526_0_i.opl2 = 1'b1;
assign ym3526_0_i.mem_ack = 1'b0;
assign ym3526_0_i.mem_rd = 8'd0;
assign ym3526_0_i.kb_in = 8'd0;
assign ym3526_0_i.io_in = 4'd0;


wire cs_ram = ma[15:12] == 4'h0;
wire cs_spr = ma[15:8]  == 8'h10;
wire cs_vid = ma[15:12] == 4'h2;
wire cs_io  = ma[15:3]  == 13'h0600;
logic [7:0] sxl, ctl, latch, m_rom, s_rom, c_rom, c_latch;
logic       busy;
logic [7:0] mcu_in [0:4];

// interrupt every 8 lines of the picture, 16 dots before its third line
always_ff @(posedge clk) begin
    if (vid_o.pph == 3'd0 && vid_o.hc == 9'd368 && vid_o.idx < 9'd240 && vid_o.idx[2:0] == 3'd1) irq <= 1'b1;
    if (vid_o.line_start && vid_o.idx == 9'd240) nmi <= 1'b1;
    if (s_rd && sa == 16'h1000) snd_irq <= 1'b0;
    if (mwr && cs_io) case (ma[2:0])
        3'd0:    nmi <= 1'b0;
        3'd1:    irq <= 1'b0;
        3'd2:    begin latch <= md; snd_irq <= 1'b1; end
        3'd4:    sxl <= md;
        3'd6:    ctl <= md;
        default: ;
    endcase
    if (mwr && ma == 16'h3800) c_latch <= md;
    if (reset) begin
        {irq, nmi, snd_irq} <= '0;
        ctl <= 8'h02;
        {sxl, latch, c_latch} <= '0;
    end
end
assign vid_i.flip = ctl[0];
assign vid_i.bank = 1'b0;
assign vid_i.tpal = {1'b0, ctl[5:4]};
assign vid_i.spal = {1'b0, ctl[7:6]};
assign vid_i.sx   = {1'b0, ctl[2], sxl} + 10'd5;
assign vid_i.sy   = '0;

always_comb begin
    if      (ma[15] || ma[14])  mq = m_rom;
    else if (cs_ram)            mq = pr_o[0].a_q;
    else if (cs_vid)            mq = pr_o[4].a_q;
    else if (ma == 16'h3000)    mq = {in_ports[7:2], busy, vid_o.vblank};
    else if (ma == 16'h3001)    mq = in_ports[15:8];
    else if (ma[15:3] == 13'h0700 && ma[2:0] != 3'd0 && ma[2:0] < 3'd6) mq = mcu_in[ma[2:0] - 3'd1];
    else                        mq = 8'hFF;
end

// ------------------------------------------------------------------ input MCU HD63701Y0, 4 MHz
logic [3:0] cdiv;
logic [7:0] c_nmi, cq_r;
wire [15:0] ca    = m680x_0_o.a;
wire        c_end = m680x_0_i.cen4 && m680x_0_o.e && !m680x_0_o.q;
assign busy = m680x_0_o.p5_out[7] | !m680x_0_o.p5_ddr[7];
always_ff @(posedge clk) begin
    if (run) cdiv <= cdiv == 4'd11 ? 4'd0 : cdiv + 4'd1;
    if (c_nmi != 8'd0) c_nmi <= c_nmi - 8'd1;
    if (mwr && ma == 16'h3005) c_nmi <= '1;
    cq_r <= ca == 16'h8080 ? c_latch : 8'hFF;
    if (c_end && m680x_0_o.x_cs && !m680x_0_o.rw && ca[15:3] == 13'h1010 && ca[2:0] != 3'd0 && ca[2:0] < 3'd6)
        mcu_in[ca[2:0] - 3'd1] <= m680x_0_o.dout;
    if (reset) begin
        cdiv  <= '0;
        c_nmi <= '0;
        for (int k = 0; k < 5; k = k + 1) mcu_in[k] <= '0;
    end
end
assign m680x_0_i.reset_n = !reset;
assign m680x_0_i.halt_n  = 1'b1;
assign m680x_0_i.mr      = 1'b1;
assign m680x_0_i.re      = 1'b1;
assign m680x_0_i.irq_n   = 1'b1;
assign m680x_0_i.nmi_n   = c_nmi == 8'd0;
assign m680x_0_i.irq2_n  = 1'b1;
assign m680x_0_i.is3_n   = 1'b1;
assign m680x_0_i.tin     = 1'b1;
assign m680x_0_i.cen4    = run && cdiv == 4'd11;
assign m680x_0_i.d       = cq_r;
assign m680x_0_i.rom_d   = c_rom;
assign m680x_0_i.p1_in   = 8'hFF;
assign m680x_0_i.p2_in   = in_ports[23:16];
assign m680x_0_i.p3_in   = 8'hFF;
assign m680x_0_i.p4_in   = 8'hFF;
assign m680x_0_i.p5_in   = {2'b11, in_ports[37:32]};
assign m680x_0_i.p6_in   = in_ports[31:24];
assign m680x_0_i.p7_in   = 8'hFF;

always_comb begin
    if      (sa[15])            sq = s_rom;
    else if (sa[15:12] == 4'd0) sq = sa[11] ? pr_o[3].a_q : pr_o[2].a_q;
    else if (sa == 16'h1000)    sq = latch;
    else                        sq = 8'hFF;
end

// ------------------------------------------------------------------ program ROM port: one slot per CPU in turn
logic [1:0] slot, slot_q;

always_ff @(posedge clk) begin
    slot   <= slot == 2'd2 ? 2'd0 : slot + 2'd1;
    slot_q <= slot;
    case (slot_q)
        2'd0:    m_rom <= rom1_d;
        2'd1:    s_rom <= rom1_d;
        2'd2:    c_rom <= rom1_d;
        default: ;
    endcase
    if (reset) slot <= '0;
end
always_comb case (slot)
    2'd0: rom1_a = ma[15] ? {2'b00, ma} : {3'b000, !ctl[1], ma[13:0]};
    2'd1: rom1_a = {3'b010, sa[14:0]};
    default: rom1_a = {4'b0110, m680x_0_o.rom_a};
endcase

// ------------------------------------------------------------------ two MSM5205 at 384 kHz / 48
logic [12:0]      vck;
logic             vck_t, step, bsel;
logic [1:0][15:0] pos, stop, fa;
logic [1:0] [7:0] fd;
logic [1:0]       have, arst;
logic [1:0] [3:0] nib, low;
assign ddr_byte_en   = 1'b1;
assign ddr_byte_addr = 25'h0180000 + {8'd0, bsel, pos[bsel]};
always_ff @(posedge clk) begin
    vck_t <= 1'b0;
    step  <= vck_t;
    if (run) begin
        vck   <= vck == 13'd5999 ? 13'd0 : vck + 13'd1;
        vck_t <= vck == 13'd5999;
    end
    if (ddr_byte_rdy) begin
        fa[bsel] <= pos[bsel];
        fd[bsel] <= ddr_byte_q;
        bsel     <= !bsel;
    end
    for (int k = 0; k < 2; k = k + 1) begin
        if (vck_t) begin
            if (pos[k] >= stop[k]) arst[k] <= 1'b1;
            else if (have[k]) begin
                nib[k]  <= low[k];
                have[k] <= 1'b0;
            end else if (fa[k] == pos[k]) begin
                {nib[k], low[k]} <= fd[k];
                have[k] <= 1'b1;
                pos[k]  <= pos[k] + 16'd1;
            end
        end
    end
    if (s_wr && sa[15:3] == 13'h0700) case (sa[2:1])
        2'd0:    arst[sa[0]] <= 1'b0;
        2'd1:    stop[sa[0]] <= {sdo[6:0], 9'd0};
        2'd2:    pos[sa[0]]  <= {sdo[6:0], 9'd0};
        default: arst[sa[0]] <= 1'b1;
    endcase
    if (reset) begin
        {vck, vck_t, step, bsel, pos, stop, have, nib, low} <= '0;
        arst <= 2'b11;
        fa   <= '1;
    end
end
assign msm5205_0_i.step = step;
assign msm5205_0_i.rst  = arst[0];
assign msm5205_0_i.data = nib[0];
assign msm5205_1_i.step = step;
assign msm5205_1_i.rst  = arst[1];
assign msm5205_1_i.data = nib[1];

wire signed [12:0] ad  = {msm5205_0_o.signal[11], msm5205_0_o.signal} + {msm5205_1_o.signal[11], msm5205_1_o.signal};
wire signed [18:0] mix = {{3{ym3526_0_o.snd[15]}}, ym3526_0_o.snd} + {{4{ad[12]}}, ad, 2'b00};
always_ff @(posedge clk) audio <= mix > 19'sd32767 ? 16'sd32767 : mix < -19'sd32768 ? -16'sd32768 : mix[15:0];

// ------------------------------------------------------------------ RAM pool
always_comb begin
    pr_i = '0;
    pr_i[0].a_addr = {4'd0, ma[11:0]};
    pr_i[0].a_d    = md;
    pr_i[0].a_we   = mwr && cs_ram;
    pr_i[0].b_addr = {3'd0, hs_address[12:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_access && hs_write;
    pr_i[1].a_addr = {8'd0, ma[7:0]};
    pr_i[1].a_d    = md;
    pr_i[1].a_we   = mwr && cs_spr;
    pr_i[2].a_addr = {5'd0, sa[10:0]};
    pr_i[2].a_d    = sdo;
    pr_i[2].a_we   = s_wr && sa[15:11] == 5'd0;
    pr_i[3].a_addr = {5'd0, sa[10:0]};
    pr_i[3].a_d    = sdo;
    pr_i[3].a_we   = s_wr && sa[15:11] == 5'd1;
    pr_i[4].a_addr = {4'd0, ma[11:0]};
    pr_i[4].a_d    = md;
    pr_i[4].a_we   = mwr && cs_vid;
end
assign hs_data_out = pr_o[0].b_q;

endmodule
