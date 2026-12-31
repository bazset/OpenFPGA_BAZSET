derive_pll_clocks
derive_clock_uncertainty
set sys   {ic|sys_pll|general[0].gpll~PLL_OUTPUT_COUNTER|divclk}
set dramc {ic|sys_pll|general[1].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid   {ic|sys_pll|general[2].gpll~PLL_OUTPUT_COUNTER|divclk}
set vid90 {ic|sys_pll|general[3].gpll~PLL_OUTPUT_COUNTER|divclk}
create_generated_clock -name dram_clk -source [get_pins $dramc] [get_ports dram_clk]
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
# PSRAM is asynchronous and every phase of the controller spans several clocks
set_false_path -to   [get_ports {cram0_*}]
set_false_path -from [get_ports {cram0_dq[*]}]
# x86sv V30 and T80 are clock-enabled
foreach pat {*|x86sv_v30:u_core|* *|T80s:u_z80|*} {
    set r [get_registers $pat]
    set_multicycle_path -setup 2 -from $r -to $r
    set_multicycle_path -hold  1 -from $r -to $r
}
# audio CPU and sound chips run on enables of 3.6 MHz and below (upstream constraint, kept conservative)
set a [get_registers {*Raiden2_audio_z80:u_audio|jt51:u_jt51|*}]
set_multicycle_path -setup 4 -from $a -to $a
set_multicycle_path -hold  3 -from $a -to $a
