// Same ports as the upstream dual_port_ram.vhd plus a clock enable per port, so every RAM runs on clk_sys.
module dual_port_ram #(parameter int LEN = 8192, parameter int DATA_WIDTH = 8) (
    input  wire                   clock_a,
    input  wire                   ena,
    input  wire [$clog2(LEN)-1:0] address_a,
    input  wire  [DATA_WIDTH-1:0] data_a,
    output wire  [DATA_WIDTH-1:0] q_a,
    input  wire                   wren_a,
    input  wire                   clock_b,
    input  wire                   enb,
    input  wire [$clog2(LEN)-1:0] address_b,
    input  wire  [DATA_WIDTH-1:0] data_b,
    output wire  [DATA_WIDTH-1:0] q_b,
    input  wire                   wren_b
);
`ifdef VERILATOR
    reg [DATA_WIDTH-1:0] mem[LEN];
    reg [DATA_WIDTH-1:0] ra = 0, rb = 0;
    always @(posedge clock_a) if (ena) begin if (wren_a) begin mem[address_a] <= data_a; ra <= data_a; end else ra <= mem[address_a]; end
    always @(posedge clock_b) if (enb) begin if (wren_b) begin mem[address_b] <= data_b; rb <= data_b; end else rb <= mem[address_b]; end
    assign q_a = ra;
    assign q_b = rb;
`else
    altsyncram #(
        .operation_mode("BIDIR_DUAL_PORT"), .numwords_a(LEN), .numwords_b(LEN),
        .width_a(DATA_WIDTH), .width_b(DATA_WIDTH), .widthad_a($clog2(LEN)), .widthad_b($clog2(LEN)),
        .width_byteena_a(1), .width_byteena_b(1), .address_reg_b("CLOCK1"), .indata_reg_b("CLOCK1"),
        .wrcontrol_wraddress_reg_b("CLOCK1"), .outdata_reg_a("UNREGISTERED"), .outdata_reg_b("UNREGISTERED"),
        .clock_enable_input_a("NORMAL"), .clock_enable_input_b("NORMAL"),
        .clock_enable_output_a("BYPASS"), .clock_enable_output_b("BYPASS"),
        .intended_device_family("Cyclone V"), .lpm_type("altsyncram"), .power_up_uninitialized("FALSE"),
        .read_during_write_mode_port_a("NEW_DATA_NO_NBE_READ"), .read_during_write_mode_port_b("NEW_DATA_NO_NBE_READ")
    ) ram (
        .clock0(clock_a), .clocken0(ena), .address_a(address_a), .data_a(data_a), .wren_a(wren_a), .q_a(q_a),
        .clock1(clock_b), .clocken1(enb), .address_b(address_b), .data_b(data_b), .wren_b(wren_b), .q_b(q_b)
    );
`endif
endmodule
