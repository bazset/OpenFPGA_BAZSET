//============================================================================
//  renegade_board - Renegade / Nekketsu Kouha Kunio-kun
//  Copyright (C) 2026 Rodimus
//
//  Based on MAME technos/renegade.cpp (copyright-holders: Phil Stroffolino, Carlos A. Lozano, Rob Rosenbrock)
//  Based on MAME shared/taito68705.cpp (copyright-holders: David Haywood, Vas Crabb)
//
//  RAM pool: 0 work RAM, 1 sprites 000 and palette 200, 2 text map, 4 tile map 0000 and sound RAM 4000
//============================================================================
module renegade_board
(
    input  logic        clk,
    input  logic        reset,
    input  logic        pause,
    input  logic [63:0] in_ports,
    input  logic        has_mcu,

    output chip_pool_pkg::t65_i_t t65_0_i,
    input  chip_pool_pkg::t65_o_t t65_0_o,
    output chip_pool_pkg::m6809_i_t m6809_0_i,
    input  chip_pool_pkg::m6809_o_t m6809_0_o,
    output chip_pool_pkg::ym3526_i_t ym3526_0_i,
    input  chip_pool_pkg::ym3526_o_t ym3526_0_o,
    output chip_pool_pkg::mc68705p3_i_t mc68705p3_0_i,
    input  chip_pool_pkg::mc68705p3_o_t mc68705p3_0_o,
    output chip_pool_pkg::msm5205_i_t msm5205_0_i,
    input  chip_pool_pkg::msm5205_o_t msm5205_0_o,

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

// ------------------------------------------------------------------ main CPU, 1.5 MHz
logic [4:0] div;
wire        ce = run && div == 5'd31;
always_ff @(posedge clk) if (reset) div <= '0; else if (run) div <= div == 5'd31 ? 5'd0 : div + 5'd1;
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
logic       ad_stop;
wire        cs_ym = sa[15:11] == 5'b0010_1;
always_ff @(posedge clk) sq_r <= sq;
assign m6809_0_i.reset_n   = !reset;
assign m6809_0_i.halt_n    = 1'b1;
assign m6809_0_i.cen4      = 1'b0;
assign m6809_0_i.e         = sdiv[4];
assign m6809_0_i.q         = sdiv[4] ^ sdiv[3];
assign m6809_0_i.nmi_n     = !ad_stop;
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
assign ym3526_0_i.opl2 = 1'b0;
assign ym3526_0_i.mem_ack = 1'b0;
assign ym3526_0_i.mem_rd = 8'd0;
assign ym3526_0_i.kb_in = 8'd0;
assign ym3526_0_i.io_in = 4'd0;


wire cs_ram = ma < 16'h1800;
wire cs_txt = ma[15:11] == 5'b0001_1;
wire cs_spr = ma[15:11] == 5'b0010_0;
wire cs_bg  = ma[15:11] == 5'b0010_1;
wire cs_pal = ma[15:9]  == 7'b0011_000;
wire cs_io  = ma[15:3]  == 13'h0700;
logic [9:0] sx;
logic       flip, bank;
logic [7:0] latch, m_rom, s_rom, m_bg, s_ram;

// 16 interrupts a frame: 16 lines apart, 24 around the end of the picture
wire irq_ln = vid_o.idx == 9'd263 || (vid_o.idx < 9'd240 && vid_o.idx[3:0] == 4'd15);
always_ff @(posedge clk) begin
    if (vid_o.line_start && irq_ln)              irq <= 1'b1;
    if (vid_o.line_start && vid_o.idx == 9'd240) nmi <= 1'b1;
    if (s_rd && sa[15:11] == 5'b0001_0)          snd_irq <= 1'b0;
    if (mwr && cs_io) case (ma[2:0])
        3'd0:    sx[7:0] <= md;
        3'd1:    sx[9:8] <= md[1:0];
        3'd2:    begin latch <= md; snd_irq <= 1'b1; end
        3'd3:    flip <= !md[0];
        3'd5:    bank <= md[0];
        3'd6:    nmi  <= 1'b0;
        3'd7:    irq  <= 1'b0;
        default: ;
    endcase
    if (reset) begin
        {irq, nmi, snd_irq, flip, bank} <= '0;
        sx    <= '0;
        latch <= '0;
    end
end
assign vid_i.flip = flip;
assign vid_i.bank = 1'b0;
assign vid_i.tpal = '0;
assign vid_i.spal = '0;
assign vid_i.sx   = sx + 10'd768;
assign vid_i.sy   = '0;

logic host_flag, mcu_flag;
logic [7:0] mcu_latch;
always_comb begin
    if      (ma[15] || ma[14]) mq = m_rom;
    else if (cs_ram)           mq = pr_o[0].a_q;
    else if (cs_txt)           mq = pr_o[2].a_q;
    else if (cs_spr || cs_pal) mq = pr_o[1].a_q;
    else if (cs_bg)            mq = m_bg;
    else if (cs_io) case (ma[2:0])
        3'd0:    mq = in_ports[7:0];
        3'd1:    mq = in_ports[15:8];
        3'd2:    mq = {in_ports[23], vid_o.vblank, has_mcu && !mcu_flag, has_mcu && !host_flag, in_ports[19:16]};
        3'd3:    mq = in_ports[31:24];
        3'd4:    mq = has_mcu ? mcu_latch : 8'hFF;
        default: mq = 8'h00;
    endcase
    else mq = 8'hFF;
end

// ------------------------------------------------------------------ MCU 68705P5, 3 MHz
logic [3:0] mdiv;
logic [7:0] host_latch, pb_q, pbd_q;
logic       latch_drv;
logic [5:0] mrst;
wire  [7:0] mpb   = mc68705p3_0_o.pb_out;
wire  [7:0] mpbd  = mc68705p3_0_o.pb_ddr;
wire        pb_ev = mpbd != pbd_q || ((mpb ^ pb_q) & mpbd) != 8'd0;
wire  [7:0] pa_v  = mc68705p3_0_o.pa_out & (latch_drv ? host_latch : 8'hFF);
always_ff @(posedge clk) begin
    if (run) mdiv <= mdiv + 4'd1;
    if (mrst != 6'd0) mrst <= mrst - 6'd1;
    if (mrd && ma == 16'h3805) mrst <= '1;
    if (mwr && ma == 16'h3804) begin
        host_latch <= md;
        host_flag  <= 1'b1;
    end
    if (mrd && ma == 16'h3804) mcu_flag <= 1'b0;
    if (pb_ev) begin
        pbd_q     <= mpbd;
        pb_q      <= mpb;
        latch_drv <= !mpb[1];
        if (mpb[1] && !pb_q[1]) host_flag <= 1'b0;
        if (!mpb[2]) begin
            mcu_flag <= 1'b1;
            if (pb_q[2]) mcu_latch <= pa_v;
        end
    end
    if (reset || mrst != 6'd0) begin
        {host_flag, mcu_flag, latch_drv} <= '0;
        host_latch <= 8'hFF;
        mcu_latch  <= 8'hFF;
        pb_q       <= 8'hFF;
        pbd_q      <= 8'h00;
    end
    if (reset) begin
        mrst <= '0;
        mdiv <= '0;
    end
end
assign mc68705p3_0_i.reset    = reset || !has_mcu || mrst != 6'd0;
assign mc68705p3_0_i.ce_4m    = run && mdiv == 4'd15;
assign mc68705p3_0_i.irq_n    = !host_flag;
assign mc68705p3_0_i.pa_in    = latch_drv ? host_latch : 8'hFF;
assign mc68705p3_0_i.pb_in    = 8'hFF;
assign mc68705p3_0_i.pc_in    = {6'b111111, !mcu_flag, host_flag};
assign mc68705p3_0_i.rom_wr   = 1'b0;
assign mc68705p3_0_i.rom_addr = '0;
assign mc68705p3_0_i.rom_data = '0;
assign mc68705p3_0_i.pd_in    = 8'hFF;
assign mc68705p3_0_i.an_in    = '1;

always_comb begin
    if      (sa[15])                 sq = s_rom;
    else if (sa[15:12] == 4'd0)      sq = s_ram;
    else if (sa[15:11] == 5'b0001_0) sq = latch;
    else if (cs_ym)                  sq = ym3526_0_o.dout;
    else                             sq = 8'hFF;
end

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
    2'd0: rom1_a = ma[15] ? {2'b00, ma} : {3'b000, bank, ma[13:0]};
    default: rom1_a = {3'b010, sa[14:0]};
endcase

// ------------------------------------------------------------------ MSM5205 at 375 kHz, / 48 or / 96
logic [13:0] vck, cnt;
logic        vck_t, step, slow;
logic  [3:0] nib;
logic  [2:0] cs;
logic  [1:0] page;
wire  [13:0] vck_top = slow ? 14'd12287 : 14'd6143;
wire   [1:0] chip = cs == 3'b110 ? 2'd0 : cs == 3'b101 ? 2'd1 : 2'd2;
assign ddr_byte_en   = 1'b1;
assign ddr_byte_addr = 25'h0180000 + {8'd0, chip, page, cnt[13:1]};
always_ff @(posedge clk) begin
    vck_t <= 1'b0;
    step  <= vck_t;
    if (run) begin
        vck   <= vck >= vck_top ? 14'd0 : vck + 14'd1;
        vck_t <= vck >= vck_top;
    end
    if (vck_t && !ad_stop) begin
        cnt <= cnt + 14'd1;
        nib <= cnt[0] ? ddr_byte_q[3:0] : ddr_byte_q[7:4];
        if (cnt == '1) ad_stop <= 1'b1;
    end
    if (s_wr) case (sa[15:11])
        5'b0001_1: ad_stop <= 1'b0;
        5'b0010_0: begin {slow, cs, page} <= {!sdo[5], sdo[4:0]}; cnt <= '0; end
        5'b0011_0: ad_stop <= 1'b1;
        default: ;
    endcase
    if (reset) begin
        {vck, vck_t, step, cnt, nib, slow, cs, page} <= '0;
        ad_stop <= 1'b1;
    end
end
assign msm5205_0_i.step = step;
assign msm5205_0_i.rst  = ad_stop;
assign msm5205_0_i.data = nib;

wire signed [18:0] mix = {{3{ym3526_0_o.snd[15]}}, ym3526_0_o.snd} + {{4{msm5205_0_o.signal[11]}}, msm5205_0_o.signal, 3'b000};
always_ff @(posedge clk) audio <= mix > 19'sd32767 ? 16'sd32767 : mix < -19'sd32768 ? -16'sd32768 : mix[15:0];

// ------------------------------------------------------------------ RAM pool
logic half;
always_ff @(posedge clk) begin
    half <= !half;
    if (half) m_bg <= pr_o[4].a_q; else s_ram <= pr_o[4].a_q;
end
logic bg_we, sr_we;
always_ff @(posedge clk) begin
    if (mwr && cs_bg) bg_we <= 1'b1; else if (!half) bg_we <= 1'b0;
    if (s_wr && sa[15:12] == 4'd0) sr_we <= 1'b1; else if (half) sr_we <= 1'b0;
end
// the CPUs' address and data change right after the write strobe
logic [10:0] w_ma, h_ma;
logic [11:0] w_sa, h_sa;
logic  [7:0] w_md, w_sd, h_md, h_sd;
always_ff @(posedge clk) begin
    if (mwr) begin h_ma <= ma[10:0]; h_md <= md; end
    if (s_wr) begin h_sa <= sa[11:0]; h_sd <= sdo; end
end
assign w_ma = bg_we ? h_ma : ma[10:0];
assign w_md = h_md;
assign w_sa = sr_we ? h_sa : sa[11:0];
assign w_sd = h_sd;
always_comb begin
    pr_i = '0;
    pr_i[0].a_addr = {3'd0, ma[12:0]};
    pr_i[0].a_d    = md;
    pr_i[0].a_we   = mwr && cs_ram;
    pr_i[0].b_addr = {3'd0, hs_address[12:0]};
    pr_i[0].b_d    = hs_data_in;
    pr_i[0].b_we   = hs_access && hs_write;
    pr_i[1].a_addr = {6'd0, cs_pal, ma[8:0]};
    pr_i[1].a_d    = md;
    pr_i[1].a_we   = mwr && (cs_spr || cs_pal);
    pr_i[2].a_addr = {5'd0, ma[10:0]};
    pr_i[2].a_d    = md;
    pr_i[2].a_we   = mwr && cs_txt;
    pr_i[4].a_addr = half ? {4'b0100, w_sa} : {5'd0, w_ma};
    pr_i[4].a_d    = half ? w_sd : w_md;
    pr_i[4].a_we   = half ? sr_we : bg_we;
end
assign hs_data_out = pr_o[0].b_q;

endmodule
