# Genus synthesis for a v12 compact 5-macro block (tt_025C_1v80 setup)
if {![info exists MOD_NAME]} { error "MOD_NAME not set" }

set OUT_DIR "build/asic_macro_v12/macros/${MOD_NAME}"
file mkdir $OUT_DIR

set PDK_DIR "/home/edabk/A_25"
set_db init_lib_search_path [list "${PDK_DIR}/lib" "${PDK_DIR}"]
set_db library [list "sky130_fd_sc_hd__tt_025C_1v80.lib"]
set_db lef_library [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]

set_db hdl_language v2001
set_db [get_lib_cells */*sdf*] .avoid true
set_db lp_insert_clock_gating true
set_db syn_generic_effort high
set_db syn_map_effort high
set_db syn_opt_effort high

if {$MOD_NAME eq "fsm_control"} {
    read_hdl "RTL_seq_v12/fsm_control.v"
} elseif {$MOD_NAME eq "bmu"} {
    read_hdl "RTL_seq_v10/bmu.v"
} elseif {$MOD_NAME eq "acs"} {
    read_hdl "RTL_seq_v12/acs.v"
} elseif {$MOD_NAME eq "tbd"} {
    read_hdl "RTL_seq_v9/tbd.v"
} elseif {$MOD_NAME eq "traceback"} {
    read_hdl [list "RTL_seq_v10/pmu.v" "RTL/tbu.v" "RTL_seq_v12/traceback.v"]
} else {
    error "Unknown MOD_NAME: $MOD_NAME"
}

elaborate $MOD_NAME
check_design -unresolved

create_clock -name clk -period 4.8 [get_ports clk]
set_clock_uncertainty -setup 0.15 [get_clocks clk]
set_input_delay  1.0 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay 1.0 -clock clk [all_outputs]

if {$MOD_NAME eq "fsm_control"} {
    set_input_delay  0.4 -clock clk [get_ports {rstn viterbi_enable input_data*}]
    set_output_delay 0.4 -clock clk [get_ports {output_data* output_done}]
}

syn_generic
syn_map
syn_opt

write_hdl > "${OUT_DIR}/${MOD_NAME}_syn.v"
write_sdc > "${OUT_DIR}/${MOD_NAME}_syn.sdc"
report_area > "${OUT_DIR}/syn_area.rpt"
exit
