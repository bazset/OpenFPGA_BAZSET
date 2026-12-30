// SPDX-License-Identifier: GPL-3.0-or-later
// BAZFRAME Pocket memory for rm-KanekoPandora (upstream kp_sdram.sv by rmonic79 plus a fourth
// port that answers the game's DDRAM pins: the Pocket has no DDR3, so CPU and OKI ROMs sit in bank 2).
//   port 0 sprite ROM (bank 0), port 1 BG ROM (bank 1), port 2 gfx download, port 3 DDRAM emulation
module kp_mem (
	input         clk,
	input         rst,
	output        ready,

	input         ioctl_download,
	input         ioctl_wr,
	input  [26:0] ioctl_addr,
	input  [15:0] ioctl_dout,
	output        ioctl_wait,

	input  [23:0] spr_byte_addr,
	input         spr_req,
	output [31:0] spr_data,
	output reg    spr_valid,
	input  [23:0] bg_byte_addr,
	input         bg_req,
	output [31:0] bg_data,
	output reg    bg_valid,

	output            DDRAM_BUSY,
	input       [7:0] DDRAM_BURSTCNT,
	input      [28:0] DDRAM_ADDR,
	output reg [63:0] DDRAM_DOUT,
	output reg        DDRAM_DOUT_READY,
	input             DDRAM_RD,
	input      [63:0] DDRAM_DIN,
	input       [7:0] DDRAM_BE,
	input             DDRAM_WE,

	output [12:0] SDRAM_A,
	output  [1:0] SDRAM_BA,
	inout  [15:0] SDRAM_DQ,
	output        SDRAM_DQML,
	output        SDRAM_DQMH,
	output        SDRAM_nCS,
	output        SDRAM_nCAS,
	output        SDRAM_nRAS,
	output        SDRAM_nWE
);
localparam int NP = 4;
localparam int LB = 4;              // reads of 1..15 halfwords

wire [NP-1:0]    p_req, p_ready, p_rvalid;
wire [15:0]      p_rdata;
reg              spr_busy, spr_rq, spr_seen, spr_half;
reg              bg_busy, bg_rq, bg_seen, bg_half;
reg       [25:0] spr_h, bg_h;
reg       [15:0] spr_lo, spr_hi, bg_lo, bg_hi;
reg              dl_rq;
reg       [25:0] dl_h;
reg       [15:0] dl_d;
reg              d_rq, d_we;
reg       [25:0] d_h;
reg       [15:0] d_wd;
reg        [3:0] d_len;

