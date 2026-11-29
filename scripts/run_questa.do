# Run from the project root: vsim -c -do scripts/run_questa.do
# Default is the full 65536-input regression; append +QUICK to vsim below for a short run.
onerror {quit -code 1}
if {![file isdirectory build]} {file mkdir build}
transcript file build/questa_sim.log
if {![file isdirectory build/work]} {vlib build/work}
vmap work build/work
set handle [open RTL/files.f r]
set sources [split [string trim [read $handle]] "\n"]
close $handle
foreach source $sources {vlog -work work [string trim $source]}
vlog -work work +incdir+Testbench Testbench/tb_viterbi_units.v Testbench/tb_viterbi_top.v
vsim -onfinish stop work.tb_viterbi_units
run -all
quit -sim
vsim -onfinish stop work.tb_viterbi_top
run -all
quit -sim
transcript off
set handle [open build/questa_sim.log r]
set result [read $handle]
close $handle
if {[string first "FAIL:" $result] >= 0 || [string first "PASS: tb_viterbi_units" $result] < 0 || [string first "PASS: tb_viterbi_top" $result] < 0} {
    quit -code 1
}
quit -code 0
