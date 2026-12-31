// wickerwaka's ddr_if (64-bit, Avalon-style bursts) on one Pocket PSRAM (16-bit, muxed address/data) in
// synchronous burst mode, clk = 53.372 MHz. AS1C8M16: fixed latency, WAIT marks each word, continuous burst.
// cram_clk is clk inverted: everything launched on posedge clk is sampled half a cycle later by the chip,
// and dq/WAIT are captured on negedge clk, one chip clock after the chip launched them.
// A burst is cut every 32 64-bit words, to stay inside tCEM (4us).
// Only offset[22:0] of the DDR address is used (8MB, die 0): frame buffers, sprite graphics, map and zoom.
module pocket_ddr_psram #(parameter INIT_CYCLES = 16'd10000) (   // >150us after power up
    input             clk,
    input             reset,

    ddr_if.from_host  ddr,

    output reg [21:16] cram_a,
    inout      [15:0] cram_dq,
    input             cram_wait,
    output            cram_clk,
    output reg        cram_adv_n = 1,
    output reg        cram_cre = 0,
    output reg        cram_ce0_n = 1,
    output            cram_ce1_n,
    output reg        cram_oe_n = 1,
    output reg        cram_we_n = 1,
    output reg        cram_ub_n = 1,
    output reg        cram_lb_n = 1
);
    // sync, fixed latency, code 4, WAIT active high and during the delay, half drive, no wrap, continuous
    localparam [15:0] BCR = 16'h641F;

    typedef enum logic [2:0] { INIT, CFG, IDLE, START, ADDR, RD, WR, GAP } state_t;
    state_t state = INIT;

    reg        clk_on = 0;
    reg [15:0] count = 0;
    reg        writing;
    reg [19:0] word;            // next 64-bit word address
    reg  [1:0] half;
    reg  [1:0] skip;            // samples that are older than the burst
    reg  [7:0] left = 0;        // read: words still to do
    reg  [7:0] wleft = 0;       // write: beats still to accept
    reg  [5:0] run;             // words in this burst
    reg [63:0] data, rdata, ndata;
    reg  [7:0] be, nbe;
    reg        nvalid = 0;
    reg        nvalid_at_cut = 0;
    reg        ready = 0;
    reg        drive = 0;
    reg [15:0] dq_out;
    reg [15:0] dq_in;
    reg        wait_in;

    always_ff @(negedge clk) begin
        dq_in <= cram_dq;
        wait_in <= cram_wait;
    end

    altddio_out #(.width(1), .intended_device_family("Cyclone V")) clkout (
        .datain_h(1'b0), .datain_l(clk_on), .outclock(clk), .dataout(cram_clk),
        .aclr(1'b0), .aset(1'b0), .oe(1'b1), .outclocken(1'b1), .sclr(1'b0), .sset(1'b0), .oe_out());

    assign cram_dq = drive ? dq_out : 16'hzzzz;
    assign cram_ce1_n = 1;
    assign ddr.rdata = rdata;
    assign ddr.rdata_ready = ready;

    // a write beat is taken in IDLE, or into the next-beat buffer while a write runs
    wire stream = writing && wleft != 0 && !nvalid && (state == START || state == ADDR || state == WR || state == GAP);
    assign ddr.busy = !(state == IDLE || (stream && ddr.write));     // a read waits for IDLE

    wire [21:0] haddr = { word, 2'b00 };

    always_ff @(posedge clk) begin
        ready <= 0;
        if (stream && ddr.write) begin
            ndata <= ddr.wdata; nbe <= ddr.byteenable; nvalid <= 1; wleft <= wleft - 8'd1;
        end

        case (state)
            INIT: begin
                count <= count + 1'd1;
                if (count == INIT_CYCLES) begin count <= 0; state <= CFG; end
            end

            // Asynchronous write of the bus configuration register (CRE high, A[19:18] = 10), clock stopped
            CFG: begin
                count <= count + 1'd1;
                case (count[5:0])
                    6'd0:  begin cram_cre <= 1; cram_a <= 6'b001000; dq_out <= BCR; drive <= 1; end
                    6'd2:  begin cram_ce0_n <= 0; cram_adv_n <= 0; end
                    6'd6:  cram_adv_n <= 1;
                    6'd8:  cram_we_n <= 0;
                    6'd16: cram_we_n <= 1;
                    6'd18: cram_ce0_n <= 1;
                    6'd20: begin cram_cre <= 0; drive <= 0; end
                    6'd32: begin clk_on <= 1; state <= IDLE; end
                    default: ;
                endcase
            end

            IDLE: begin
                if (ddr.write) begin
                    writing <= 1;
                    data <= ddr.wdata;
                    be <= ddr.byteenable;
                    word <= ddr.addr[22:3];
                    wleft <= ddr.burstcnt - 8'd1;
                    state <= START;
                end else if (ddr.read) begin
                    writing <= 0;
                    word <= ddr.addr[22:3];
                    left <= ddr.burstcnt;
                    state <= START;
                end
            end

            START: begin
                cram_ce0_n <= 0;
                cram_adv_n <= 0;
                cram_we_n <= ~writing;
                cram_a <= haddr[21:16];
                dq_out <= haddr[15:0];
                drive <= 1;
                cram_ub_n <= 0;
                cram_lb_n <= 0;
                half <= 0;
                run <= 0;
                skip <= 2'd2;
                state <= ADDR;
            end

            // The chip takes the address in the middle of this cycle
            ADDR: begin
                cram_adv_n <= 1;
                cram_we_n <= 1;
                if (writing) begin
                    dq_out <= data[15:0];
                    cram_ub_n <= ~be[1]; cram_lb_n <= ~be[0];
                    state <= WR;
                end else begin
                    drive <= 0;
                    state <= RD;
                end
            end

            RD: begin
                cram_oe_n <= 0;
                if (skip != 0) skip <= skip - 1'd1;
                else if (!wait_in) begin
                    rdata[half*16 +: 16] <= dq_in;
                    half <= half + 1'd1;
                    if (half == 2'd3) begin
                        ready <= 1;
                        left <= left - 8'd1;
                        word <= word + 1'd1;
                        run <= run + 1'd1;
                        if (left == 8'd1 || run == 6'd31) begin
                            cram_ce0_n <= 1; cram_oe_n <= 1;
                            state <= GAP;
                        end
                    end
                end
            end

            // wait_in low: the chip took dq_out on the edge that just passed
            WR: begin
                if (skip != 0) skip <= skip - 1'd1;
                if (skip == 0 && !wait_in) begin
                    half <= half + 1'd1;
                    case (half)
                        2'd0: begin dq_out <= data[31:16]; cram_ub_n <= ~be[3]; cram_lb_n <= ~be[2]; end
                        2'd1: begin dq_out <= data[47:32]; cram_ub_n <= ~be[5]; cram_lb_n <= ~be[4]; end
                        2'd2: begin dq_out <= data[63:48]; cram_ub_n <= ~be[7]; cram_lb_n <= ~be[6]; end
                        2'd3: begin
                            word <= word + 1'd1;
                            run <= run + 1'd1;
                            if (nvalid) begin
                                data <= ndata; be <= nbe; nvalid <= 0;
                                dq_out <= ndata[15:0]; cram_ub_n <= ~nbe[1]; cram_lb_n <= ~nbe[0];
                            end
                            if (!nvalid || run == 6'd31) begin
                                cram_ce0_n <= 1; drive <= 0;
                                state <= GAP;
                            end
                        end
                    endcase
                end
            end

            // CE high for one cycle, then the rest of the transfer, if there is some
            GAP: begin
                if (writing) begin
                    // data/be already hold the next beat if the burst was cut at 32 words
                    if (run == 6'd32 && nvalid_at_cut) state <= START;
                    else if (nvalid) begin data <= ndata; be <= nbe; nvalid <= 0; state <= START; end
                    else if (wleft == 0) state <= IDLE;
                end else begin
                    state <= left != 0 ? START : IDLE;
                end
            end

            default: state <= IDLE;
        endcase

        if (state == WR && skip == 0 && !wait_in && half == 2'd3) nvalid_at_cut <= nvalid;
        else if (state == START) nvalid_at_cut <= 0;

        if (reset) begin
            state <= INIT; count <= 0; clk_on <= 0; wleft <= 0; left <= 0; nvalid <= 0; ready <= 0; drive <= 0;
            cram_ce0_n <= 1; cram_oe_n <= 1; cram_we_n <= 1; cram_adv_n <= 1; cram_cre <= 0;
        end
    end

endmodule
