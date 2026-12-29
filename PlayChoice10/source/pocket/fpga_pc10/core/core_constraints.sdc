derive_pll_clocks
derive_clock_uncertainty

# SDRAM I/O (AS4C32M16 class: tAC 6.0, tOH 2.5, tIS 1.5, tIH 0.8 ns; 0.5 ns board)
create_generated_clock -name dram_clk_pin -source [get_pins -compatibility_mode {*sys_pll|general[3]*|divclk}] [get_ports {dram_clk}]
set_input_delay  -clock dram_clk_pin -max 6.5 [get_ports {dram_dq[*]}]
set_input_delay  -clock dram_clk_pin -min 2.5 [get_ports {dram_dq[*]}]
set sdram_out [get_ports {dram_a[*] dram_ba[*] dram_dq[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]
set_output_delay -clock dram_clk_pin -max 2.0 $sdram_out
set_output_delay -clock dram_clk_pin -min -0.8 $sdram_out
set_clock_groups -asynchronous \
 -group [get_clocks bridge_spiclk] -group [get_clocks clk_74a] -group [get_clocks clk_74b] \
 -group [get_clocks {*sys_pll|*divclk dram_clk_pin}] \
 -group [get_clocks {*aud_pll|*divclk}]

# Asynchronous SRAM: paced by the RTL (read data is used 3+ clocks after the address; write strobe 2 clocks).
set_false_path -to   [get_ports {sram_a[*] sram_dq[*] sram_oe_n sram_we_n sram_ub_n sram_lb_n}]
set_false_path -from [get_ports {sram_dq[*]}]

# game config bytes: ROM loader only, board held in reset (static)
set_false_path -from [get_registers {*pc_core:core|game_var[*] *pc_core:core|game_flags[*] *pc_core:core|game_flags2[*] *pc_core:core|core_byte[*]}]
