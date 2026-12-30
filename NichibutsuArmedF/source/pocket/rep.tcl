project_open ap_core
create_timing_netlist
read_sdc
update_timing_netlist
report_timing -setup -npaths 400 -nworst 1 -detail summary -file paths.rpt
report_timing -setup -npaths 3 -detail full_path -to_clock [get_clocks dram_clk_pin] -file dram.rpt
project_close
