derive_pll_clocks
derive_clock_uncertainty
set sys   {ic|sys_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}
set dramc {ic|sys_pll|general[1].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid   {ic|sys_pll|general[2].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid90 {ic|sys_pll|general[3].gpll~PLL_OUTPUT_COUNTER|divclk}
create_generated_clock -name dram_clk -source [get_pins $dramc] [get_ports dram_clk]
# SDRAM: the chip clock leads the system clock by 1 ns; read data is taken on the following system edge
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

# x86sv V30: every register in it changes only on the clock enable, which jtdynduke_cpu issues at least five clocks
# apart, and its outputs are registered two clocks after the enable. Two clocks for CPU-internal and capture paths.
set x86_from [get_registers {*|x86sv_v30:u_v30|*}]
set x86_to   [add_to_collection [get_registers {*|x86sv_v30:u_v30|*}] [get_registers {*|jtdynduke_cpu:u_cpu|c_*}]]
set_multicycle_path -setup 2 -from $x86_from -to $x86_to
set_multicycle_path -hold  1 -from $x86_from -to $x86_to
