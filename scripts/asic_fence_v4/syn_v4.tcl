set OUT_DIR "build/asic_fence_v4/syn"
file mkdir $OUT_DIR

set PDK_DIR "/home/edabk/A_25"
set_db init_lib_search_path [list "${PDK_DIR}/lib" "${PDK_DIR}"]
set_db library [list "sky130_fd_sc_hd__ss_100C_1v60.lib"]
set_db lef_library [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]

set_db hdl_language v2001
set_db auto_ungroup none
set_db lp_insert_clock_gating true
set_db syn_generic_effort high
set_db syn_map_effort high
set_db syn_opt_effort high

read_hdl [list \
    RTL/bmu.v \
    RTL/acs.v \
    RTL/pmu.v \
    RTL/tbd.v \
    RTL/tbu.v \
    RTL_macro/ctrl_unit.v \
    RTL_macro_v3/dp_unit.v \
    RTL_macro_v3/mem_tb_unit.v \
    RTL_macro_v3/viterbi_top.v \
]
elaborate viterbi_top
check_design -unresolved

# Preserve the 3 main domain blocks (u_ctrl, u_dp, u_mem_tb)
foreach inst [get_db hinsts {u_ctrl u_dp u_mem_tb}] {
    set_db $inst .ungroup_ok false
}

read_sdc scripts/asic/viterbi_hier.sdc

syn_generic
syn_map
syn_opt

write_hdl > "${OUT_DIR}/viterbi_top_v4_syn.v"
write_sdc > "${OUT_DIR}/viterbi_top_v4_syn.sdc"
report_area   > "${OUT_DIR}/report_area.rpt"
report_power  > "${OUT_DIR}/report_power.rpt"
report_qor    > "${OUT_DIR}/report_qor.rpt"

puts "=== V4 SYNTHESIS DONE ==="
exit
