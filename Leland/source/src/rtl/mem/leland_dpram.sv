// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 shimian5

//============================================================================
//  Generic True Dual-Port Block RAM
//  Used for: Video RAM (128 KB), Color RAM (1 KB), work RAM, etc.
//============================================================================

module leland_dpram #(
	parameter ADDR_WIDTH = 17,
	parameter DATA_WIDTH = 8
)(
	input                    clk,

	// Port A (typically CPU write)
	input  [ADDR_WIDTH-1:0]  addr_a,
	input  [DATA_WIDTH-1:0]  din_a,
	input                    we_a,
	output reg [DATA_WIDTH-1:0] dout_a,

	// Port B (typically video read)
	input  [ADDR_WIDTH-1:0]  addr_b,
	input  [DATA_WIDTH-1:0]  din_b,
	input                    we_b,
	output reg [DATA_WIDTH-1:0] dout_b
);

`ifdef ALTERA_RESERVED_QIS
// One true-dual-port M10K copy. The inferred form below is built by Quartus as two
// copies. Difference: a port reading the address it is writing returns NEW data here.
wire [DATA_WIDTH-1:0] qa, qb;
always @* begin dout_a = qa; dout_b = qb; end
altsyncram #(
	.operation_mode("BIDIR_DUAL_PORT"), .intended_device_family("Cyclone V"),
	.ram_block_type("M10K"), .lpm_type("altsyncram"),
	.width_a(DATA_WIDTH), .width_b(DATA_WIDTH),
	.widthad_a(ADDR_WIDTH), .widthad_b(ADDR_WIDTH),
	.numwords_a(1<<ADDR_WIDTH), .numwords_b(1<<ADDR_WIDTH),
	.address_reg_b("CLOCK0"), .indata_reg_b("CLOCK0"), .wrcontrol_wraddress_reg_b("CLOCK0"),
	.outdata_reg_a("UNREGISTERED"), .outdata_reg_b("UNREGISTERED"),
	.read_during_write_mode_mixed_ports("OLD_DATA"),
	.read_during_write_mode_port_a("NEW_DATA_NO_NBE_READ"),
	.read_during_write_mode_port_b("NEW_DATA_NO_NBE_READ"),
	.power_up_uninitialized("FALSE")
) ram (
	.clock0(clk),
	.address_a(addr_a), .data_a(din_a), .wren_a(we_a), .q_a(qa),
	.address_b(addr_b), .data_b(din_b), .wren_b(we_b), .q_b(qb)
);
`else
// Reads always return the old data (no write forwarding), which is the native M10K
// behaviour and matches what Quartus infers for mixed-port read-during-write.
reg [DATA_WIDTH-1:0] mem [0:(1<<ADDR_WIDTH)-1];

always @(posedge clk) begin
	dout_a <= mem[addr_a];
	if (we_a) mem[addr_a] <= din_a;
end

always @(posedge clk)
begin
	dout_b <= mem[addr_b];
end

`endif

endmodule
