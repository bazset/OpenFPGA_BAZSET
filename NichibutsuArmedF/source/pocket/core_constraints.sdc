derive_pll_clocks
derive_clock_uncertainty

# SDRAM clock pin: PLL output 3 (+9.5 ns) through a DDIO cell
create_generated_clock -name dram_clk_pin -source [get_pins -compatibility_mode {*sys_pll|general[3]*|divclk}] [get_ports {dram_clk}]

set_clock_groups -asynchronous \
 -group [get_clocks bridge_spiclk] -group [get_clocks clk_74a] -group [get_clocks clk_74b] \
 -group [get_clocks {*sys_pll|*divclk dram_clk_pin}] \
 -group [get_clocks {*aud_pll|*divclk}]

# AS4C32M16 (-7, CL2): access 6.5 ns max / hold 2.5 ns min; setup 1.5 ns, hold 0.8 ns
set_input_delay  -clock dram_clk_pin -max 6.5 [get_ports {dram_dq[*]}]
set_input_delay  -clock dram_clk_pin -min 2.5 [get_ports {dram_dq[*]}]
set_output_delay -clock dram_clk_pin -max 2.0  [get_ports {dram_a[*] dram_ba[*] dram_dq[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]
set_output_delay -clock dram_clk_pin -min -0.8 [get_ports {dram_a[*] dram_ba[*] dram_dq[*] dram_dqm[*] dram_ras_n dram_cas_n dram_we_n}]

# SRAM (55 ns, asynchronous), foreground tiles.  The read address is stable for a whole 6 MHz pixel (166 ns) and the
# byte is used one pixel later; a loader write holds address and data for 9 clocks.  Budget: 9 ns out, 8 ns back.
set_max_delay -to   [get_ports {sram_a[*] sram_dq[*] sram_oe_n sram_we_n sram_ub_n sram_lb_n}] 9.0
set_min_delay -to   [get_ports {sram_a[*] sram_dq[*] sram_oe_n sram_we_n sram_ub_n sram_lb_n}] 0.0
set_max_delay -from [get_ports {sram_dq[*]}] 8.0
set_min_delay -from [get_ports {sram_dq[*]}] 0.0

# board type and DIP bytes: written by the ROM loader only, board held in reset
set_false_path -from [get_registers {*af_core:core|pcb[*] *af_core:core|sw*}]

# fx68k: enPhi1 and enPhi2 are at least 4 clk_sys apart (68000 clock enables at counts 0 and 4 of 9),
# so these two-cycle paths are safe (the list upstream and BAZFRAME's earlier fx68k cores use)
set_multicycle_path -setup -start -from [get_keepers {*fx68k:*|Ir[*]}] -to [get_keepers {*fx68k:*|microAddr[*]}] 2
set_multicycle_path -hold -start -from [get_keepers {*fx68k:*|Ir[*]}] -to [get_keepers {*fx68k:*|microAddr[*]}] 1
set_multicycle_path -setup -start -from [get_keepers {*fx68k:*|Ir[*]}] -to [get_keepers {*fx68k:*|nanoAddr[*]}] 2
set_multicycle_path -hold -start -from [get_keepers {*fx68k:*|Ir[*]}] -to [get_keepers {*fx68k:*|nanoAddr[*]}] 1
foreach src {*|fx68kAlu:alu|oper* *|fx68kAlu:alu|pswCcr* *|excUnit:excUnit|Dbd* *|fx68k:fx68k|nanoLatch*} {
    foreach dst {*|fx68kAlu:alu|ccrCore* *|fx68kAlu:alu|pswCcr*} {
        set_multicycle_path -setup -start -from [get_keepers $src] -to [get_keepers $dst] 2
        set_multicycle_path -hold -start -from [get_keepers $src] -to [get_keepers $dst] 1
    }
}

# i8751 (Big Fighter / Sky Robo protection): the MCU, its ROM and RAM change only on its clock enable (every 108
# clocks); patch_mcu.py samples the results 8 clocks later
set mcu [get_keepers {*jtframe_8751mcu:i8751|*mc8051_core:u_mcu|* *jtframe_8751mcu:i8751|jtframe_dual_ram_cen:u_prom|* *jtframe_8751mcu:i8751|jtframe_ram:u_ramu|* *jtframe_8751mcu:i8751|xin_sync*}]
set_multicycle_path -setup -from $mcu -to [get_keepers {*jtframe_8751mcu:i8751|*}] 4
set_multicycle_path -hold  -from $mcu -to [get_keepers {*jtframe_8751mcu:i8751|*}] 3

# read data: launched by the SDRAM clock (9.5 ns after clk_sys), taken by the second clk_sys edge after it
set_multicycle_path -setup -from [get_clocks dram_clk_pin] -to [get_clocks {*sys_pll|general[0]*|divclk}] 2

# sound Z80: the T80 core inside T80pa is enabled by CEN_p alone (one clock in 18)
set_multicycle_path -setup -from [get_keepers {*T80pa:z80_a|T80:u0|*}] -to [get_keepers {*T80pa:z80_a|T80:u0|*}] 2
set_multicycle_path -hold  -from [get_keepers {*T80pa:z80_a|T80:u0|*}] -to [get_keepers {*T80pa:z80_a|T80:u0|*}] 1
