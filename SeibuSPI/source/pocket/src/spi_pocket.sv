//============================================================================
//  SeibuSPI on Analogue Pocket: board wrapper (test build, Raiden Fighters).
//  SDRAM holds a prebuilt image (tools: romtool), main RAM is in SRAM.
//  GPL-3.0-or-later, as the MiSTer core it wraps.
//============================================================================
module spi_pocket
(
	input             clk_ram, clk_sys, clk_cpu_src, pll_locked,
	input             host_reset_n, host_done,
	input       [3:0] set_id,
	input             lf_empty,
	input      [57:0] lf_q,          // {byte address[25:0], data[31:0]}
	output reg        lf_rd,
	input      [15:0] k1, k2,

	inout      [15:0] dram_dq,
	output     [12:0] dram_a,
	output      [1:0] dram_ba, dram_dqm,
	output            dram_cke, dram_ras_n, dram_cas_n, dram_we_n, dram_clk,

	output     [16:0] sram_a,
	inout      [15:0] sram_dq,
	output            sram_oe_n, sram_we_n, sram_ub_n, sram_lb_n,

	output            ce_pix, video_hs, video_vs, video_hblank, video_vblank,
	output     [23:0] video_rgb,
	output     [15:0] audio_l, audio_r
);
	// ------------------------------------------------------------------ loader
	// each 32-bit bridge word is two SDRAM halfword writes; byte 0 is bits 31:24
	reg         ld_req = 1'b0;
	reg  [25:0] ld_addr;
	reg  [15:0] ld_din;
	reg         ld_half = 1'b0, ld_busy = 1'b0;
	wire        rw_ack;
	reg   [5:0] ld_idle = 6'd0;
	reg         loaded = 1'b0;
	always @(posedge clk_sys) begin
		lf_rd <= 1'b0;
		if (!loaded) begin
			if (ld_busy) begin
				if (rw_ack == ld_req) begin
					ld_busy <= 1'b0;
					ld_half <= ~ld_half;
					if (ld_half) lf_rd <= 1'b1;
				end
			end
			else if (!lf_empty && !lf_rd) begin
				ld_addr <= {lf_q[57:34], ld_half, 1'b0};
				ld_din  <= ld_half ? {lf_q[7:0], lf_q[15:8]} : {lf_q[23:16], lf_q[31:24]};
				ld_req  <= ~ld_req;
				ld_busy <= 1'b1;
			end
			// the host has finished and the FIFO has stayed empty
			if (!host_done || !lf_empty || ld_busy) ld_idle <= 6'd0;
			else if (ld_idle != 6'h3F) ld_idle <= ld_idle + 6'd1;
			else loaded <= 1'b1;
		end
	end

	wire reset = !pll_locked || !host_reset_n || !loaded;

	// ------------------------------------------------------------------ clock
	wire clk_cpu, cpu_edge, cpu_stall;
	spi_clk_throttle #(.NUM(55), .DEN(63)) cpu_throttle
	(
		.clk_in(clk_cpu_src), .full_speed(1'b0), .hold(cpu_stall), .ce(cpu_edge), .clk_out(clk_cpu)
	);

	// ------------------------------------------------------------------ SDRAM
	wire [25:0] prg_addr, gfx_addr, spr_addr, z80_addr, pcm_addr, z80dl_addr, flash_addr;
	wire [63:0] prg_dout, gfx_dout, spr_dout, z80_dout, pcm_dout, rw_dout;
	wire        prg_req, prg_ack, gfx_req, gfx_ack, spr_req, spr_ack, z80_req, z80_ack,
	            pcm_req, pcm_ack, z80dl_req, z80dl_ack, flash_req, flash_ack;
	wire [15:0] z80dl_din, flash_din;
	wire  [1:0] z80dl_be, flash_be;

	wire [25:0] arb_addr;
	wire [15:0] arb_din;
	wire  [1:0] arb_be;
	wire        arb_req, arb_rnw, arb_ack;

	spi_sdr_arb4 ch3_arb
	(
		.clk(clk_ram),
		.a_addr(z80_addr), .a_req(z80_req), .a_ack(z80_ack),
		.b_addr(26'd0), .b_req(1'b0), .b_ack(),
		.c_addr(z80dl_addr), .c_din(z80dl_din), .c_be(z80dl_be), .c_req(z80dl_req), .c_ack(z80dl_ack),
		.d_addr(flash_addr), .d_din(flash_din), .d_be(flash_be), .d_req(flash_req), .d_ack(flash_ack),
		.m_addr(arb_addr), .m_din(arb_din), .m_be(arb_be), .m_req(arb_req), .m_rnw(arb_rnw),
		.m_ack(arb_ack), .m_dout(rw_dout),
		.a_dout(z80_dout), .b_dout()
	);

	// ch3 belongs to the loader until the image is in, then to the arbiter
	wire [25:0] rw_addr = loaded ? arb_addr : ld_addr;
	wire [15:0] rw_din  = loaded ? arb_din  : ld_din;
	wire  [1:0] rw_be   = loaded ? arb_be   : 2'b11;
	// XOR keeps the request toggle continuous across the hand-over
	reg         ld_base = 1'b0;
	always @(posedge clk_sys) if (!loaded) ld_base <= ld_req;
	wire        rw_req  = loaded ? (arb_req ^ ld_base) : ld_req;
	wire        rw_rnw  = loaded ? arb_rnw : 1'b0;
	assign      arb_ack = rw_ack ^ ld_base;

	wire ch5_req, ch5_ack;
	wire [25:0] ch5_addr;
	wire [63:0] ch5_dout;
	assign ch5_addr = pcm_addr;
	assign ch5_req  = pcm_req;
	assign pcm_ack  = ch5_ack;
	assign pcm_dout = ch5_dout;

	wire dqml, dqmh, ncs;
	assign dram_dqm = {dqmh, dqml};
	sdram #(.USE_CH5(1)) sdram
	(
		.init(~pll_locked), .clk(clk_ram), .doRefresh(~loaded),
		.SDRAM_DQ(dram_dq), .SDRAM_A(dram_a), .SDRAM_DQML(dqml), .SDRAM_DQMH(dqmh), .SDRAM_BA(dram_ba),
		.SDRAM_nCS(ncs), .SDRAM_nWE(dram_we_n), .SDRAM_nRAS(dram_ras_n), .SDRAM_nCAS(dram_cas_n),
		.SDRAM_CKE(dram_cke), .SDRAM_CLK(dram_clk),
		.ch1_addr({1'b0, prg_addr}), .ch1_dout(prg_dout), .ch1_req(prg_req), .ch1_ack(prg_ack),
		.ch2_addr({1'b0, gfx_addr}), .ch2_dout(gfx_dout), .ch2_req(gfx_req), .ch2_ack(gfx_ack),
		.ch3_addr({1'b0, rw_addr}), .ch3_dout(rw_dout), .ch3_din(rw_din), .ch3_be(rw_be),
		.ch3_req(rw_req), .ch3_rnw(rw_rnw), .ch3_ack(rw_ack),
		.ch4_addr({1'b0, spr_addr}), .ch4_dout(spr_dout), .ch4_req(spr_req), .ch4_ack(spr_ack),
		.ch5_addr({1'b0, ch5_addr}), .ch5_dout(ch5_dout), .ch5_req(ch5_req), .ch5_ack(ch5_ack)
	);

	// ------------------------------------------------------------------ controls
	// INPUTS is active low: P1 u/d/l/r b1/b2/b3, gap, P2 the same, bit15 = flip DIP (off)
	wire [15:0] inputs = {1'b0, ~{k2[6:4], k2[3:0], 1'b0, k1[6:4], k1[3:0]}};
	wire  [7:0] system = ~{6'd0, k2[15], k1[15]};
	wire  [7:0] coin   = ~{6'd0, k2[14], k1[14]};

	// ------------------------------------------------------------------ board
	wire [7:0] r, g, b;
	assign video_rgb = {r, g, b};
	wire [15:0] sram_dq_o;
	wire        sram_dq_oe;
	assign sram_dq = sram_dq_oe ? sram_dq_o : 16'hzzzz;

	ssbus_if ssbus();
	assign ssbus.data = '0, ssbus.addr = '0, ssbus.select = '0,
	       ssbus.write = 1'b0, ssbus.read = 1'b0, ssbus.query = 1'b0;

	spi_top board
	(
		.clk_sys(clk_sys), .clk_cpu(clk_cpu), .clk_ram(clk_ram),
		.clk_cpu_src(clk_cpu_src), .cpu_edge(cpu_edge), .cpu_stall(cpu_stall),
		.reset(reset), .rom_ready(loaded),
		.set_sxx2c(1'b1), .set_id(set_id), .set_upd(1'b1), .jumpers(8'hFC),
		.sram_a(sram_a), .sram_dq_o(sram_dq_o), .sram_dq_oe(sram_dq_oe), .sram_dq_i(sram_dq),
		.sram_oe_n(sram_oe_n), .sram_we_n(sram_we_n), .sram_ub_n(sram_ub_n), .sram_lb_n(sram_lb_n),
		.ee_ld_addr(7'd0), .ee_ld_din(8'd0), .ee_ld_we(1'b0),
		.ds_nv_addr(9'd0), .ds_nv_din(8'd0), .ds_nv_we(1'b0), .ds_nv_dout(), .ds_nv_dirty(), .flash_dirty(),
		.flash_sdr_addr(flash_addr), .flash_sdr_din(flash_din), .flash_sdr_be(flash_be),
		.flash_sdr_req(flash_req), .flash_sdr_ack(flash_ack ^ 1'b0),
		.z80dl_sdr_addr(z80dl_addr), .z80dl_sdr_din(z80dl_din), .z80dl_sdr_be(z80dl_be),
		.z80dl_sdr_req(z80dl_req), .z80dl_sdr_ack(z80dl_ack),
		.freeze(1'b0), .ss_save(1'b0), .ss_load(1'b0), .ss_stream_busy(1'b0), .ssbus(ssbus),
		.dbg_ds_ram_addr(9'd0),
		.sdr_prg_addr(prg_addr), .sdr_prg_dout(prg_dout), .sdr_prg_req(prg_req), .sdr_prg_ack(prg_ack),
		.sdr_gfx_addr(gfx_addr), .sdr_gfx_dout(gfx_dout), .sdr_gfx_req(gfx_req), .sdr_gfx_ack(gfx_ack),
		.sdr_spr_addr(spr_addr), .sdr_spr_dout(spr_dout), .sdr_spr_req(spr_req), .sdr_spr_ack(spr_ack),
		.sdr_z80_addr(z80_addr), .sdr_z80_dout(z80_dout), .sdr_z80_req(z80_req), .sdr_z80_ack(z80_ack),
		.sdr_pcm_addr(pcm_addr), .sdr_pcm_dout(pcm_dout), .sdr_pcm_req(pcm_req), .sdr_pcm_ack(pcm_ack),
		.inputs(inputs), .system(system), .coin(coin), .video_mode(2'd0),
		.ce_pix(ce_pix), .red(r), .green(g), .blue(b),
		.hsync(video_hs), .vsync(video_vs), .hblank(video_hblank), .vblank(video_vblank),
		.audio_l(audio_l), .audio_r(audio_r)
	);
endmodule
