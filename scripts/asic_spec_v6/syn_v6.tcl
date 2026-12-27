# Cadence Genus synthesis script for viterbi_top v6 (6 submodules, wire-only top)
file mkdir build/asic_spec_v6/syn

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
    RTL_spec_v5/fsm_control.v \
    RTL/bmu.v \
    RTL_spec_v6/acs_butterfly.v \
    RTL_spec_v6/acs.v \
    RTL/pmu.v \
    RTL/tbd.v \
    RTL/tbu.v \
    RTL_spec_v6/viterbi_top.v \
]
elaborate viterbi_top
check_design -unresolved

# Preserve the 6 top-level submodule instances
foreach inst [get_db hinsts] {
    set_db $inst .ungroup_ok false
}

read_sdc scripts/asic_spec_v6/viterbi_v6.sdc

syn_generic
syn_map
syn_opt

write_hdl > build/asic_spec_v6/syn/viterbi_top_v6_syn.v
write_sdc > build/asic_spec_v6/syn/viterbi_top_v6_syn.sdc
write_sdf > build/asic_spec_v6/syn/viterbi_top_v6_syn.sdf

report_timing -max_paths 10 > build/asic_spec_v6/syn/report_timing.rpt
report_area                 > build/asic_spec_v6/syn/report_area.rpt
report_power                > build/asic_spec_v6/syn/report_power.rpt
report_qor                  > build/asic_spec_v6/syn/report_qor.rpt

puts "=== GENUS V6 SYNTHESIS DONE ==="
exit
