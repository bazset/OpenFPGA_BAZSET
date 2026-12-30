derive_pll_clocks
derive_clock_uncertainty
set ram   {ic|sys_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}
set sys   {ic|sys_pll|general[1].gpll~PLL_OUTPUT_COUNTER|divclk}
set cpu   {ic|sys_pll|general[2].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid   {ic|sys_pll|general[3].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid90 {ic|sys_pll|general[4].gpll~PLL_OUTPUT_COUNTER|divclk}
# SDRAM_CLK is the inverted RAM clock (altddio), read data is taken on the second RAM edge
create_generated_clock -name dram_clk -invert -source [get_pins $ram] [get_ports dram_clk]
set_input_delay  -clock dram_clk -max 5.9 [get_ports {dram_dq[*]}]
set_input_delay  -clock dram_clk -min 2.5 [get_ports {dram_dq[*]}]
set_output_delay -clock dram_clk -max  1.5 [get_ports {dram_dq[*] dram_a[*] dram_ba[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n dram_cke}]
set_output_delay -clock dram_clk -min -0.8 [get_ports {dram_dq[*] dram_a[*] dram_ba[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n dram_cke}]
set_clock_groups -asynchronous \
    -group [get_clocks clk_74a] \
    -group [get_clocks clk_74b] \
    -group [get_clocks bridge_spiclk] \
    -group [get_clocks [list $ram $sys $cpu $vid $vid90 dram_clk]] \
    -group [get_clocks {ic|aud_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}]

set_multicycle_path -setup -end 2 -from [get_clocks dram_clk] -to [get_clocks $ram]
set_multicycle_path -setup -end 2 -to [get_registers {*spi_ds2404*|arm[*]}]
set_multicycle_path -hold  -end 1 -to [get_registers {*spi_ds2404*|arm[*]}]
set_multicycle_path -setup -end 2 -from [get_registers {*spi_ds2404*|din_s1[*]}]
set_multicycle_path -hold  -end 1 -from [get_registers {*spi_ds2404*|din_s1[*]}]
