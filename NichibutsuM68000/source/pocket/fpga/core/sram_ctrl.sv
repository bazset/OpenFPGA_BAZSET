// BAZFRAME Pocket: Terra Cresta ROMs in the Pocket's 128K x 16 async SRAM (55 ns part).
// words 00000-0FFFF: 68000 program   words 10000-1FFFF: background tiles (gfx2)
// Each access holds the pins 7 clk (72.9 ns at 96 MHz). Tiles have priority: a new tile address is
// served within 16 clk (one pixel), the 68000 waits with DTACK until its word is in.
module sram_ctrl (
    input  logic        clk,
    input  logic        loading,
    input  logic        wr,          // one-clock request, only while loading and !wr_busy
    input  logic [16:0] wr_addr,
    input  logic [15:0] wr_data,
    output logic        wr_busy,
    input  logic        cpu_req,
    input  logic [15:0] cpu_addr,
    output logic [15:0] cpu_q,
    output logic        cpu_hit,
    input  logic        bg_hold,     // high on the pixel tick: the tile address is about to change
    input  logic [16:0] bg_addr,
    output logic  [7:0] bg_q,
    output logic [16:0] sram_a,
    inout  wire  [15:0] sram_dq,
    output logic        sram_oe_n, sram_we_n, sram_ub_n, sram_lb_n
);
    typedef enum logic [1:0] {IDLE, RD_BG, RD_CPU, WR} st_t;
    st_t st = IDLE;
    logic  [2:0] n = 0;
    logic [16:0] aq = 0;
    logic [15:0] dqo = 0, bg_w = 0;
    logic        oe_drv = 0, oe_n = 1, we_n = 1, be_n = 1;
    logic        cpu_v = 0, bg_v = 0, wpend = 0;
    logic [15:0] cpu_tag = 0, bg_tag = 0;
    logic [16:0] wa = 0;
    logic [15:0] wd = 0;

    assign sram_a = aq;
    assign sram_dq = oe_drv ? dqo : 16'hzzzz;
    assign sram_oe_n = oe_n;
    assign sram_we_n = we_n;
    assign sram_ub_n = be_n;
    assign sram_lb_n = be_n;
    assign cpu_hit = cpu_v && cpu_tag == cpu_addr;
    assign bg_q = bg_addr[0] ? bg_w[15:8] : bg_w[7:0];
    assign wr_busy = wpend || st == WR;

    wire bg_need  = !bg_v || bg_tag != bg_addr[16:1];
    wire cpu_need = cpu_req && !cpu_hit && !bg_hold;

    always_ff @(posedge clk) begin
        if (wr) begin wpend <= 1; wa <= wr_addr; wd <= wr_data; end
        if (loading) begin cpu_v <= 0; bg_v <= 0; end
        n <= n + 3'd1;
        case (st)
        IDLE: begin
            n <= 0; we_n <= 1; oe_drv <= 0; oe_n <= 1; be_n <= 1;
            if (wpend) begin
                st <= WR; wpend <= 0; aq <= wa; dqo <= wd; oe_drv <= 1; be_n <= 0;
            end else if (!loading && bg_need) begin
                st <= RD_BG; aq <= {1'b1, bg_addr[16:1]}; oe_n <= 0; be_n <= 0;
            end else if (!loading && cpu_need) begin
                st <= RD_CPU; aq <= {1'b0, cpu_addr}; oe_n <= 0; be_n <= 0;
            end
        end
        RD_BG:  if (n == 3'd6) begin bg_w <= sram_dq; bg_tag <= aq[15:0]; bg_v <= !loading; st <= IDLE; end
        RD_CPU: if (n == 3'd6) begin cpu_q <= sram_dq; cpu_tag <= aq[15:0]; cpu_v <= !loading; st <= IDLE; end
        WR: begin
            if (n == 3'd0) we_n <= 0;
            if (n == 3'd6) we_n <= 1;
            if (n == 3'd7) begin st <= IDLE; oe_drv <= 0; be_n <= 1; end
        end
        endcase
    end
endmodule
