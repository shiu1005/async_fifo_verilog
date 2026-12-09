# Generate post-route reports from the checkpoint created by run_implementation.tcl.
# Usage: vivado -mode batch -source scripts/generate_reports.tcl
# Outputs go to build/reports/, not the archived reports/ directory.

set root [file normalize [file join [file dirname [info script]] ..]]
set checkpoint [file join $root build implementation async_fifo_routed.dcp]
set report_dir [file join $root build reports]
if {![file isfile $checkpoint]} {
    error "Routed checkpoint missing. Run scripts/run_implementation.tcl first."
}
file mkdir $report_dir
open_checkpoint $checkpoint

# Keep report paths relative in the command headers when possible.
set original_dir [pwd]
cd $report_dir
report_timing_summary -delay_type min_max -report_unconstrained -file timing_summary.rpt
report_cdc -details -file cdc.rpt
report_exceptions -file timing_exceptions.rpt
report_utilization -file utilization.rpt
report_route_status -file route_status.rpt
report_bus_skew -file bus_skew.rpt
check_timing -verbose -file check_timing.rpt
cd $original_dir
close_design
puts "Reports written to $report_dir"
puts "Review all warnings, timing violations, unconstrained paths and routing status."
