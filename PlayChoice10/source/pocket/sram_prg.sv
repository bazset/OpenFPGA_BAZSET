// PRG store (256 KB) in the Pocket's asynchronous SRAM (128K x 16, 55 ns).
// Writes: one-clock strobe, at most one every 4 clocks. Reads: rq follows ra within 5 clocks.
module sram_prg (
    input  logic        clk,
    input  logic        we,
    input  logic [17:0] wa,
    input  logic  [7:0] wd,
    input  logic [17:0] ra,
    output logic  [7:0] rq,
    output logic [16:0] sram_a,
    inout  wire  [15:0] sram_dq,
    output logic        sram_oe_n, sram_we_n, sram_ub_n, sram_lb_n
);
    logic [1:0]  wph = 2'd0;          // 0 idle / read, 1-2 write pulse, 3 data hold
    logic        dq_oe = 1'b0;
    logic [15:0] dq_o = '0, dq_i = '0;
    logic        lane_q = 1'b0;
    assign sram_dq = dq_oe ? dq_o : 16'hzzzz;
    always_ff @(posedge clk) begin
        dq_i <= sram_dq;
        if (we) begin
            sram_a <= wa[17:1]; sram_lb_n <= wa[0]; sram_ub_n <= !wa[0];
            dq_o <= {wd, wd}; dq_oe <= 1'b1; sram_oe_n <= 1'b1; sram_we_n <= 1'b1; wph <= 2'd1;
        end else case (wph)
            2'd1: begin sram_we_n <= 1'b0; wph <= 2'd2; end
            2'd2: begin wph <= 2'd3; end
            2'd3: begin sram_we_n <= 1'b1; wph <= 2'd0; end
            default: begin
                sram_a <= ra[17:1]; lane_q <= ra[0]; sram_lb_n <= 1'b0; sram_ub_n <= 1'b0;
                sram_oe_n <= 1'b0; sram_we_n <= 1'b1; dq_oe <= 1'b0;
            end
        endcase
    end
    assign rq = lane_q ? dq_i[15:8] : dq_i[7:0];
endmodule