sdrc #(
	.CLK_KHZ(48000), .N_PORTS(NP), .LEN_BITS(LB), .MAP(0), .N_CHIPS(1), .COL_BITS(9),
	.T_RRD_PS(41666), .T_WR_PS(41666), .T_MRD_PS(41666), .INIT_REFS(8),
	// Pocket: registered command stage; read data taken on the falling edge (5 half periods)
	.CMD_STAGE(1), .CAP_H_FORCE(5),
	.RD_PORTS(4'b1011), .WR_PORTS(4'b1100)
) u_sdrc (
	.clk(clk), .rst_n(~rst), .ready(ready),
	.req(p_req), .we({d_we, 1'b1, 2'b00}), .urgent(4'b0000),
	.addr({d_we ? {d_h[25:1], 1'b0} : d_h, {dl_h[25:1], 1'b0}, bg_h, spr_h}),
	.len({d_len, 4'd0, 4'd2, 4'd2}),
	.wdata({{d_wd, d_wd}, {dl_d, dl_d}, 32'd0, 32'd0}),
	.wbe({(d_h[0] ? 4'b1100 : 4'b0011), (dl_h[0] ? 4'b1100 : 4'b0011), 8'd0}),
	.port_ready(p_ready), .rdata(p_rdata), .rvalid(p_rvalid),
	.sdram_ncs(SDRAM_nCS), .sdram_nras(SDRAM_nRAS), .sdram_ncas(SDRAM_nCAS), .sdram_nwe(SDRAM_nWE),
	.sdram_ba(SDRAM_BA), .sdram_a(SDRAM_A), .sdram_dqm({SDRAM_DQMH, SDRAM_DQML}), .sdram_dq(SDRAM_DQ)
);

assign p_req = {d_rq, dl_rq, bg_rq, spr_rq};

always @(posedge clk) begin
	if (rst || ioctl_download) begin
		spr_busy <= 0; spr_rq <= 0; spr_half <= 0; spr_valid <= 0; spr_seen <= spr_req;
	end else begin
		spr_valid <= 0;
		if (!spr_busy && (spr_req != spr_seen)) begin
			spr_seen <= spr_req; spr_h <= {4'd0, 1'b0, spr_byte_addr[21:1]};
			spr_rq <= 1; spr_busy <= 1; spr_half <= 0;
		end
		if (spr_rq && p_ready[0]) spr_rq <= 0;
		if (p_rvalid[0]) begin
			if (!spr_half) begin spr_lo <= p_rdata; spr_half <= 1; end
			else begin spr_hi <= p_rdata; spr_valid <= 1; spr_busy <= 0; end
		end
	end
end
always @(posedge clk) begin
	if (rst || ioctl_download) begin
		bg_busy <= 0; bg_rq <= 0; bg_half <= 0; bg_valid <= 0; bg_seen <= bg_req;
	end else begin
		bg_valid <= 0;
		if (!bg_busy && (bg_req != bg_seen)) begin
			bg_seen <= bg_req; bg_h <= {2'b00, 2'd1, 2'b00, bg_byte_addr[20:1]};
			bg_rq <= 1; bg_busy <= 1; bg_half <= 0;
		end
		if (bg_rq && p_ready[1]) bg_rq <= 0;
		if (p_rvalid[1]) begin
			if (!bg_half) begin bg_lo <= p_rdata; bg_half <= 1; end
			else begin bg_hi <= p_rdata; bg_valid <= 1; bg_busy <= 0; end
		end
	end
end
assign spr_data = {spr_hi, spr_lo};
assign bg_data  = {bg_hi, bg_lo};

wire dl_spr = (ioctl_addr >= 27'h100000) && (ioctl_addr < 27'h300000);
wire dl_bg  = (ioctl_addr >= 27'h300000) && (ioctl_addr < 27'h400000);
wire [26:0] off_spr = ioctl_addr - 27'h100000;
wire [26:0] off_bg  = ioctl_addr - 27'h300000;
always @(posedge clk) begin
	if (rst) dl_rq <= 0;
	else begin
		if (ioctl_wr && ioctl_download && (dl_spr || dl_bg) && !dl_rq) begin
			dl_h <= dl_spr ? {4'd0, 1'b0, off_spr[21:1]} : {2'b00, 2'd1, 2'b00, off_bg[20:1]};
			dl_d <= ioctl_dout; dl_rq <= 1;
		end
		if (dl_rq && p_ready[2]) dl_rq <= 0;
	end
end
assign ioctl_wait = dl_rq | (ioctl_download & ~ready);

// ------------------------------------------------------------ DDRAM emulation (Avalon, 64 bit)
localparam D_IDLE = 2'd0, D_CMD = 2'd1, D_DATA = 2'd2;
reg  [1:0] dst = D_IDLE;
reg  [3:0] beats;            // 64-bit words left
reg  [1:0] hw;               // halfword within the word
reg [47:0] acc;
assign DDRAM_BUSY = (dst != D_IDLE) || !ready;

wire [1:0] be_hw = DDRAM_BE[0] ? 2'd0 : DDRAM_BE[2] ? 2'd1 : DDRAM_BE[4] ? 2'd2 : 2'd3;
always @(posedge clk) begin
	DDRAM_DOUT_READY <= 0;
	if (rst) begin dst <= D_IDLE; d_rq <= 0; d_we <= 0; end
	else case (dst)
		D_IDLE: if (ready && (DDRAM_RD || DDRAM_WE)) begin
			// byte address inside the 1 MB CPU/OKI window = {DDRAM_ADDR[16:0], 3'b0}
			d_we  <= DDRAM_WE;
			d_h   <= {2'b00, 2'd2, 3'd0, DDRAM_ADDR[16:0], DDRAM_WE ? be_hw : 2'd0};
			d_wd  <= DDRAM_DIN[15:0];
			beats <= DDRAM_BURSTCNT[3:0];
			d_len <= {DDRAM_BURSTCNT[1:0], 2'b00};
			hw    <= 0;
			d_rq  <= 1;
			dst   <= D_CMD;
		end
		D_CMD: if (p_ready[3]) begin
			d_rq <= 0;
			dst  <= d_we ? D_IDLE : D_DATA;
		end
		D_DATA: if (p_rvalid[3]) begin
			hw <= hw + 2'd1;
			if (hw == 2'd3) begin
				DDRAM_DOUT <= {p_rdata, acc};
				DDRAM_DOUT_READY <= 1;
				beats <= beats - 4'd1;
				if (beats == 4'd1) dst <= D_IDLE;
			end else acc <= {p_rdata, acc[47:16]};
		end
		default: dst <= D_IDLE;
	endcase
end
// synthesis translate_off
always @(posedge clk) if (!rst && dst == D_IDLE && DDRAM_RD && DDRAM_BURSTCNT > 8'd2)
	$display("kp_mem: unexpected DDR read burst %0d", DDRAM_BURSTCNT);
// synthesis translate_on
endmodule
