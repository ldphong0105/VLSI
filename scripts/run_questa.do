# Run from the project root: vsim -c -do scripts/run_questa.do
# Default is the full 65536-input regression with DUT code coverage enabled.
# For teacher files:
#   Hex:    vsim -c work.tb_viterbi_top +QUICK +INPUT_FILE=output.txt +EXPECTED_FILE=input.txt -do "run -all; quit"
#   Binary: vsim -c work.tb_viterbi_top +QUICK +BIN_FILES +INPUT_FILE=output.txt +EXPECTED_FILE=input.txt -do "run -all; quit"
onerror {quit -code 1}
if {![file isdirectory build]} {file mkdir build}
transcript file build/questa_sim.log
if {![file isdirectory build/work]} {vlib build/work}
vmap work build/work
set handle [open RTL/files.f r]
set sources [split [string trim [read $handle]] "\n"]
close $handle
foreach source $sources {vlog -work work +cover=bcestf [string trim $source]}
vlog -work work +incdir+Testbench Testbench/tb_viterbi_units.v Testbench/tb_viterbi_top.v

vsim -coverage -onfinish stop work.tb_viterbi_units
coverage save -onexit build/cov_units.ucdb
run -all
quit -sim

vsim -coverage -onfinish stop work.tb_viterbi_top
coverage save -onexit build/cov_top.ucdb
run -all
quit -sim

vcover merge build/cov_merged.ucdb build/cov_units.ucdb build/cov_top.ucdb
vcover report -details -code bcesft -output build/coverage_report.txt build/cov_merged.ucdb
vcover report -totals -code bcesf build/cov_merged.ucdb
vcover report -html -htmldir build/coverage_html -code bcesft -summary build/cov_merged.ucdb

transcript off
set handle [open build/questa_sim.log r]
set result [read $handle]
close $handle
if {[string first "FAIL:" $result] >= 0 || [string first "PASS: tb_viterbi_units" $result] < 0 || [string first "PASS: tb_viterbi_top" $result] < 0} {
    quit -code 1
}
quit -code 0
