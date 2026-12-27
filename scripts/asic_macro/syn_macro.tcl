# Genus synthesis script for hardening a single submodule macro
# Usage: genus -batch -execute "set MOD_NAME bmu" -files scripts/asic_macro/syn_macro.tcl
if {![info exists MOD_NAME]} { error "MOD_NAME not set" }

set OUT_DIR "build/asic_macro/macros/${MOD_NAME}"
file mkdir $OUT_DIR

set PDK_DIR "/home/edabk/A_25"
set_db init_lib_search_path [list "${PDK_DIR}/lib" "${PDK_DIR}"]
set_db library [list "sky130_fd_sc_hd__ss_100C_1v60.lib"]
set_db lef_library [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]

set_db hdl_language v2001
set_db [get_lib_cells */*sdf*] .avoid true
set_db syn_generic_effort high
set_db syn_map_effort high
set_db syn_opt_effort high

read_hdl "RTL/${MOD_NAME}.v"
elaborate $MOD_NAME
check_design -unresolved

if {$MOD_NAME eq "tbd"} {
    # Purely combinational module
    set_max_delay 2.5 -from [all_inputs] -to [all_outputs]
} else {
    create_clock -name clk -period 4.9 [get_ports clk]
    set_clock_uncertainty -setup 0.15 [get_clocks clk]
    set_input_delay  0.4 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
    set_output_delay 0.4 -clock clk [all_outputs]
}

syn_generic
syn_map
syn_opt

write_hdl > "${OUT_DIR}/${MOD_NAME}_syn.v"
write_sdc > "${OUT_DIR}/${MOD_NAME}_syn.sdc"
report_area > "${OUT_DIR}/syn_area.rpt"
exit
