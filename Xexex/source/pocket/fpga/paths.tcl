project_open ap_core
create_timing_netlist
read_sdc
foreach c {slow_1100mv_0c slow_1100mv_85c} {
  set_operating_conditions -model slow -temperature [expr {$c eq "slow_1100mv_0c" ? 0 : 85}] -voltage 1100
  update_timing_netlist
  report_timing -setup -npaths 40 -detail summary -file paths_$c.txt
  report_timing -setup -npaths 3 -detail full_path -file full_$c.txt
}
project_close
