derive_pll_clocks
derive_clock_uncertainty
# SDRAM: the chip's clock is its own PLL output, 210 deg. Read data is taken about 1.5 clocks after the chip edge.
create_generated_clock -name dram_clk_pin -source [get_pins -compatibility_mode {*sys_pll|general[4]*|divclk}] [get_ports {dram_clk}]
set_input_delay  -clock dram_clk_pin -max 5.9 [get_ports {dram_dq[*]}]
set_input_delay  -clock dram_clk_pin -min 2.5 [get_ports {dram_dq[*]}]
set sdram_out [get_ports {dram_a[*] dram_ba[*] dram_dq[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]
set_output_delay -clock dram_clk_pin -max 2.0 $sdram_out
set_output_delay -clock dram_clk_pin -min -0.8 $sdram_out
set_multicycle_path -setup -from [get_clocks dram_clk_pin] -to [get_clocks {*sys_pll|general[0]*|divclk}] 2
# PSRAM in synchronous burst mode: cram0_clk is clk_sys inverted. tACLK 7ns, tKOH 2ns, tSP 3ns, tHD 2ns plus board.
create_generated_clock -name cram_clk_pin -invert -source [get_pins -compatibility_mode {*sys_pll|general[1]*|divclk}] [get_ports {cram0_clk}]
set_input_delay -clock cram_clk_pin -max 8.0 [get_ports {cram0_dq[*] cram0_wait}]
set_input_delay -clock cram_clk_pin -min 2.0 [get_ports {cram0_dq[*] cram0_wait}]
set_output_delay -clock cram_clk_pin -max 3.5 [get_ports {cram0_dq[*] cram0_a[*] cram0_adv_n cram0_cre cram0_ce0_n cram0_oe_n cram0_we_n cram0_ub_n cram0_lb_n}]
set_output_delay -clock cram_clk_pin -min -2.5 [get_ports {cram0_dq[*] cram0_a[*] cram0_adv_n cram0_cre cram0_ce0_n cram0_oe_n cram0_we_n cram0_ub_n cram0_lb_n}]
set_clock_groups -asynchronous \
 -group [get_clocks bridge_spiclk] -group [get_clocks clk_74a] -group [get_clocks clk_74b] \
 -group [get_clocks {*sys_pll|*divclk dram_clk_pin cram_clk_pin}] \
 -group [get_clocks {*aud_pll|*divclk}]
# as upstream: the audio filter registers only change every 13th clock or less
foreach filter {pre_filter main_filter} {
    set regs [get_registers -nowarn "*TaitoZ:taitoz|*audio_mix*${filter}*"]
    if {[get_collection_size $regs] > 0} {
        set_multicycle_path -setup -from $regs -to $regs 4
        set_multicycle_path -hold -from $regs -to $regs 3
    }
}
