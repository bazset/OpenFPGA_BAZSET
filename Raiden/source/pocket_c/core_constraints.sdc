derive_pll_clocks
derive_clock_uncertainty
set sys   {ic|sys_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}
set dramc {ic|sys_pll|general[1].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid   {ic|sys_pll|general[2].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid90 {ic|sys_pll|general[3].gpll~PLL_OUTPUT_COUNTER|divclk}
create_generated_clock -name dram_clk -source [get_pins $dramc] [get_ports dram_clk]
# SDRAM: the chip clock leads the system clock by 1.5 ns (80 MHz, CL3)
set_input_delay  -clock dram_clk -max 5.9 [get_ports {dram_dq[*]}]
set_input_delay  -clock dram_clk -min 2.5 [get_ports {dram_dq[*]}]
set_multicycle_path -setup -end 2 -from [get_clocks dram_clk] -to [get_clocks $sys]
set_output_delay -clock dram_clk -max  1.5 [get_ports {dram_dq[*] dram_a[*] dram_ba[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n dram_cke}]
set_output_delay -clock dram_clk -min -0.8 [get_ports {dram_dq[*] dram_a[*] dram_ba[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n dram_cke}]
set_clock_groups -asynchronous \
    -group [get_clocks clk_74a] \
    -group [get_clocks clk_74b] \
    -group [get_clocks bridge_spiclk] \
    -group [get_clocks [list $sys $vid $vid90 dram_clk]] \
    -group [get_clocks {ic|aud_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}]

# x86sv V30: clock-enabled logic; the enable generator never issues two closer than five clocks (CE_GAP_MIN)
set x86 [get_registers {*|x86sv_v30:u_core|*}]
set_multicycle_path -setup 2 -from $x86 -to $x86
set_multicycle_path -hold  1 -from $x86 -to $x86

# T80 is clock-enabled at about 3.6 MHz
set z80 [get_registers {*|T80s:u_z80|*}]
set_multicycle_path -setup 2 -from $z80 -to $z80
set_multicycle_path -hold  1 -from $z80 -to $z80
