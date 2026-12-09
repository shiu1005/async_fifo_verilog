# Run both behavioral testbenches in independent Vivado projects.
# Usage (from the repository root): vivado -mode batch -source scripts/run_simulation.tcl
# Target: Vivado 2026.1 / Artix-7 xc7a35tcpg236-1.

set root [file normalize [file join [file dirname [info script]] ..]]
set part xc7a35tcpg236-1
set rtl_files [lsort [glob -nocomplain -directory [file join $root rtl] *.v]]
set tests {tb_async_fifo tb_async_fifo_reset}

if {[llength $rtl_files] != 7} {
    error "Expected seven Verilog RTL files in rtl/; found [llength $rtl_files]."
}
foreach top $tests {
    if {![file isfile [file join $root tb ${top}.v]]} {
        error "Missing testbench: tb/${top}.v"
    }
}

foreach top $tests {
    set build_dir [file join $root build simulation $top]
    file mkdir $build_dir
    create_project -force $top $build_dir -part $part
    set_property target_simulator XSim [current_project]
    add_files -norecurse -fileset sources_1 $rtl_files
    set_property top async_fifo [get_filesets sources_1]
    add_files -norecurse -fileset sim_1 [file join $root tb ${top}.v]
    set_property top $top [get_filesets sim_1]
    set_property xsim.simulate.runtime {1000ns} [get_filesets sim_1]
    update_compile_order -fileset sources_1
    update_compile_order -fileset sim_1

    puts "=== Running $top ==="
    launch_simulation -simset sim_1 -mode behavioral
    # The log is preserved separately for each testbench.
    set sim_log [file join $build_dir ${top}.sim sim_1 behav xsim simulate.log]
    if {![file isfile $sim_log]} {
        error "Simulation log not found: $sim_log"
    }
    set fh [open $sim_log r]
    set transcript [read $fh]
    close $fh
    # Existing testbenches may report failures via $display rather than exit codes.
    if {[regexp -nocase {(^|\n)[ \t]*(ERROR|FAIL|FATAL)([^[:alnum:]_]|$)} $transcript]} {
        error "Failure marker found in $sim_log"
    }
    puts "Simulation completed; inspect testbench results in $sim_log"
    # Batch mode may already have unloaded the simulator.
    catch {close_sim -force}
    close_project
}
puts "=== Both simulation commands completed. Review logs for functional results. ==="
