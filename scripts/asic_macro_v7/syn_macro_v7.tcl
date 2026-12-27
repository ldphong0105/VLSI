# Genus synthesis for a v7 hard macro block (6 Spec submodules)
if {![info exists MOD_NAME]} { error "MOD_NAME not set" }

set OUT_DIR "build/asic_macro_v7/macros/${MOD_NAME}"
file mkdir $OUT_DIR

set PDK_DIR "/home/edabk/A_25"
set_db init_lib_search_path [list "${PDK_DIR}/lib" "${PDK_DIR}"]
set_db library [list "sky130_fd_sc_hd__ss_100C_1v60.lib"]
set_db lef_library [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]

set_db hdl_language v2001
set_db [get_lib_cells */*sdf*] .avoid true
set_db lp_insert_clock_gating true
set_db syn_generic_effort high
set_db syn_map_effort high
set_db syn_opt_effort high

if {$MOD_NAME eq "fsm_control"} {
    read_hdl "RTL_spec_v5/fsm_control.v"
} elseif {$MOD_NAME eq "bmu"} {
    read_hdl "RTL/bmu.v"
} elseif {$MOD_NAME eq "acs"} {
    read_hdl [list "RTL_spec_v6/acs_butterfly.v" "RTL_spec_v6/acs.v"]
} elseif {$MOD_NAME eq "pmu"} {
    read_hdl "RTL/pmu.v"
} elseif {$MOD_NAME eq "tbd"} {
    read_hdl "RTL/tbd.v"
} elseif {$MOD_NAME eq "tbu"} {
    read_hdl "RTL/tbu.v"
} else {
    error "Unknown MOD_NAME: $MOD_NAME"
}

elaborate $MOD_NAME
check_design -unresolved

if {$MOD_NAME eq "tbd"} {
    set_max_delay 0.7 -from [all_inputs] -to [all_outputs]
} else {
    create_clock -name clk -period 4.6 [get_ports clk]
    set_clock_uncertainty -setup 0.15 [get_clocks clk]
    set_input_delay  0.4 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
    set_output_delay 0.4 -clock clk [all_outputs]

    if {$MOD_NAME eq "acs"} {
        set_output_delay 2.8 -clock clk [get_ports {pm0* pm1* pm2* pm3*}]
        set_output_delay 2.0 -clock clk [get_ports {d0 d1 d2 d3}]
    } elseif {$MOD_NAME eq "pmu"} {
        set_input_delay  2.0 -clock clk [get_ports {p0_in p1_in p2_in p3_in}]
        set_output_delay 1.6 -clock clk [get_ports {p0 p1 p2 p3}]
    } elseif {$MOD_NAME eq "tbu"} {
        set_input_delay  2.8 -clock clk [get_ports {best_state* tbu_load_state tbu_en trace_ptr*}]
        set_input_delay  1.6 -clock clk [get_ports {p0 p1 p2 p3}]
        set_output_delay 1.2 -clock clk [get_ports tb_reg*]
    } elseif {$MOD_NAME eq "fsm_control"} {
        set_input_delay  1.2 -clock clk [get_ports tb_reg*]
        set_output_delay 2.6 -clock clk [get_ports {tbu_load_state tbu_en trace_ptr*}]
    }
}

syn_generic
syn_map
syn_opt

write_hdl > "${OUT_DIR}/${MOD_NAME}_syn.v"
write_sdc > "${OUT_DIR}/${MOD_NAME}_syn.sdc"
report_area > "${OUT_DIR}/syn_area.rpt"
exit
