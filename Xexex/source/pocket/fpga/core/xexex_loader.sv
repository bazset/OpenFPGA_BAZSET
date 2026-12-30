// BAZFRAME Pocket ROM loader for Xexex. Packs APF bridge words into 16-bit SDRAM writes
// (rule 19: never one SDRAM write per byte). Image = MRA ROM index 0, loaded at bridge 0x10000000.
// EEPROM default (128 bytes) at bridge 0x20000000.
`default_nettype none
module xexex_loader (
    input  wire        clk_74a, clk,
    input  wire        bridge_wr,
    input  wire [31:0] bridge_addr, bridge_wr_data,
    input  wire        allcomplete,
    output wire        downloading,
    // SDRAM programming port
    output reg  [21:0] prog_addr, output reg [15:0] prog_data, output reg [1:0] prog_ba,
    output reg         prog_we = 0,
    input  wire        prog_ack, prog_rdy,
    // EEPROM bytes, on the game's ioctl port
    output reg  [25:0] ioctl_addr, output reg [7:0] ioctl_dout,
    output reg         ioctl_wr = 0, ioctl_ram = 0,
    output reg         overflow = 0,
    output wire [1:0]  stage,
    // APF target dataslot read (clk_74a): the core pulls the ROM in chunks, so the FIFO cannot overflow
    input  wire        host_reset_n, tgt_done,
    input  wire [2:0]  tgt_err,
    output reg         tgt_read = 0,
    output reg  [31:0] tgt_off = 0, tgt_addr = 32'h10000000, tgt_len = 0,
    output reg [31:0]  sum0 = 0, sum1 = 0, sum2 = 0, sum3 = 0
);
    // ---- clk_74a -> clk FIFO, gray pointers ----
    localparam AW = 11;                                       // 2048 words = one chunk
    (* ramstyle = "M10K" *) reg [56:0] fifo [0:(1<<AW)-1];   // {is_nvram, addr[23:0], data[31:0]}
    reg [AW:0] wbin = 0, wgray = 0, rbin = 0, rgray = 0, wg1 = 0, wg2 = 0, rg1 = 0, rg2 = 0;
    wire is_rom = bridge_addr[31:24] == 8'h10, is_nv = bridge_addr[31:24] == 8'h20;
    wire full = wgray == {~rg2[AW:AW-1], rg2[AW-2:0]};
    wire push = bridge_wr && (is_rom || is_nv);
    always @(posedge clk_74a) begin
        rg1 <= rgray; rg2 <= rg1;
        overflow <= overflow | (push && full) | load_err;
        if (push && !full) begin
            fifo[wbin[AW-1:0]] <= {is_nv, bridge_addr[23:0], bridge_wr_data};
            wbin  <= wbin + 1'd1;
            wgray <= (wbin + 1'd1) ^ ((wbin + 1'd1) >> 1);
        end
    end

    localparam [31:0] ROM_LEN = 32'h00B60000, CHUNK = 32'd8192;
    reg [1:0] rs = 0; reg [3:0] wt = 0; reg fetched = 0, load_err = 0;
    always @(posedge clk_74a) case (rs)
        2'd0: if (allcomplete && host_reset_n && !fetched && wgray == rg2) begin   // FIFO drained
                tgt_addr <= 32'h10000000 + tgt_off;
                tgt_len  <= ROM_LEN - tgt_off > CHUNK ? CHUNK : ROM_LEN - tgt_off;
                rs <= 2'd1;
            end
        2'd1: begin tgt_read <= 1; wt <= 4'd15; rs <= 2'd2; end
        2'd2: if (wt != 0) wt <= wt - 4'd1; else begin tgt_read <= 0; rs <= 2'd3; end
        2'd3: if (tgt_done) begin
                if (tgt_err != 0) load_err <= 1;
                fetched <= fetched | (tgt_off + tgt_len >= ROM_LEN || tgt_err != 0);
                if (!(tgt_off + tgt_len >= ROM_LEN || tgt_err != 0)) tgt_off <= tgt_off + tgt_len;
                rs <= 2'd0;
            end
    endcase
    assign stage = fetched ? 2'd2 : rs == 2'd0 ? 2'd0 : 2'd1;
    reg loaded = 0;
    assign downloading = ~loaded;
    reg f1 = 0, f2 = 0;
    always @(posedge clk) begin f1 <= fetched; f2 <= f1; end

    reg [56:0] q;
    always @(posedge clk) q <= fifo[rbin[AW-1:0]];

    // Same remap as jtxexex_game pre_addr, then jtframe_dwnld's bank split
    wire        nv   = q[56];
    reg         half = 0;
    wire [25:0] a    = {2'd0, q[55:34], half, 1'b0};
    wire [25:0] rel  = a - 26'h4E0000;
    wire [25:0] pre  = (a >= 26'h4E0000 && a < 26'h560000) ?
                       (rel[2] ? 26'h180000 : 26'h4E0000) + {8'd0, rel[18:3], rel[1:0]} : a;
    wire [1:0]  bank = pre >= 26'h760000 ? 2'd3 : pre >= 26'h560000 ? 2'd2 : pre >= 26'h1C0000 ? 2'd1 : 2'd0;
    wire [25:0] offs = pre - (bank == 3 ? 26'h760000 : bank == 2 ? 26'h560000 : bank == 1 ? 26'h1C0000 : 26'd0);

    localparam IDLE = 0, FETCH = 1, ISSUE = 2, WAIT = 3, NEXT = 4, NVW = 5;
    reg [2:0] st = IDLE;
    reg [1:0] nvb = 0;
    reg [2:0] nvt = 0;
    wire      empty = rgray == wg2;

    always @(posedge clk) begin
        wg1 <= wgray; wg2 <= wg1;
        ioctl_wr <= 0;
        case (st)
            IDLE: begin
                ioctl_ram <= 0; half <= 0; nvb <= 0;
                if (!empty) st <= FETCH;
                loaded <= loaded | (empty && f2);
            end
            FETCH: st <= nv ? NVW : ISSUE;      // q is now the head entry
            ISSUE: begin
                prog_addr <= offs[22:1];
                prog_ba   <= bank;
                prog_data <= half ? {q[7:0], q[15:8]} : {q[23:16], q[31:24]};
                prog_we   <= 1;
                st <= WAIT;
            end
            WAIT: begin
                if (prog_ack) prog_we <= 0;
                if (prog_rdy) begin
                    if (!(a >= 26'h180000 && a < 26'h1C0000))     // filler, overwritten by the LVCO remap
                        case (prog_ba)
                            0: sum0 <= sum0 + ({16'd0, prog_data} ^ {10'd0, prog_addr});
                            1: sum1 <= sum1 + ({16'd0, prog_data} ^ {10'd0, prog_addr});
                            2: sum2 <= sum2 + ({16'd0, prog_data} ^ {10'd0, prog_addr});
                            3: sum3 <= sum3 + ({16'd0, prog_data} ^ {10'd0, prog_addr});
                        endcase
                    half <= 1;
                    st <= half ? NEXT : ISSUE;
                end
            end
            NVW: begin
                ioctl_ram  <= 1;
                ioctl_addr <= {19'd0, q[38:34], nvb};
                ioctl_dout <= q[31 - 8*nvb -: 8];
                ioctl_wr   <= nvt == 3'd0;
                nvt <= nvt + 3'd1;
                if (nvt == 3'd7) begin nvb <= nvb + 1'd1; if (nvb == 2'd3) st <= NEXT; end
            end
            NEXT: begin
                rbin  <= rbin + 1'd1;
                rgray <= (rbin + 1'd1) ^ ((rbin + 1'd1) >> 1);
                st <= IDLE;
            end
        endcase
    end
endmodule
`default_nettype wire
