// ---- BAZFRAME Pocket: Bally Midway MCR ----
assign bridge_endian_little = 0;
assign user1 = 1'bZ;
// SDRAM unused: every ROM sits in block RAM
assign dram_a = 13'd0;
assign dram_ba = 2'd0;
assign dram_dq = 16'bZ;
assign dram_dqm = 2'b11;
assign dram_clk = 1'b0;
assign dram_cke = 1'b0;
assign dram_ras_n = 1'b1;
assign dram_cas_n = 1'b1;
assign dram_we_n = 1'b1;

wire clk_sys, clk_vid, clk_vid90, clk_aud, sys_locked, aud_locked;
wire pll_locked = sys_locked && aud_locked;
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(3),
    .output_clock_frequency0("80.000000 MHz"), .phase_shift0("0 ps"),     .duty_cycle0(50),
    .output_clock_frequency1("10.000000 MHz"), .phase_shift1("0 ps"),     .duty_cycle1(50),
    .output_clock_frequency2("10.000000 MHz"), .phase_shift2("25000 ps"), .duty_cycle2(50),
    .pll_type("General"), .pll_subtype("General")
) sys_pll (.rst(1'b0), .refclk(clk_74a), .outclk({clk_vid90, clk_vid, clk_sys}), .locked(sys_locked), .fboutclk(), .fbclk(1'b0));
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(1), .output_clock_frequency0("12.288000 MHz"), .phase_shift0("0 ps"), .duty_cycle0(50),
    .pll_type("General"), .pll_subtype("General")
) aud_pll (.rst(1'b0), .refclk(clk_74a), .outclk(clk_aud), .locked(aud_locked), .fboutclk(), .fbclk(1'b0));

assign video_rgb_clock    = clk_vid;
assign video_rgb_clock_90 = clk_vid90;
assign audio_mclk         = clk_aud;
