# Genus top-level synthesis using hardened submodule macros (LEF + LIB)
set OUT_DIR "build/asic_macro/top/syn"
file mkdir $OUT_DIR

set PDK_DIR "/home/edabk/A_25"
set MACROS {bmu acs pmu tbd tbu fsm_control}

set libs [list "${PDK_DIR}/lib/sky130_fd_sc_hd__ss_100C_1v60.lib"]
set lefs [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
foreach m $MACROS {
    lappend libs "build/asic_macro/macros/${m}/${m}_ss.lib"
    lappend lefs "build/asic_macro/macros/${m}/${m}.lef"
}

set_db library $libs
set_db lef_library $lefs
set_db hdl_language v2001
set_db lp_insert_clock_gating true
set_db syn_generic_effort high
set_db syn_map_effort high
set_db syn_opt_effort high

read_hdl "RTL/viterbi_top.v"
elaborate viterbi_top
check_design -unresolved

read_sdc scripts/asic/viterbi_hier.sdc

syn_generic
syn_map
syn_opt

write_hdl > "${OUT_DIR}/viterbi_top_macro_syn.v"
write_sdc > "${OUT_DIR}/viterbi_top_macro_syn.sdc"
report_area   > "${OUT_DIR}/report_area.rpt"
report_power  > "${OUT_DIR}/report_power.rpt"
report_qor    > "${OUT_DIR}/report_qor.rpt"

puts "=== TOP MACRO SYNTHESIS DONE ==="
exit
