// Sound CPU ROM (128KB) in the Pocket's asynchronous SRAM, in place of 1 Mbit of block RAM.
// Read: data valid READ_CLKS clocks after the address changes. The Z80 at 4 MHz has ~13 clk per cycle.
// Write (ROM load only): the loader must leave at least WRITE_CLKS clocks between bytes.
module pocket_z80_rom #(parameter int READ_CLKS = 5, parameter int WRITE_CLKS = 6) (
    input             clock,
    input             wren,
    input      [16:0] address,
    input       [7:0] data,
    output reg  [7:0] q,
    output reg        overrun,      // sticky: a write arrived while one was in progress

    output reg [16:0] sram_a,
    inout      [15:0] sram_dq,
    output reg        sram_oe_n = 1,
    output reg        sram_we_n = 1,
    output reg        sram_ub_n = 1,
    output reg        sram_lb_n = 1
);
    reg       drive = 0;
    reg [7:0] wdata;
    reg [3:0] wcnt = 0, rcnt = 0;
    reg       lane;
    reg [16:0] raddr = '1;
    assign sram_dq = drive ? {wdata, wdata} : 16'hzzzz;
    initial overrun = 0;

    always @(posedge clock) begin
        if (wren && wcnt != 0) overrun <= 1;
        if (wren && wcnt == 0) begin
            sram_a    <= {1'b0, address[16:1]};
            sram_ub_n <= ~address[0];
            sram_lb_n <= address[0];
            sram_oe_n <= 1;
            wdata     <= data;
            drive     <= 1;
            wcnt      <= WRITE_CLKS - 1;
        end else if (wcnt != 0) begin
            wcnt      <= wcnt - 1'd1;
            sram_we_n <= !(wcnt > 2);          // one clock of setup and of hold around WE
            if (wcnt == 1) begin drive <= 0; rcnt <= 0; raddr <= ~address; end
        end else if (address != raddr) begin
            raddr     <= address;
            sram_a    <= {1'b0, address[16:1]};
            lane      <= address[0];
            sram_ub_n <= 0;
            sram_lb_n <= 0;
            sram_oe_n <= 0;
            rcnt      <= READ_CLKS - 1;
        end else if (rcnt != 0) begin
            rcnt <= rcnt - 1'd1;
            if (rcnt == 1) q <= lane ? sram_dq[15:8] : sram_dq[7:0];
        end
    end
endmodule
