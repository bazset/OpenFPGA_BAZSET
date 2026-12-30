
// ---- bootleg second Z80 removed: tie off what it drove ----
assign z80_b_wr_n = 1'b1, z80_b_rd_n = 1'b1, IORQ_b_n = 1'b1, MREQ_b_n = 1'b1, M1_b_n = 1'b1;
assign z80_b_addr = 16'd0, z80_b_dout = 8'd0;

// ---- program / sprite / sound ROM in SDRAM ----
af_mem mem (
    .clk(clk_sys), .pll_locked(pll_locked), .downloading(ioctl_download), .ld_done(host_done && lf_empty && !hv && !ioctl_wr),
    .ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ld_busy(ld_busy), .ld_pending(ld_pending),
    .p_cs(m68k_rom_cs), .p_addr(m68k_a[23:1]), .p_q(m68k_rom_data), .p_valid(m68k_rom_valid),
    .s_cs(sprite_rom_cs), .s_addr(sprite_rom_addr), .s_q(sprite_rom_data), .s_valid(sprite_rom_valid),
    .z_cs(z80_a_rom_cs), .z_addr(z80_a_addr), .z_q(z80_a_rom_data), .z_valid(z80_a_rom_valid),
    .sd_busy(sd_busy), .sd_ready(sd_ready), .sd_rd(sd_rd), .sd_we(sd_we), .sd_addr(sd_addr), .sd_din(sd_din),
    .sd_be(sd_be), .sd_dout(sd_dout), .sd_dout_ready(sd_dout_ready));

// ---- foreground tiles (upstream gfx2) in the async SRAM: nothing else uses it while the game runs ----
reg [15:0] sdq = 0, sdo = 0;
reg        soe = 1'b1, swe = 1'b1, sdrv = 1'b0;
always @(posedge clk_sys) begin
    sdq <= sram_dq;
    if (fg_wr) begin sram_a <= fg_wa; sdo <= fg_wd; sdrv <= 1; soe <= 1; fg_cnt <= 4'd9; end
    else if (fg_cnt != 0) begin
        fg_cnt <= fg_cnt - 4'd1;
        swe <= !(fg_cnt >= 4'd3 && fg_cnt <= 4'd8);
        if (fg_cnt == 4'd1) sdrv <= 0;
    end else begin
        swe <= 1; sdrv <= 0;
        soe <= ioctl_download;
        sram_a <= gfx2_addr[17:1];
    end
end
assign sram_dq = sdrv ? sdo : 16'hzzzz;
assign sram_oe_n = soe;
assign sram_we_n = swe;
assign sram_ub_n = 1'b0;
assign sram_lb_n = 1'b0;
// upstream's gfx2 block RAM registered its output on the pixel clock: keep that one-pixel stage.  The address
// has been stable for a whole pixel (12 clocks, 166 ns) when it is taken, enough for the 55 ns SRAM.
always @(posedge clk_sys) if (clk_6M) gfx2_dout <= gfx2_addr[0] ? sdq[15:8] : sdq[7:0];
endmodule
