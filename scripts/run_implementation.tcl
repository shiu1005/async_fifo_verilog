# Rebuild the FIFO in a separate Vivado project and save a routed checkpoint.
# Usage: vivado -mode batch -source scripts/run_implementation.tcl
# Target: Vivado 2026.1 / Artix-7 xc7a35tcpg236-1.

set root [file normalize [file join [file dirname [info script]] ..]]
set part xc7a35tcpg236-1
set build_dir [file join $root build implementation]
set checkpoint [file join $build_dir async_fifo_routed.dcp]
set rtl_files [lsort [glob -nocomplain -directory [file join $root rtl] *.v]]
set xdc_files [list \
    [file join $root constraints async_fifo_constraints.xdc] \
    [file join $root constraints async_fifo_cdc.xdc]]

if {[llength $rtl_files] != 7} {
    error "Expected seven Verilog RTL files in rtl/; found [llength $rtl_files]."
}
foreach xdc $xdc_files {
    if {![file isfile $xdc]} { error "Missing constraint file: $xdc" }
}

file mkdir $build_dir
# Prevent reporting a stale checkpoint if a new build fails.
if {[file exists $checkpoint]} { file delete $checkpoint }
create_project -force async_fifo_impl $build_dir -part $part
add_files -norecurse -fileset sources_1 $rtl_files
set_property top async_fifo [get_filesets sources_1]
# Load clocks first, then CDC exceptions.
foreach xdc $xdc_files {
    add_files -norecurse -fileset constrs_1 $xdc
}
update_compile_order -fileset sources_1

puts "=== Synthesis ==="
launch_runs synth_1 -jobs 2
wait_on_run synth_1
set synth_status [get_property STATUS [get_runs synth_1]]
if {![string match {*Complete*} $synth_status] || [get_property PROGRESS [get_runs synth_1]] ne "100%"} {
    error "Synthesis did not complete: $synth_status"
}

puts "=== Implementation through route_design ==="
launch_runs impl_1 -to_step route_design -jobs 2
wait_on_run impl_1
set impl_status [get_property STATUS [get_runs impl_1]]
if {![string match {*route_design*Complete*} $impl_status] || [get_property PROGRESS [get_runs impl_1]] ne "100%"} {
    error "Routing did not complete: $impl_status"
}

open_run impl_1
write_checkpoint -force $checkpoint
puts "Routed checkpoint: $checkpoint"
puts "Implementation completed. Run generate_reports.tcl to inspect timing and CDC."
close_design
close_project
