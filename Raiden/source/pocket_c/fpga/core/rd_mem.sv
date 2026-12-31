// SPDX-License-Identifier: GPL-3.0-or-later
// BAZFRAME Pocket: all Raiden ROM in SDRAM. MiSTer's DDR3 sprite path becomes four SDRAM
// word reads that share controller port 3 with the OKI samples (OKI first).
module rd_mem(
    input             clk, pll_locked,
    output            sdram_ready,
    inout      [15:0] dram_dq,
    output     [12:0] dram_a,
    output     [ 1:0] dram_ba, dram_dqm,
    output            dram_cke, dram_ras_n, dram_cas_n, dram_we_n, dram_clk,
    input             ioctl_download, ioctl_wr,
    input      [26:0] ioctl_addr,
    input      [15:0] ioctl_dout,
    output            ioctl_wait,
    input      [23:0] tile_byte_addr,
    input             tile_req,
    input      [ 2:0] gfx_kind,
    output     [31:0] tile_data,
    output            tile_valid,
    input      [23:0] main_addr, sub_addr,
    input             main_req, sub_req,
    output     [15:0] main_data, sub_data,
    output            main_ready, sub_ready,
    input      [17:0] oki_addr,
    output     [ 7:0] oki_data,
    output            oki_ok,
    input      [27:0] spr_addr,          // 8-byte aligned, offset inside the sprite ROM
    input             spr_req,           // toggle
    output reg [63:0] spr_data,
    output reg        spr_ack = 0
);
wire reset = !pll_locked;

// sprite tiles: put both halves of each row side by side (same remap upstream did for DDR3)
wire        is_spr = ioctl_addr >= 27'h1C0000 && ioctl_addr < 27'h240000;
wire [26:0] a = ioctl_addr - 27'h1C0000;
wire [26:0] dl_addr = is_spr ? 27'h1C0000 + {a[26:7], a[5:2], a[6], a[1:0]} : ioctl_addr;

wire [23:0] mc_addr, sc_addr;
wire        mc_req, sc_req, mc_ready, sc_ready;
wire [15:0] mc_data, sc_data;
rom_cache #(.CACHE_BITS(13)) u_main_cache (
    .clk(clk), .reset(reset), .cpu_addr(main_addr), .cpu_req(main_req), .cpu_data(main_data), .cpu_ready(main_ready),
    .sdram_addr(mc_addr), .sdram_req(mc_req), .sdram_data(mc_data), .sdram_ready(mc_ready));
rom_cache #(.CACHE_BITS(13), .FAST_HIT(0)) u_sub_cache (
    .clk(clk), .reset(reset), .cpu_addr(sub_addr), .cpu_req(sub_req), .cpu_data(sub_data), .cpu_ready(sub_ready),
    .sdram_addr(sc_addr), .sdram_req(sc_req), .sdram_data(sc_data), .sdram_ready(sc_ready));

wire [24:1] sa0, sa1, sa2, sa3;
wire [15:0] sd0, sd1, sd2, sd3, q0, q1, q2, q3;
wire        wl0, wh0, wl1, wh1, wl2, wh2, wl3, wh3, r0, r1, r2, r3, k0, k1, k2, k3;
reg         p3_req = 0, b_ack3 = 0;
reg  [24:1] p3_addr = 0;
reg  [15:0] oki_q = 0;

rd_bridge bridge (
    .clk(clk), .reset(reset), .sdram_ready(sdram_ready),
    .ioctl_download(ioctl_download), .ioctl_wr(ioctl_wr), .ioctl_addr(dl_addr), .ioctl_dout(ioctl_dout),
    .ioctl_index(16'd0), .ioctl_wait(ioctl_wait),
    .tile_byte_addr(tile_byte_addr), .tile_req(tile_req), .gfx_kind(gfx_kind), .tile_data(tile_data), .tile_valid(tile_valid),
    .main_byte_addr(mc_addr), .main_req(mc_req), .main_data(mc_data), .main_ready(mc_ready),
    .sub_byte_addr(sc_addr), .sub_req(sc_req), .sub_data(sc_data), .sub_ready(sc_ready),
    .oki_byte_addr(oki_addr), .oki_data(oki_data), .oki_ok(oki_ok),
    .sdram_addr0(sa0), .sdram_din0(sd0), .sdram_wrl0(wl0), .sdram_wrh0(wh0), .sdram_req0(r0), .sdram_ack0(k0), .sdram_dout0(q0),
    .sdram_addr1(sa1), .sdram_din1(sd1), .sdram_wrl1(wl1), .sdram_wrh1(wh1), .sdram_req1(r1), .sdram_ack1(k1), .sdram_dout1(q1),
    .sdram_addr2(sa2), .sdram_din2(sd2), .sdram_wrl2(wl2), .sdram_wrh2(wh2), .sdram_req2(r2), .sdram_ack2(k2), .sdram_dout2(q2),
    .sdram_addr3(sa3), .sdram_din3(sd3), .sdram_wrl3(wl3), .sdram_wrh3(wh3), .sdram_req3(r3), .sdram_ack3(b_ack3), .sdram_dout3(oki_q));

// port 3 arbiter
reg       busy = 0, for_oki = 0;
reg [1:0] n = 0;
wire [23:0] spr_word = 24'h0E0000 + {spr_addr[23:3], n};
always @(posedge clk) begin
    if (reset) begin busy <= 0; b_ack3 <= r3; n <= 0; spr_ack <= spr_req; p3_req <= k3; end
    else if (!busy) begin
        if (r3 != b_ack3 && n == 0) begin p3_addr <= sa3; p3_req <= ~p3_req; busy <= 1; for_oki <= 1; end
        else if (spr_req != spr_ack) begin p3_addr <= {2'b00, spr_word[21:0]}; p3_req <= ~p3_req; busy <= 1; for_oki <= 0; end
    end else if (p3_req == k3) begin
        busy <= 0;
        if (for_oki) begin oki_q <= q3; b_ack3 <= r3; end
        else begin
            spr_data <= {q3, spr_data[63:16]};
            n <= n + 2'd1;
            if (n == 2'd3) spr_ack <= spr_req;
        end
    end
end

wire dqml, dqmh;
assign dram_dqm = {dqmh, dqml};
sdram ctrl (
    .SDRAM_DQ(dram_dq), .SDRAM_A(dram_a), .SDRAM_DQML(dqml), .SDRAM_DQMH(dqmh), .SDRAM_BA(dram_ba), .SDRAM_nCS(),
    .SDRAM_nWE(dram_we_n), .SDRAM_nRAS(dram_ras_n), .SDRAM_nCAS(dram_cas_n), .SDRAM_CLK(dram_clk), .SDRAM_CKE(dram_cke),
    .ready(sdram_ready), .init(!pll_locked), .clk(clk), .prio_mode(2'd2),
    .addr0(sa0), .wrl0(wl0), .wrh0(wh0), .din0(sd0), .dout0(q0), .req0(r0), .ack0(k0),
    .addr1(sa1), .wrl1(wl1), .wrh1(wh1), .din1(sd1), .dout1(q1), .req1(r1), .ack1(k1),
    .addr2(sa2), .wrl2(wl2), .wrh2(wh2), .din2(sd2), .dout2(q2), .req2(r2), .ack2(k2),
    .addr3(p3_addr), .wrl3(1'b0), .wrh3(1'b0), .din3(16'd0), .dout3(q3), .req3(p3_req), .ack3(k3));
endmodule
