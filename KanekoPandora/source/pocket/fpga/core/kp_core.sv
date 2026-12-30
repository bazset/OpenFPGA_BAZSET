// SPDX-License-Identifier: GPL-3.0-or-later
// BAZFRAME Pocket wrapper for rm-KanekoPandora (game by rmonic79, Template.sv clocking/inputs).
// No savestates, no CRT controls, no menu. clk_sys = 48 MHz.
module kp_core(
    input             clk_sys, pll_locked,
    input             host_reset_n, host_done, in_menu,
    input             lf_empty,
    input      [56:0] lf_q,          // {byte address[24:0], data[31:0]}, big endian
    output reg        lf_rd,
    input      [31:0] k1, k2,
    inout      [15:0] dram_dq,
    output     [12:0] dram_a,
    output     [ 1:0] dram_ba, dram_dqm,
    output            dram_cke, dram_ras_n, dram_cas_n, dram_we_n,
    output reg        ce_pix,
    output            video_hs, video_vs, video_hblank, video_vblank,
    output     [23:0] video_rgb,
    output signed [15:0] audio_l, audio_r,
    output            paused
);
// ---------------- loader: bridge words -> 16-bit ioctl writes ----------------
reg         ioctl_download = 1, ioctl_wr = 0;
reg  [26:0] ioctl_addr;
reg  [15:0] ioctl_dout;
wire        wait_mem, wait_game, sdram_ready;
reg  [ 7:0] game_id = 0, set_var = 0;
reg  [15:0] dsw_port = 16'h8000;
reg  [ 2:0] st = 0;
reg  [31:0] l_data;
reg  [24:0] l_base;
reg         l_half;
reg  [ 9:0] idle = 0;
always @(posedge clk_sys) begin
    lf_rd <= 0; ioctl_wr <= 0;
    if (!pll_locked) begin st <= 0; ioctl_download <= 1; idle <= 0; end
    else case (st)
        0: if (!lf_empty && !lf_rd && sdram_ready) begin
                lf_rd <= 1; l_data <= lf_q[31:0]; l_base <= lf_q[56:32]; l_half <= 0;
                ioctl_download <= 1; idle <= 0;
                if (lf_q[56:32] < 25'd16) begin                    // 16-byte header
                    if (lf_q[56:32] == 0) begin
                        game_id <= lf_q[31:24]; set_var <= lf_q[23:16];
                        dsw_port <= {lf_q[7:0], lf_q[15:8]};       // {DSW2, DSW1}
                    end
                end else st <= 1;
           end else if (lf_empty && host_done) begin
                if (&idle) ioctl_download <= 0; else idle <= idle + 1'd1;
           end
        1: if (!wait_mem && !wait_game) begin
                ioctl_addr <= {2'b00, l_base} - 27'd16 + {25'd0, l_half, 1'b0};
                ioctl_dout <= l_half ? {l_data[7:0], l_data[15:8]} : {l_data[23:16], l_data[31:24]};
                ioctl_wr <= 1; st <= 2;
           end
        2: st <= 3;
        3: st <= 4;
        4: if (!wait_mem && !wait_game) begin
                if (!l_half) begin l_half <= 1; st <= 1; end else st <= 0;
           end
        default: st <= 0;
    endcase
end

// ---------------- reset ----------------
wire wdog_reset;
wire reset_cause = !pll_locked || !host_reset_n || ioctl_download || wdog_reset;
reg [16:0] hold = 17'h1FFFF;
reg        reset = 1;
always @(posedge clk_sys) begin
    if (reset_cause) hold <= 17'h1FFFF; else if (hold != 0) hold <= hold - 1'd1;
    reset <= reset_cause || (hold != 0);
end
wire video_reset = !pll_locked;

// ---------------- clock enables (Template.sv) ----------------
reg [2:0] pix_cnt = 0;
always @(posedge clk_sys) begin
    pix_cnt <= video_reset ? 3'd0 : pix_cnt + 3'd1;
    ce_pix  <= !video_reset && pix_cnt == 3'd7;
end
wire paused_safe;
assign paused = paused_safe;
reg [2:0] z_cnt = 0, mcu_cnt = 0;
reg [3:0] ym_cnt = 0;
reg [4:0] oki_cnt = 0;
reg       ce_z80 = 0, ce_z80x2 = 0, ce_mcu = 0, ce_ym = 0, ce_oki = 0;
always @(posedge clk_sys) begin
    ce_z80 <= 0; ce_z80x2 <= 0; ce_mcu <= 0; ce_ym <= 0; ce_oki <= 0;
    if (reset) begin z_cnt <= 0; mcu_cnt <= 0; ym_cnt <= 0; oki_cnt <= 0; end
    else if (!paused_safe) begin
        z_cnt <= z_cnt + 1'd1; mcu_cnt <= mcu_cnt + 1'd1; ym_cnt <= ym_cnt + 1'd1; oki_cnt <= oki_cnt + 1'd1;
        ce_z80x2 <= z_cnt[1:0] == 2'd3;
        ce_z80   <= z_cnt == 3'd7;
        ce_mcu   <= mcu_cnt == 3'd7;
        ce_ym    <= ym_cnt == 4'd15;
        ce_oki   <= oki_cnt == 5'd31;
    end
end

// ---------------- raster: 384x272, 256x224 visible, 57.44 Hz ----------------
reg [9:0] hcnt = 0, vcnt = 0, render_x = 10'd1;
reg [8:0] render_y = 9'd1;
reg       hbl = 0, vbl = 1;
wire [9:0] hnx = (hcnt == 10'd383) ? 10'd0 : hcnt + 10'd1;
wire [9:0] vnx = (hcnt == 10'd383) ? ((vcnt == 10'd271) ? 10'd0 : vcnt + 10'd1) : vcnt;
always @(posedge clk_sys) begin
    if (video_reset) begin hcnt <= 0; vcnt <= 0; render_x <= 1; render_y <= 1; hbl <= 0; vbl <= 1; end
    else if (ce_pix) begin
        hcnt <= hnx; vcnt <= vnx;
        render_x <= (hnx == 10'd383) ? 10'd0 : hnx + 10'd1;
        render_y <= (hnx == 10'd383) ? ((vnx == 10'd271) ? 9'd1 : vnx[8:0] + 9'd2) : vnx[8:0] + 9'd1;
        hbl <= !(hnx < 10'd256);
        vbl <= !(vnx >= 10'd16 && vnx < 10'd240);
    end
end
assign video_hblank = hbl;
assign video_vblank = vbl;
assign video_hs = hcnt >= 10'd296 && hcnt < 10'd328;
assign video_vs = vcnt >= 10'd248 && vcnt < 10'd251;

// ---------------- inputs (all active low) ----------------
wire dj = game_id != 8'h01 && game_id != 8'h02;
wire [7:0] in0 = {4'b1111, ~k2[14], ~k1[14], ~k2[15], ~k1[15]};
wire [7:0] in1 = {1'b1, ~(k1[6] & dj), ~k1[5], ~k1[4], ~k1[3], ~k1[2], ~k1[1], ~k1[0]};
wire [7:0] in2 = {1'b1, ~(k2[6] & dj), ~k2[5], ~k2[4], ~k2[3], ~k2[2], ~k2[1], ~k2[0]};

// ---------------- memory ----------------
wire [23:0] spr_addr, bg_addr;
wire        spr_req, bg_req, spr_valid, bg_valid;
wire [31:0] spr_data, bg_data;
wire        d_busy, d_ready, d_rd, d_we;
wire [ 7:0] d_burst, d_be;
wire [28:0] d_addr;
wire [63:0] d_dout, d_din;
kp_mem mem (
    .clk(clk_sys), .rst(!pll_locked), .ready(sdram_ready),
    .ioctl_download(ioctl_download), .ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wait(wait_mem),
    .spr_byte_addr(spr_addr), .spr_req(spr_req), .spr_data(spr_data), .spr_valid(spr_valid),
    .bg_byte_addr(bg_addr), .bg_req(bg_req), .bg_data(bg_data), .bg_valid(bg_valid),
    .DDRAM_BUSY(d_busy), .DDRAM_BURSTCNT(d_burst), .DDRAM_ADDR(d_addr), .DDRAM_DOUT(d_dout), .DDRAM_DOUT_READY(d_ready),
    .DDRAM_RD(d_rd), .DDRAM_DIN(d_din), .DDRAM_BE(d_be), .DDRAM_WE(d_we),
    .SDRAM_A(dram_a), .SDRAM_BA(dram_ba), .SDRAM_DQ(dram_dq), .SDRAM_DQML(dram_dqm[0]), .SDRAM_DQMH(dram_dqm[1]),
    .SDRAM_nCS(), .SDRAM_nCAS(dram_cas_n), .SDRAM_nRAS(dram_ras_n), .SDRAM_nWE(dram_we_n)
);
assign dram_cke = 1'b1;

// ---------------- game (savestate buses tied off) ----------------
ssbus_if ssb[19]();
genvar i;
generate for (i = 0; i < 19; i++) begin : tie
    assign ssb[i].data = 64'd0, ssb[i].addr = 32'd0, ssb[i].select = 8'hFF,
           ssb[i].write = 1'b0, ssb[i].read = 1'b0, ssb[i].query = 1'b0;
end endgenerate

kp_top game (
    .clk(clk_sys), .reset(reset), .pause(in_menu),
    .ss_ui_save(1'b0), .ss_ui_load(1'b0), .ss_mgr_save(), .ss_mgr_load(), .ss_pause(1'b0), .ss_busy(1'b0),
    .ss_cpu_reload(1'b0), .ss_idle(), .ss_want(), .ss_hold(1'b0),
    .ss_z80m(ssb[0]), .ss_z80s(ssb[1]), .ss_z80snd(ssb[2]), .ss_mram(ssb[3]), .ss_subram(ssb[4]),
    .ss_shared(ssb[5]), .ss_vram(ssb[6]), .ss_palhi(ssb[7]), .ss_pallo(ssb[8]), .ss_sprram(ssb[9]),
    .ss_fb0(ssb[10]), .ss_fb1(ssb[11]), .ss_regs(ssb[12]), .ss_mcu(ssb[13]), .ss_sndram(ssb[14]),
    .ss_okil(ssb[15]), .ss_okir(ssb[16]), .ss_ym(ssb[17]), .ss_mcuram(ssb[18]),
    .in0_port(in0), .in1_port(in1), .in2_port(in2), .dsw_port(dsw_port), .game_id(game_id), .set_var(set_var),
    .spr_rom_addr(spr_addr), .spr_rom_req(spr_req), .spr_rom_data(spr_data), .spr_rom_valid(spr_valid),
    .bg_rom_addr(bg_addr), .bg_rom_req(bg_req), .bg_rom_data(bg_data), .bg_rom_valid(bg_valid),
    .ioctl_download(ioctl_download), .ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
    .ioctl_index(16'd0), .ioctl_wait(wait_game),
    .render_x(render_x), .render_y(render_y), .hblank_in(hbl), .vblank_in(vbl), .ce_pix(ce_pix),
    .ce_z80(ce_z80), .ce_z80x2(ce_z80x2), .ce_mcu(ce_mcu), .ce_ym(ce_ym), .ce_oki(ce_oki),
    .osd_sel_fm(4'd0), .osd_sel_oki_l(4'd0), .osd_sel_oki_r(4'd0), .layer_bg_en(1'b1), .layer_spr_en(1'b1),
    .audio_l(audio_l), .audio_r(audio_r), .paused_safe(paused_safe), .wdog_reset(wdog_reset),
    .rgb_out(video_rgb),
    .DDRAM_CLK(clk_sys), .DDRAM_BUSY(d_busy), .DDRAM_BURSTCNT(d_burst), .DDRAM_ADDR(d_addr), .DDRAM_DOUT(d_dout),
    .DDRAM_DOUT_READY(d_ready), .DDRAM_RD(d_rd), .DDRAM_DIN(d_din), .DDRAM_BE(d_be), .DDRAM_WE(d_we)
);
endmodule
