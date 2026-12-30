// Replaces upstream rtl/pll: 72 MHz system + 72 MHz SDRAM clock (270 deg) + 6 MHz video (+90 deg) from 74.25 MHz
module pll (input wire refclk, input wire rst, output wire outclk_0, output wire outclk_1,
            output wire outclk_2, output wire outclk_3, output wire locked);
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(4),
    .output_clock_frequency0("72.000000 MHz"), .phase_shift0("0 ps"),     .duty_cycle0(50),
    .output_clock_frequency1("72.000000 MHz"), .phase_shift1("10417 ps"),     .duty_cycle1(50),
    .output_clock_frequency2("6.000000 MHz"),  .phase_shift2("0 ps"),     .duty_cycle2(50),
    .output_clock_frequency3("6.000000 MHz"),  .phase_shift3("41667 ps"), .duty_cycle3(50),
    .pll_type("General"), .pll_subtype("General")
) sys_pll (.rst(rst), .refclk(refclk), .outclk({outclk_3, outclk_2, outclk_1, outclk_0}), .locked(locked), .fboutclk(), .fbclk(1'b0));
endmodule
