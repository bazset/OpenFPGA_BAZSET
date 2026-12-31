`default_nettype wire
// SPDX-License-Identifier: GPL-3.0-or-later
// BAZFRAME Pocket: Raiden II / DX memory. Program, tiles, text and both OKI ROMs in SDRAM;
// the 8 MB sprite ROM in PSRAM (cram0 die 0), decrypted as it is fetched.
module r2_mem(
    input             clk, pll_locked,
    output            sdram_ready,
    inout      [15:0] dram_dq,
    output     [12:0] dram_a,
    output     [ 1:0] dram_ba, dram_dqm,
    output            dram_cke, dram_ras_n, dram_cas_n, dram_we_n, dram_clk,
    output     [21:16] cram_a,
    inout      [15:0] cram_dq,
    output reg        cram_adv_n = 1, cram_ce_n = 1, cram_oe_n = 1, cram_we_n = 1,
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
    input      [18:0] oki_addr,
    output     [ 7:0] oki_data,
    output            oki_ok,
    input      [18:0] oki2_addr,
    output reg [ 7:0] oki2_data = 0,
    output reg        oki2_ok = 0,
    input      [23:0] spr_addr,
    input             spr_req,
    output     [31:0] spr_data,
    output reg        spr_valid = 0
);
wire reset = !pll_locked;

// ---- download routing (MRA index-0 image) ----
wire is_spr  = ioctl_addr >= 27'h600000 && ioctl_addr < 27'hE00000;
wire is_oki2 = ioctl_addr >= 27'hE00000 && ioctl_addr < 27'hE40000;
wire is_prg2 = ioctl_addr >= 27'hF00000;
wire is_sd   = ioctl_addr <  27'h560000 || is_oki2 || is_prg2;
wire [26:0] sd_dl_addr = is_prg2 ? ioctl_addr - 27'h900000 :             // byte 0x600000
                         is_oki2 ? ioctl_addr - 27'hE00000 + 27'h580000 : ioctl_addr;
wire bridge_wait;
reg  wr_pend = 0;
assign ioctl_wait = bridge_wait | wr_pend;

wire [23:0] mc_addr, sc_addr;
wire        mc_req, sc_req, mc_ready, sc_ready;
wire [15:0] mc_data, sc_data;
rom_cache #(.CACHE_BITS(12)) u_main_cache (
    .clk(clk), .reset(reset), .cpu_addr(main_addr), .cpu_req(main_req), .cpu_data(main_data), .cpu_ready(main_ready),
    .sdram_addr(mc_addr), .sdram_req(mc_req), .sdram_data(mc_data), .sdram_ready(mc_ready));
rom_cache #(.CACHE_BITS(9)) u_sub_cache (
    .clk(clk), .reset(reset), .cpu_addr(sub_addr), .cpu_req(sub_req), .cpu_data(sub_data), .cpu_ready(sub_ready),
    .sdram_addr(sc_addr), .sdram_req(sc_req), .sdram_data(sc_data), .sdram_ready(sc_ready));

wire [24:1] sa0, sa1, sa2, sa3;
wire [15:0] sd0, sd1, sd2, sd3, q0, q1, q2, q3;
wire        wl0, wh0, wl1, wh1, wl2, wh2, wl3, wh3, r0, r1, r2, r3, k0, k1, k2, k3;
reg         p3_req = 0, b_ack3 = 0;
reg  [24:1] p3_addr = 0;
reg  [15:0] oki_q = 0;

r2_bridge bridge (
    .board_dx(1'b0),
    .clk(clk), .reset(reset), .sdram_ready(sdram_ready),
    .ioctl_download(ioctl_download), .ioctl_wr(ioctl_wr && is_sd), .ioctl_addr(sd_dl_addr), .ioctl_dout(ioctl_dout),
    .ioctl_index(16'd0), .ioctl_wait(bridge_wait),
    .tile_byte_addr(tile_byte_addr), .tile_req(tile_req), .gfx_kind(gfx_kind), .tile_data(tile_data), .tile_valid(tile_valid),
    .main_byte_addr(mc_addr), .main_req(mc_req), .main_data(mc_data), .main_ready(mc_ready),
    .sub_byte_addr(sc_addr), .sub_req(sc_req), .sub_data(sc_data), .sub_ready(sc_ready),
    .oki_byte_addr(oki_addr), .oki_data(oki_data), .oki_ok(oki_ok),
    .sdram_addr0(sa0), .sdram_din0(sd0), .sdram_wrl0(wl0), .sdram_wrh0(wh0), .sdram_req0(r0), .sdram_ack0(k0), .sdram_dout0(q0),
    .sdram_addr1(sa1), .sdram_din1(sd1), .sdram_wrl1(wl1), .sdram_wrh1(wh1), .sdram_req1(r1), .sdram_ack1(k1), .sdram_dout1(q1),
    .sdram_addr2(sa2), .sdram_din2(sd2), .sdram_wrl2(wl2), .sdram_wrh2(wh2), .sdram_req2(r2), .sdram_ack2(k2), .sdram_dout2(q2),
    .sdram_addr3(sa3), .sdram_din3(sd3), .sdram_wrl3(wl3), .sdram_wrh3(wh3), .sdram_req3(r3), .sdram_ack3(b_ack3), .sdram_dout3(oki_q));

// ---- SDRAM port 3: OKI1 (through the bridge) and OKI2 ----
reg        busy = 0, for_oki1 = 0;
reg [18:0] oki2_have = 19'h7FFFF;
wire       oki2_need = oki2_addr != oki2_have;
wire [23:0] oki2_word = 24'h2C0000 + {6'd0, oki2_have[18:1]};
reg        go2 = 0;
always @(posedge clk) begin
    if (reset || ioctl_download) begin busy <= 0; go2 <= 0; b_ack3 <= r3; p3_req <= k3; oki2_have <= 19'h7FFFF; oki2_ok <= 0; end
    else begin
        if (oki2_need) oki2_ok <= 0;
        if (go2) begin p3_addr <= {2'b00, oki2_word[21:0]}; p3_req <= ~p3_req; go2 <= 0; end
        else if (!busy) begin
            if (r3 != b_ack3) begin p3_addr <= sa3; p3_req <= ~p3_req; busy <= 1; for_oki1 <= 1; end
            else if (oki2_need) begin oki2_have <= oki2_addr; go2 <= 1; busy <= 1; for_oki1 <= 0; end
        end else if (p3_req == k3) begin
            busy <= 0;
            if (for_oki1) begin oki_q <= q3; b_ack3 <= r3; end
            else begin oki2_data <= oki2_have[0] ? q3[15:8] : q3[7:0]; oki2_ok <= !oki2_need; end
        end
    end
end

wire dqml, dqmh;
assign dram_dqm = {dqmh, dqml};
sdram ctrl (
    .SDRAM_DQ(dram_dq), .SDRAM_A(dram_a), .SDRAM_DQML(dqml), .SDRAM_DQMH(dqmh), .SDRAM_BA(dram_ba), .SDRAM_nCS(),
    .SDRAM_nWE(dram_we_n), .SDRAM_nRAS(dram_ras_n), .SDRAM_nCAS(dram_cas_n), .SDRAM_CLK(dram_clk), .SDRAM_CKE(dram_cke),
    .ready(sdram_ready), .init(!pll_locked), .clk(clk), .prio_mode(2'd1),       // tiles first: they have the line deadline
    .addr0(sa0), .wrl0(wl0), .wrh0(wh0), .din0(sd0), .dout0(q0), .req0(r0), .ack0(k0),
    .addr1(sa1), .wrl1(wl1), .wrh1(wh1), .din1(sd1), .dout1(q1), .req1(r1), .ack1(k1),
    .addr2(sa2), .wrl2(wl2), .wrh2(wh2), .din2(sd2), .dout2(q2), .req2(r2), .ack2(k2),
    .addr3(p3_addr), .wrl3(1'b0), .wrh3(1'b0), .din3(16'd0), .dout3(q3), .req3(p3_req), .ack3(k3));

// ---- PSRAM: asynchronous, multiplexed address/data, one word per access ----
reg  [15:0] c_out = 0, c_in = 0, lo = 0, raw_hi = 0;
reg         c_drive = 0;
reg  [21:0] c_a = 0;
reg  [ 3:0] ph = 0;
reg  [ 2:0] cs = 0;         // 0 idle, 1 write, 2 read low, 3 read high, 4 decrypt, 5 done
reg  [21:0] widx = 0;
reg  [15:0] w_data = 0;
reg  [21:0] w_addr = 0;
assign cram_dq = c_drive ? c_out : 16'hzzzz;
assign cram_a  = c_a[21:16];
wire [26:0] spr_off = ioctl_addr - 27'h600000;

raiden2_sprite_decrypt u_dec (.clk(clk), .widx(widx), .din({raw_hi, lo}), .dout(spr_data));

task start(input [21:0] a); begin c_a <= a; c_out <= a[15:0]; c_drive <= 1; cram_ce_n <= 0; cram_adv_n <= 0; ph <= 0; end endtask

always @(posedge clk) begin
    c_in <= cram_dq;
    spr_valid <= 0;
    if (ioctl_download && ioctl_wr && is_spr) begin wr_pend <= 1; w_addr <= spr_off[22:1]; w_data <= ioctl_dout; end
    if (reset) begin cs <= 0; wr_pend <= 0; cram_ce_n <= 1; cram_adv_n <= 1; cram_oe_n <= 1; cram_we_n <= 1; c_drive <= 0; end
    else case (cs)
        0: if (wr_pend) begin start(w_addr); cs <= 1; end
           else if (spr_req && !spr_valid && !ioctl_download) begin start({spr_addr[22:2], 1'b0}); widx <= spr_addr[23:2]; cs <= 2; end
        1: begin                                  // write: address 2 clk, then WE low 5 clk
              ph <= ph + 1'd1;
              if (ph == 1) cram_adv_n <= 1;
              if (ph == 2) begin c_out <= w_data; cram_we_n <= 0; end
              if (ph == 7) cram_we_n <= 1;
              if (ph == 8) begin cram_ce_n <= 1; c_drive <= 0; wr_pend <= 0; cs <= 0; end
           end
        2, 3: begin                               // read: data sampled 8 clk (100 ns) after CE
              ph <= ph + 1'd1;
              if (ph == 1) cram_adv_n <= 1;
              if (ph == 2) c_drive <= 0;
              if (ph == 3) cram_oe_n <= 0;
              if (ph == 8) begin
                  cram_oe_n <= 1; cram_ce_n <= 1;
                  if (cs == 2) lo <= c_in; else raw_hi <= c_in;
              end
              if (ph == 9) begin
                  if (cs == 2) begin start({c_a[21:1], 1'b1}); cs <= 3; end
                  else begin cs <= 4; ph <= 0; end
              end
           end
        4: begin ph <= ph + 1'd1; if (ph == 2) begin spr_valid <= 1; cs <= 5; end end
        5: if (!spr_req) cs <= 0;
        default: cs <= 0;
    endcase
end
endmodule
