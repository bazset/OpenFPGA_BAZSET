derive_pll_clocks
derive_clock_uncertainty

# SDRAM clock = inverted 48 MHz sys clock, out of an altddio. Real I/O constraints, never a false path.
create_generated_clock -name dram_clk_pin -invert \
  -source [get_pins -compatibility_mode {*|sys_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}] [get_ports {dram_clk}]

set_clock_groups -asynchronous \
 -group [get_clocks bridge_spiclk] -group [get_clocks clk_74a] -group [get_clocks clk_74b] \
 -group [get_clocks {*sys_pll|*divclk dram_clk_pin}] \
 -group [get_clocks {*aud_pll|*divclk}]

# SDR SDRAM: tAC (CL2) 6.0 ns and tOH 2.5 ns from the chip, setup 1.5 / hold 0.8 ns into it, 0.4 ns board
set_input_delay  -clock dram_clk_pin -max  6.4 [get_ports {dram_dq[*]}]
set_input_delay  -clock dram_clk_pin -min  2.5 [get_ports {dram_dq[*]}]
set_output_delay -clock dram_clk_pin -max  1.5 [get_ports {dram_dq[*] dram_a[*] dram_ba[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]
set_output_delay -clock dram_clk_pin -min -0.8 [get_ports {dram_dq[*] dram_a[*] dram_ba[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]
