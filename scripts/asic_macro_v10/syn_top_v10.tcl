set OUT_DIR "build/asic_macro_v10/top/syn"
file mkdir $OUT_DIR

set PDK_DIR "/home/edabk/A_25"
set MACROS {fsm_control bmu acs pmu tbd tbu}

set libs [list "${PDK_DIR}/lib/sky130_fd_sc_hd__ss_100C_1v60.lib"]
set lefs [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
foreach m $MACROS {
    lappend libs "build/asic_macro_v10/macros/${m}/${m}_ss.lib"
    lappend lefs "build/asic_macro_v10/macros/${m}/${m}.lef"
}

set_db library $libs
set_db lef_library $lefs
set_db hdl_language v2001
set_db lp_insert_clock_gating false

read_hdl "RTL_seq_v9/viterbi_top.v"
elaborate viterbi_top
check_design -unresolved

read_sdc scripts/asic_macro_v10/viterbi_top_v10.sdc

write_hdl > "${OUT_DIR}/viterbi_top_v10_syn.v"
write_sdc > "${OUT_DIR}/viterbi_top_v10_syn.sdc"
report_area   > "${OUT_DIR}/report_area.rpt"
report_power  > "${OUT_DIR}/report_power.rpt"
report_qor    > "${OUT_DIR}/report_qor.rpt"

puts "=== TOP V10 SYNTHESIS DONE ==="
exit
