derive_pll_clocks
derive_clock_uncertainty

# SDRAM I/O (AS4C32M16 class: tAC 6.0, tOH 2.5, tIS 1.5, tIH 0.8 ns; 0.5 ns board). Without these the pins are unchecked.
create_generated_clock -name dram_clk_pin -source [get_pins -compatibility_mode {*sys_pll|general[1]*|divclk}] [get_ports {dram_clk}]
set_input_delay  -clock dram_clk_pin -max 6.5 [get_ports {dram_dq[*]}]
set_input_delay  -clock dram_clk_pin -min 2.5 [get_ports {dram_dq[*]}]
set sdram_out [get_ports {dram_a[*] dram_ba[*] dram_dq[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]
set_output_delay -clock dram_clk_pin -max 2.0 $sdram_out
set_output_delay -clock dram_clk_pin -min -0.8 $sdram_out
# upstream divides 72 MHz with registers and uses them as clocks
foreach {reg div} {clk_4M 18 clk_6M 12 clk_18M 4} {
    create_generated_clock -name $reg -source [get_pins -compatibility_mode {*sys_pll|general[0]*|divclk}] -divide_by $div [get_registers "*snk68_core:core|$reg"]
}
set_clock_groups -asynchronous \
 -group [get_clocks bridge_spiclk] -group [get_clocks clk_74a] -group [get_clocks clk_74b] \
 -group [get_clocks {*sys_pll|*divclk dram_clk_pin clk_4M clk_6M clk_18M}] \
 -group [get_clocks {*aud_pll|*divclk}]



# CPU bus registers are loaded only on c18_dly[1], 3 clocks after the fx68k edge (see setup.py)
set bus_regs [get_registers {*snk68_core:core|m68k_din[*] *snk68_core:core|m68k_dtack_n *snk68_core:core|m68k_latch[*] *snk68_core:core|z80_nmi_n *snk68_core:core|scr_flip *snk68_core:core|spr_flip_orientation *snk68_core:core|tile_offset[*] *snk68_core:core|invert_input}]
set_multicycle_path -setup -end 3 -from [get_registers {*fx68k:fx68k|*}] -to $bus_regs
set_multicycle_path -hold -end 2 -from [get_registers {*fx68k:fx68k|*}] -to $bus_regs

# SDRAM clock is 270 deg: read data is taken by the second clk_sys edge after its launch
set_multicycle_path -setup -end 2 -from [get_clocks dram_clk_pin] -to [get_clocks {*sys_pll|general[0]*|divclk}]
