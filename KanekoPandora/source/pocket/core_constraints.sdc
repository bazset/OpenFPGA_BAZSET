derive_pll_clocks
derive_clock_uncertainty
set sys   {ic|sys_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}
set dramc {ic|sys_pll|general[1].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid   {ic|sys_pll|general[2].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid90 {ic|sys_pll|general[3].gpll~PLL_OUTPUT_COUNTER|divclk}
create_generated_clock -name dram_clk -source [get_pins $dramc] [get_ports dram_clk]
# SDR SDRAM, CL2: tAC 6.0 / tOH 2.5 out of the chip, setup 1.5 / hold 0.8 into it, 0.4 ns board.
# The core captures reads on the falling edge of the system clock.
set_input_delay  -clock dram_clk -max 6.4 [get_ports {dram_dq[*]}]
set_input_delay  -clock dram_clk -min 2.5 [get_ports {dram_dq[*]}]
set_output_delay -clock dram_clk -max  1.5 [get_ports {dram_dq[*] dram_a[*] dram_ba[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]
set_output_delay -clock dram_clk -min -0.8 [get_ports {dram_dq[*] dram_a[*] dram_ba[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]
set_clock_groups -asynchronous \
    -group [get_clocks clk_74a] \
    -group [get_clocks clk_74b] \
    -group [get_clocks bridge_spiclk] \
    -group [get_clocks [list $sys $vid $vid90 dram_clk]] \
    -group [get_clocks {ic|aud_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}]
# game select / bank XOR: written only while the game is in reset (upstream Template.sdc)
set_false_path -from [get_registers -nowarn {*|kp_top:game|cfg_hu *|kp_top:game|cfg_ab *|kp_top:game|cfg_dj *|kp_top:game|cfg_calc1 *|kp_top:game|bankxor[*]}]
