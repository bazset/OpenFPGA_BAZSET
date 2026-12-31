// The TC0110PCR has 4096 colors. On F2 boards bit 0 of its address register was not used, on Taito Z it is
// the lowest bit of the color.
module TC0110PR #(parameter SS_IDX=-1) (
    input clk,
    input ce_pixel,

    // CPU Interface
    input [15:0] Din,
    output reg [15:0] Dout,

    input [1:0] VA,
    input RWn,
    input UDSn,
    input LDSn,

    input SCEn,
    output DACKn,

    // Video Input
    input HSYn,
    input VSYn,

    input [14:0] SC,
    input [14:0] OB,

    // RAM Interface
    output [12:0] CA,
    input [15:0] CDin,
    output [15:0] CDout,
    output reg WELn,
    output reg WEHn,

    ssbus_if.slave ssbus
);

reg cpu_mode = 0;
reg end_cpu_mode = 0;
reg [12:0] cpu_addr;
reg dtack_n;
reg [12:0] color_addr;
reg prev_sce_n;

assign CDout = Din;
assign CA = cpu_mode ? cpu_addr : color_addr;
assign DACKn = SCEn ? 0 : dtack_n;

wire [13:0] ss_regs;
wire ss_regs_wr;
auto_save_adaptor #(.N_BITS(14), .SS_IDX(SS_IDX)) regs_ss(
    .clk, .ssbus, .bits_in({ cpu_mode, cpu_addr }), .bits_out(ss_regs), .bits_wr(ss_regs_wr)
);

always_ff @(posedge clk) begin
    prev_sce_n <= SCEn;
    WELn <= 1;
    WEHn <= 1;
    if (~SCEn & prev_sce_n) begin
        if (RWn) begin
            case(VA)
                2'b00: begin
                    Dout[12:0] <= cpu_addr;
                    dtack_n <= 0;
                    cpu_mode <= 1;
                end
                2'b01: begin
                    Dout <= CDin;
                    dtack_n <= 0;
                    cpu_mode <= 1;
                end
                default: begin
                    dtack_n <= 0;
                end
            endcase
        end else begin
            case(VA)
                2'b00: begin
                    if (~UDSn) cpu_addr[12:8] <= Din[12:8];
                    if (~LDSn) cpu_addr[7:0] <= Din[7:0];
                    dtack_n <= 0;
                    cpu_mode <= 1;
                end
                2'b01: begin
                    WELn <= LDSn;
                    WEHn <= UDSn;
                    dtack_n <= 0;
                    cpu_mode <= 1;
                    end_cpu_mode <= 1;
                end
                2'b10: begin
                    dtack_n <= 0;
                    end_cpu_mode <= 1;
                end
                default: begin
                    dtack_n <= 0;
                end
            endcase
        end
    end

    if (SCEn) begin
        if (end_cpu_mode) begin
            end_cpu_mode <= 0;
            cpu_mode <= 0;
        end
        dtack_n <= 1;
    end

    if (ce_pixel) begin
        if (~SC[14])
            color_addr <= {1'b0, SC[11:0]};
        else if (|OB[5:0])
            color_addr <= {1'b0, OB[11:0]};
        else
            color_addr <= {1'b0, SC[11:0]};
    end

    if (ss_regs_wr) { cpu_mode, cpu_addr } <= ss_regs;
end

endmodule



