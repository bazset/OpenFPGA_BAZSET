project_open ap_core
create_timing_netlist -model slow -temperature 0 -voltage 1100
read_sdc
update_timing_netlist
report_timing -setup -npaths 400 -detail summary -file ../paths0.txt
project_close
