/* SPDX-License-Identifier: GPL-3.0-or-later
   NEC V30 at 8 MHz (48 MHz / 6) for the Pocket port of JTDYNDUKE, built on the x86sv V30 by Rodimus
   (as used in the Irem M72 core). It replaces the larger v30u core, which does not fit two copies on the Pocket.
   The clock enable is withheld while an SDRAM read is pending and the lost cycles are caught up later, at
   most one T-state every five clocks. The CPU outputs are registered two clocks after each CPU edge, which
   gives the x86sv logic two clocks to settle (see the multicycle constraint in core_constraints.sdc) and
   the SDRAM cache time to drop its ok flag before the next stall check. */

module jtdynduke_cpu(
    input             rst,
    input             clk,
    input             stall,      // SDRAM data not ready yet

    output     [19:1] addr,
    output     [ 1:0] be,         // [0] low byte, [1] high byte
    output     [15:0] dout,
    input      [15:0] din,
    output            mem_rd,
    output            mem_wr,
    output            io_rd,
    output            io_wr,

    input             int_req,
    input      [ 7:0] int_vector,
    output            int_ack
);

reg  [2:0] div;
reg  [3:0] owed;
reg  [2:0] gap;
reg        ce, ce_d1, ce_d2;
wire       tick = div==5;

always @(posedge clk) begin
    div <= tick ? 3'd0 : div + 3'd1;
    ce  <= 0;
    ce_d1 <= ce;
    ce_d2 <= ce_d1;
    if( gap!=0 ) gap <= gap - 3'd1;
    if( !stall && owed!=0 && gap==0 ) begin
        ce   <= 1;
        gap  <= 3'd4;          // CPU edges at least five clocks apart
        owed <= owed - 4'd1 + {3'd0, tick};
    end else if( tick && owed!=4'hf ) begin
        owed <= owed + 4'd1;
    end
end

chip_pool_pkg::v30_i_t i;
chip_pool_pkg::v30_o_t o;

assign i.reset  = rst;
assign i.ce     = ce;
assign i.ready  = 1'b1;
assign i.intr   = int_req;
assign i.nmi    = 1'b0;
assign i.test_n = 1'b0;
assign i.din    = ~o.inta_n ? {8'h00, int_vector} : din;

x86sv_v30 #(.NEC8080(1'b0)) u_v30(.clk(clk), .i(i), .o(o));

reg [19:1] c_addr;
reg [ 1:0] c_be;
reg [15:0] c_dout;
reg        c_mrd, c_mwr, c_iord, c_iowr, c_iack;

always @(posedge clk) begin
    if( rst ) begin
        {c_mrd, c_mwr, c_iord, c_iowr, c_iack} <= 0;
    end else if( ce_d2 ) begin
        c_mrd  <= ~o.mrdc_n;
        c_mwr  <= ~o.mwtc_n;
        c_iord <= ~o.iorc_n;
        c_iowr <= ~o.iowc_n;
        c_iack <= ~o.inta_n;
    end
    if( ce_d2 ) begin
        c_addr <= o.addr[19:1];
        c_be   <= { ~o.bhe_n, ~o.addr[0] };
        c_dout <= o.dout;
    end
end

assign addr    = c_addr;
assign be      = c_be;
assign dout    = c_dout;
assign mem_rd  = c_mrd;
assign mem_wr  = c_mwr;
assign io_rd   = c_iord;
assign io_wr   = c_iowr;
assign int_ack = c_iack;

endmodule
