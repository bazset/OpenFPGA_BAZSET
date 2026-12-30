project_open ap_core
create_timing_netlist -model slow
read_sdc
update_timing_netlist
report_timing -setup -npaths 400 -detail summary -file ../paths.txt
project_close
