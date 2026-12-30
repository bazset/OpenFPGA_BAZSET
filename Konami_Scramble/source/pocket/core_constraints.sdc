derive_pll_clocks
derive_clock_uncertainty

# SDRAM is not used by this core (the whole ROM set is in block RAM).
set_clock_groups -asynchronous \
 -group [get_clocks bridge_spiclk] -group [get_clocks clk_74a] -group [get_clocks clk_74b] \
 -group [get_clocks {*sys_pll|*divclk}] \
 -group [get_clocks {*aud_pll|*divclk}]
