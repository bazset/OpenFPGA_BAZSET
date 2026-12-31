// ADC0809, for the sticks of the boards that have them. A write selects one of the 8 inputs and starts a
// conversion, and a read gets the result. The interrupt comes at the end of the conversion and a read clears it.
//
// The clock was not measured, it is what MAME uses.
module adc0809 #(parameter SS_IDX=-1) (
    input             clk,
    input             ce_4m,
    input             reset,

    input             CSn,
    input             RWn,
    input       [2:0] A,
    output reg  [7:0] Dout,

    output reg        INT,

    input       [7:0] in[8],

    ssbus_if.slave    ssbus
);

localparam bit [9:0] CONVERSION = 10'd528;  // 66 clocks of 500 kHz, in 4 MHz

reg  [9:0] count;       // Until the end of the conversion, 0 is idle
reg  [2:0] channel;
reg        write_prev;

wire [21:0] ss_regs;
wire ss_regs_wr;
auto_save_adaptor #(.N_BITS(22), .SS_IDX(SS_IDX)) regs_ss(
    .clk, .ssbus,
    .bits_in({ INT, count, channel, Dout }),
    .bits_out(ss_regs), .bits_wr(ss_regs_wr)
);

wire write = ~CSn & ~RWn;

always_ff @(posedge clk) begin
    write_prev <= write;

    if (ce_4m & count != 10'd0) begin
        count <= count - 10'd1;
        if (count == 10'd1) begin
            Dout <= in[channel];
            INT <= 1;
        end
    end

    if (~CSn & RWn) INT <= 0;

    if (write & ~write_prev) begin
        channel <= A;
        count <= CONVERSION;
    end

    if (ss_regs_wr) { INT, count, channel, Dout } <= ss_regs;

    if (reset) begin
        INT <= 0;
        count <= 10'd0;
    end
end

endmodule
