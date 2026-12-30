// BAZFRAME Pocket: Armed F program, sprite and sound ROMs in SDRAM, one 64-bit line cached per client.
// Replaces upstream rom_controller.v; same byte order (first byte of the image in the upper bits).
module af_mem (
    input  wire        clk,
    input  wire        pll_locked,
    input  wire        downloading,
    input  wire        ld_done,        // host finished and FIFO empty: flush a trailing part word
    input  wire        ioctl_wr,
    input  wire [24:0] ioctl_addr,
    input  wire  [7:0] ioctl_dout,
    output wire        ld_busy,        // loader must not send another byte
    output wire        ld_pending,     // bytes not yet in SDRAM
    input  wire        p_cs,           // 68000 program, word address
    input  wire [23:1] p_addr,
    output wire [15:0] p_q,
    output wire        p_valid,
    input  wire        s_cs,           // sprites, 32-bit word address from 0x100000
    input  wire [17:0] s_addr,
    output wire [31:0] s_q,
    output wire        s_valid,
    input  wire        z_cs,           // sound Z80, byte address from 0x150000
    input  wire [15:0] z_addr,
    output wire  [7:0] z_q,
    output wire        z_valid,
    // af_sdram
    input  wire        sd_busy,
    input  wire        sd_ready,
    output wire        sd_rd,
    output wire        sd_we,
    output wire [28:0] sd_addr,
    output wire [63:0] sd_din,
    output wire  [7:0] sd_be,
    input  wire [63:0] sd_dout,
    input  wire        sd_dout_ready
);
    localparam [28:0] BASE_W = 29'h07800000;

    // download packer: 8 bytes per SDRAM write
    reg [63:0] pk_d;
    reg [21:0] pk_a;
    reg  [7:0] pk_be = 0;
    reg        pk_we = 0;
    assign ld_busy = pk_we || !sd_ready;
    assign ld_pending = pk_we || pk_be != 0;
    always @(posedge clk) begin
        if (pk_we && !sd_busy) begin pk_we <= 0; pk_be <= 0; end
        if (ioctl_wr) begin
            pk_a <= ioctl_addr[24:3];
            pk_d[{ioctl_addr[2:0], 3'd0} +: 8] <= ioctl_dout;
            pk_be[ioctl_addr[2:0]] <= 1'b1;
            if (&ioctl_addr[2:0]) pk_we <= 1;
        end else if (!pk_we && pk_be != 0 && ld_done) pk_we <= 1;
        if (!pll_locked) begin pk_we <= 0; pk_be <= 0; end
    end

    // byte addresses
    wire [24:0] p_a = {1'b0, p_addr, 1'b0};
    wire [24:0] s_a = 25'h100000 + {5'd0, s_addr, 2'b00};
    wire [24:0] z_a = 25'h150000 + {9'd0, z_addr};

    reg [63:0] p_d, s_d, z_d;
    reg [21:0] p_t, s_t, z_t;
    reg        p_v = 0, s_v = 0, z_v = 0;
    wire p_hit = p_v && p_t == p_a[24:3];
    wire s_hit = s_v && s_t == s_a[24:3];
    wire z_hit = z_v && z_t == z_a[24:3];
    assign p_valid = p_cs && p_hit;
    assign s_valid = s_cs && s_hit;
    assign z_valid = z_cs && z_hit;
    assign p_q = {p_d[{p_a[2:1], 1'b0, 3'd0} +: 8], p_d[{p_a[2:1], 1'b1, 3'd0} +: 8]};
    assign s_q = s_a[2] ? {s_d[39:32], s_d[47:40], s_d[55:48], s_d[63:56]} : {s_d[7:0], s_d[15:8], s_d[23:16], s_d[31:24]};
    assign z_q = z_d[{z_a[2:0], 3'd0} +: 8];

    reg        rd = 0, pend = 0;
    reg  [1:0] who = 0;
    reg [21:0] ra = 0;
    always @(posedge clk) begin
        rd <= 0;
        if (!pend && !downloading && sd_ready && !sd_busy) begin
            if (p_cs && !p_hit)      begin who <= 2'd0; ra <= p_a[24:3]; rd <= 1; pend <= 1; end
            else if (s_cs && !s_hit) begin who <= 2'd1; ra <= s_a[24:3]; rd <= 1; pend <= 1; end
            else if (z_cs && !z_hit) begin who <= 2'd2; ra <= z_a[24:3]; rd <= 1; pend <= 1; end
        end
        if (pend && sd_dout_ready) begin
            pend <= 0;
            case (who)
                2'd0: begin p_d <= sd_dout; p_t <= ra; p_v <= 1; end
                2'd1: begin s_d <= sd_dout; s_t <= ra; s_v <= 1; end
                default: begin z_d <= sd_dout; z_t <= ra; z_v <= 1; end
            endcase
        end
        if (downloading) begin p_v <= 0; s_v <= 0; z_v <= 0; pend <= 0; rd <= 0; end
    end

    assign sd_rd   = rd;
    assign sd_we   = downloading && pk_we;
    assign sd_addr = BASE_W + {7'd0, downloading ? pk_a : ra};
    assign sd_din  = pk_d;
    assign sd_be   = pk_be;
endmodule
