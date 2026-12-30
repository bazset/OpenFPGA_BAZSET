project_open ap_core
create_timing_netlist
read_sdc
update_timing_netlist
report_timing -setup -npaths 1 -detail full_path -from [get_ports {dram_dq[0]}] -file in.rpt
report_timing -hold -npaths 1 -detail full_path -from [get_ports {dram_dq[*]}] -file inh.rpt
report_timing -setup -npaths 1 -detail full_path -to [get_ports {dram_dq[*]}] -file out.rpt
report_timing -hold -npaths 1 -detail full_path -to [get_ports {dram_dq[*]}] -file outh.rpt
project_close
