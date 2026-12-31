derive_pll_clocks
derive_clock_uncertainty

# core specific constraints

# The registers of the audio filters only change with ce_2x of audio_mix, which is every 13th clock or less
foreach filter {pre_filter main_filter} {
    set regs [add_to_collection [get_registers "emu|TaitoZ|audio_mix|$filter|*"] [get_registers "emu|TaitoZ|audio_mix|$filter|*|*"]]
    set_multicycle_path -setup -from $regs -to $regs 4
    set_multicycle_path -hold -from $regs -to $regs 3
}
