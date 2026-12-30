derive_pll_clocks
derive_clock_uncertainty

set_clock_groups -asynchronous \
 -group [get_clocks bridge_spiclk] -group [get_clocks clk_74a] -group [get_clocks clk_74b] \
 -group [get_clocks {*sys_pll|*divclk}] \
 -group [get_clocks {*aud_pll|*divclk}]

# SRAM (55 ns, asynchronous). sram_ctrl holds address and controls for 7 clk = 72.9 ns before sampling.
# 72.9 - 55 leaves 17.9 ns for output delay + input path: 9 ns out, 8 ns back.
set_max_delay -to   [get_ports {sram_a[*] sram_dq[*] sram_oe_n sram_we_n sram_ub_n sram_lb_n}] 9.0
set_min_delay -to   [get_ports {sram_a[*] sram_dq[*] sram_oe_n sram_we_n sram_ub_n sram_lb_n}] 0.0
set_max_delay -from [get_ports {sram_dq[*]}] 8.0
set_min_delay -from [get_ports {sram_dq[*]}] 0.0

# board type and DIP bytes: written by the ROM loader only, board held in reset
set_false_path -from [get_registers {*tc_core:core|pcb[*] *tc_core:core|sw*}]

# from upstream Arcade-TerraCrestaMD.sdc: fx68k and T80pa paths used every other enable
set_multicycle_path -setup -start -from [get_keepers {*fx68k:*|Ir[*]}] -to [get_keepers {*fx68k:*|microAddr[*]}] 2
set_multicycle_path -hold -start -from [get_keepers {*fx68k:*|Ir[*]}] -to [get_keepers {*fx68k:*|microAddr[*]}] 1
set_multicycle_path -setup -start -from [get_keepers {*fx68k:*|Ir[*]}] -to [get_keepers {*fx68k:*|nanoAddr[*]}] 2
set_multicycle_path -hold -start -from [get_keepers {*fx68k:*|Ir[*]}] -to [get_keepers {*fx68k:*|nanoAddr[*]}] 1
set_multicycle_path -setup -start -from [get_keepers {*|nanoLatch[*]}] -to [get_keepers {*|excUnit|alu|pswCcr[*]}] 2
set_multicycle_path -hold -start -from [get_keepers {*|nanoLatch[*]}] -to [get_keepers {*|excUnit|alu|pswCcr[*]}] 1
set_multicycle_path -setup -start -from [get_keepers {*|excUnit|alu|oper[*]}] -to [get_keepers {*|excUnit|alu|pswCcr[*]}] 2
set_multicycle_path -hold -start -from [get_keepers {*|excUnit|alu|oper[*]}] -to [get_keepers {*|excUnit|alu|pswCcr[*]}] 1
set_multicycle_path -setup -start -from [get_keepers {*|T80pa:u_cpu|*}] -to [get_keepers {*|T80pa:u_cpu|*}] 2
set_multicycle_path -hold -start -from [get_keepers {*|T80pa:u_cpu|*}] -to [get_keepers {*|T80pa:u_cpu|*}] 1

# jtopl: these registers change only when cen is high (clk_4M, one clock in 24); nothing consumes the result
# before the next cen. jtopl_sh.v and jtopl_slot_cnt.v both use "if (cen)".
set jt_cen [get_keepers {*jtopl:opl|*jtopl_sh:*|bits* *jtopl:opl|*jtopl_slot_cnt:*|slot* *jtopl:opl|*jtopl_op:*|op_result* *jtopl:opl|rhy_en_cen}]
set_multicycle_path -setup -from $jt_cen -to [get_keepers {*jtopl:opl|*}] 3
set_multicycle_path -hold  -from $jt_cen -to [get_keepers {*jtopl:opl|*}] 2

# fx68k ALU flags: enPhi1 and enPhi2 are 12 clk_sys apart here (m68k_ce every 12, phase toggles each one),
# so no fx68k register feeds another in fewer than 12 clocks.
foreach src {*|fx68kAlu:alu|oper* *|fx68kAlu:alu|pswCcr* *|excUnit:excUnit|Dbd* *|fx68k:fx68k|nanoLatch*} {
    foreach dst {*|fx68kAlu:alu|ccrCore* *|fx68kAlu:alu|pswCcr*} {
        set_multicycle_path -setup -start -from [get_keepers $src] -to [get_keepers $dst] 2
        set_multicycle_path -hold -start -from [get_keepers $src] -to [get_keepers $dst] 1
    }
}
