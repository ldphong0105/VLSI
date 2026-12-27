# Cadence Genus synthesis script for viterbi_top on Sky130 HD
file mkdir build/asic/syn

set PDK_DIR "/home/edabk/A_25"
set_db init_lib_search_path [list "${PDK_DIR}/lib" "${PDK_DIR}"]
set_db library [list "sky130_fd_sc_hd__ss_100C_1v60.lib"]
set_db lef_library [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]

set_db hdl_language v2001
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
    RTL/fsm_control.v \
    RTL/viterbi_top.v \
]
elaborate viterbi_top
check_design -unresolved

read_sdc scripts/asic/viterbi.sdc

syn_generic
syn_map
syn_opt

write_hdl > build/asic/syn/viterbi_top_syn.v
write_sdc > build/asic/syn/viterbi_top_syn.sdc
write_sdf > build/asic/syn/viterbi_top_syn.sdf

report_timing -max_paths 10 > build/asic/syn/report_timing.rpt
report_area                 > build/asic/syn/report_area.rpt
report_power                > build/asic/syn/report_power.rpt
report_qor                  > build/asic/syn/report_qor.rpt

puts "=== GENUS SYNTHESIS DONE ==="
exit
