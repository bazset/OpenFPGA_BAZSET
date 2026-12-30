// 256 KB main RAM in the Pocket's 128K x 16 async SRAM (55 ns).
// Replaces the block-RAM spi_mainram. The 386 and DMA pipelines are unchanged:
// they run on clk_cpu, a gated copy of clk_src, and this module withholds
// clk_cpu edges (stall) until the access started on the last edge has finished.
// A read takes 4 clk_src periods, a write 6.
module spi_sram_mainram
(
	input             clk_src,     // ungated 28.636 MHz, edge aligned with clk_cpu
	input             reset,
	input             cpu_edge,    // this clk_src edge is also a clk_cpu edge

	input      [15:0] addr,        // dword index
	input      [31:0] din,
	input       [3:0] be,
	input             we,
	input             rd,          // the address on this edge will be consumed
	output     [31:0] dout,
	output            stall,       // no clk_cpu edge while high

	output reg [16:0] sram_a,
	output reg [15:0] sram_dq_o,
	output reg        sram_dq_oe,
	input      [15:0] sram_dq_i,
	output reg        sram_oe_n,
	output            sram_we_n,
	output reg        sram_ub_n,
	output reg        sram_lb_n
);
	// reads:  2 periods per half (address out, data 70 ns later)
	// writes: 3 periods per half: setup, then WE low for 1.5 periods (52 ns),
	//         then half a period of address/data hold
	reg        busy, is_wr;
	reg  [2:0] ph;
	reg [31:0] wd;
	reg  [3:0] wbe;
	reg [15:0] lo, hi;
	reg        wpulse, woff;

	wire last = is_wr ? (ph == 3'd5) : (ph == 3'd3);
	// writes are posted: the CPU only waits if it wants the SRAM again
	assign stall = busy && !last && (!is_wr || we || rd);
	assign dout  = {(busy && !is_wr && last) ? sram_dq_i : hi, lo};
	assign sram_we_n = ~(wpulse & ~woff);

	always @(negedge clk_src) woff <= is_wr && (ph == 3'd2 || ph == 3'd5);

	always @(posedge clk_src) begin
		if (busy) begin
			ph <= ph + 3'd1;
			if (is_wr) case (ph)
				3'd0: wpulse <= |wbe[1:0];
				3'd2: begin
					wpulse <= 1'b0;
					sram_a[0] <= 1'b1; sram_dq_o <= wd[31:16];
					sram_ub_n <= ~wbe[3]; sram_lb_n <= ~wbe[2];
				end
				3'd3: wpulse <= |wbe[3:2];
				3'd5: begin wpulse <= 1'b0; busy <= 1'b0; sram_dq_oe <= 1'b0; end
				default: ;
			endcase
			else case (ph)
				3'd1: begin lo <= sram_dq_i; sram_a[0] <= 1'b1; end
				3'd3: begin hi <= sram_dq_i; busy <= 1'b0; sram_oe_n <= 1'b1; end
				default: ;
			endcase
		end

		if (cpu_edge && (we || rd)) begin
			busy       <= 1'b1;
			ph         <= 3'd0;
			is_wr      <= we;
			wd         <= din;
			wbe        <= be;
			sram_a     <= {addr, 1'b0};
			sram_dq_o  <= din[15:0];
			sram_dq_oe <= we;
			sram_oe_n  <= we;
			sram_ub_n  <= we ? ~be[1] : 1'b0;
			sram_lb_n  <= we ? ~be[0] : 1'b0;
		end

		if (reset) begin
			busy <= 1'b0; wpulse <= 1'b0; sram_oe_n <= 1'b1; sram_dq_oe <= 1'b0;
		end
	end
endmodule
