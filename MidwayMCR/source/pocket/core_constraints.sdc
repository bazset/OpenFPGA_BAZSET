derive_pll_clocks
derive_clock_uncertainty

set_clock_groups -asynchronous \
 -group [get_clocks bridge_spiclk] -group [get_clocks clk_74a] -group [get_clocks clk_74b] \
 -group [get_clocks {*sys_pll|*divclk}] \
 -group [get_clocks {*aud_pll|*divclk}]

# Game configuration (MRA index 1 and DIP bytes) is written only by the loader while the board is held in reset.
set_false_path -from [get_registers {*tech_game:game|cfg* *tech_game:game|vmode* *tech_game:game|game_flags* *tech_game:game|port_idle* *tech_game:game|port_dip* *tech_game:game|dip_sw* *tech_game:game|dip_bit* *tech_game:game|in_map*}]

# Player inputs: change at human speed and are read by a CPU that is clock-enabled at clk/16 or clk/32.
set human [get_registers {*tech_game:game|ctl_port_map:u_ports|ports* *tech_game:game|ls0* *tech_game:game|ls1* *tech_game:game|rs0* *tech_game:game|rs1* *tech_game:game|rd0* *tech_game:game|rd1* *mcr_inputs:inputs|*}]
set_multicycle_path -setup 2 -from $human
set_multicycle_path -hold  1 -from $human

# Z80 cores: every register is enabled by CEN, at most once in 16 clocks.
foreach z {z80_0 z80_1} {
    set r [get_registers "*t80sv_T80s:$z|t80sv:u|t80sv_core:u0|*"]
    set_multicycle_path -setup 2 -from $r -to $r
    set_multicycle_path -hold  1 -from $r -to $r
}

# Turbo Cheap Squeak output filter: each step is two clocks long (core/tcs.sv).
set f [get_registers {*tcs:tcs_board|y0* *tcs:tcs_board|lp* *tcs:tcs_board|bp* *tcs:tcs_board|hp* *tcs:tcs_board|step* *tcs:tcs_board|xin_r*}]
set_multicycle_path -setup 2 -from $f -to $f
set_multicycle_path -hold  1 -from $f -to $f

# Speech chip: the interpolator runs once per 8 kHz sample; its frame counters and indices were written by the
# previous sample, thousands of clocks earlier.
set ts [get_registers {*tms5220:tms|PC* *tms5220:tms|IP* *tms5220:tms|subcycle* *tms5220:tms|new_k_idx* *tms5220:tms|new_e_idx* *tms5220:tms|new_p_idx*}]
set td [get_registers {*tms5220:tms|cur_k* *tms5220:tms|cur_e* *tms5220:tms|cur_p*}]
set_multicycle_path -setup 2 -from $ts -to $td
set_multicycle_path -hold  1 -from $ts -to $td

# Speech lattice: operands are held for two clocks per step (core/tms5220.sv).
set m [get_registers {*tms5220:tms|mm_a* *tms5220:tms|mm_b*}]
set_multicycle_path -setup 2 -from $m
set_multicycle_path -hold  1 -from $m

# Squawk n Talk 6802: enabled at 3.58 MHz (one cen4 in 22 clocks). Its ROM address is set at the start of a bus cycle and
# the data is sampled three cen4 later.
set_multicycle_path -setup 2 -from [get_registers {*dpram_dc:rom3|*porta*}] -to [get_registers {*m6800sv_core:u_core|*}]
set_multicycle_path -hold  1 -from [get_registers {*dpram_dc:rom3|*porta*}] -to [get_registers {*m6800sv_core:u_core|*}]

# MC6809E core: ir and pc change only at the end of a bus cycle (cyc_run), once per E cycle.
set_multicycle_path -setup 2 -from [get_registers {*m6809sv_core:u_core|ir*}] -to [get_registers {*m6809sv_core:u_core|pc*}]
set_multicycle_path -hold  1 -from [get_registers {*m6809sv_core:u_core|ir*}] -to [get_registers {*m6809sv_core:u_core|pc*}]

# 6802 and 6809 datapaths: accumulators, flags and address registers load only at the end of a bus cycle (cyc_end /
# cyc_run), from state that changed at an earlier bus-cycle edge.  Pin registers (one clk after cyc_end) are NOT relaxed.
set c02 [get_registers {*m6800sv_core:u_core|*}]
set d02 [get_registers {*m6800sv_core:u_core|ccr* *m6800sv_core:u_core|ra* *m6800sv_core:u_core|rb*}]
set_multicycle_path -setup 2 -from $c02 -to $d02
set_multicycle_path -hold  1 -from $c02 -to $d02
set c09 [get_registers {*m6809sv_core:u_core|* *pia6821:*|* *dpram_dc:rom2|*portb*}]
set d09 [get_registers {*m6809sv_core:u_core|ea* *m6809sv_core:u_core|ra* *m6809sv_core:u_core|rb*}]
set_multicycle_path -setup 2 -from $c09 -to $d09
set_multicycle_path -hold  1 -from $c09 -to $d09

# Squawk n Talk and the 6809 sound boards share the pooled PIAs, selected by the game configuration: never both.
set_false_path -from [get_registers {*snt:snt_board|cmt*}] -to [get_registers {*m6809sv_core:u_core|*}]

# Speech interpolator: cur_k is updated once per 8 kHz sample from its own previous value.
set ck [get_registers {*tms5220:tms|cur_k*}]
set_multicycle_path -setup 2 -from $ck -to $ck
set_multicycle_path -hold  1 -from $ck -to $ck

# SNT delayed write commit: cmt / cmt_a change one clk after a cen4; the 6802 loads only on a later cen4 (22 clocks).
set_multicycle_path -setup 2 -from [get_registers {*snt:snt_board|cmt*}] -to [get_registers {*m6800sv_core:u_core|*}]
set_multicycle_path -hold  1 -from [get_registers {*snt:snt_board|cmt*}] -to [get_registers {*m6800sv_core:u_core|*}]
