// SPDX-License-Identifier: GPL-3.0-or-later
module cpu_v30_bridge #(parameter SS_IDX = -1) (
	input  logic        clk,
	input  logic        ce,        // ~10 MHz: 1 ogni 8 clk (T-state advance)
	input  logic        ce_4x,     // legacy: non usato dal core nuovo
	input  logic        reset,
	input  logic        rom_wait,  // alto durante fetch ROM/SDRAM (main/sub_rq_active)

	// Bus dati/istruzioni unificato (V30 ha bus singolo)
	output logic [19:0] bus_addr,
	output logic        bus_read,
	output logic        bus_write,
	output logic  [1:0] bus_be,
	output logic [15:0] bus_dout,
	input  logic [15:0] bus_din,

	// Interrupt
	input  logic        irq_req,
	input  logic  [9:0] irq_vector,

	// Status / debug (i top lasciano halt/prefix scollegati)
	output logic        cpu_idle,
	output logic        cpu_halt,
	output logic        cpu_irqrequest,
	output logic        cpu_prefix,

	// Savestate: slave del bus savestate del sistema (regfile nativo del core)
	ssbus_if.slave      ss,
	// pulse post-load dal manager ??? riporta l'adapter bus a idle
	input  logic        ss_cpu_reload
);

		// x86sv_v30 (8086 max-mode pins, NEC mode) in place of ucore. Same port list.
	chip_pool_pkg::v30_i_t i;
	chip_pool_pkg::v30_o_t o;

	// raiden_ce_gen gives no ce during reset; the CPU needs >= 4 ce in reset.
	reg [2:0] rdiv = 0;
	always @(posedge clk) rdiv <= rdiv + 3'd1;

	assign i.reset  = reset;
	assign i.ce     = reset ? (rdiv == 3'd7) : ce;
	assign i.ready  = 1'b1;              // ROM waits are ce stalls in the board tops
	assign i.intr   = irq_req;
	assign i.nmi    = 1'b0;
	assign i.test_n = 1'b1;
	assign i.din    = ~o.inta_n ? {8'h00, irq_vector[9:2]} : bus_din;

	assign bus_addr  = {o.addr[19:1], 1'b0};
	assign bus_be    = {~o.bhe_n, ~o.addr[0]};
	assign bus_dout  = o.dout;
	assign bus_read  = ~o.mrdc_n | ~o.iorc_n;
	assign bus_write = ~o.mwtc_n | ~o.iowc_n;

	assign cpu_irqrequest = ~o.inta_n;
	assign cpu_idle   = 1'b1;            // savestates are not used on Pocket
	assign cpu_halt   = 1'b0;
	assign cpu_prefix = 1'b0;

	x86sv_v30 #(.NEC8080(1'b0)) u_core (.clk(clk), .i(i), .o(o));

endmodule
