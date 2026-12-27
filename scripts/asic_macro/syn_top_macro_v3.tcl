set OUT_DIR "build/asic_macro_v3/top/syn"
file mkdir $OUT_DIR

set PDK_DIR "/home/edabk/A_25"
set MACROS {ctrl_unit dp_unit mem_tb_unit}

set libs [list "${PDK_DIR}/lib/sky130_fd_sc_hd__ss_100C_1v60.lib"]
set lefs [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
foreach m $MACROS {
    lappend libs "build/asic_macro_v3/macros/${m}/${m}_ss.lib"
    lappend lefs "build/asic_macro_v3/macros/${m}/${m}.lef"
}

set_db library $libs
set_db lef_library $lefs
set_db hdl_language v2001
set_db lp_insert_clock_gating false

read_hdl "RTL_macro_v3/viterbi_top.v"
elaborate viterbi_top
check_design -unresolved

read_sdc scripts/asic/viterbi_hier.sdc

write_hdl > "${OUT_DIR}/viterbi_top_v3_syn.v"
write_sdc > "${OUT_DIR}/viterbi_top_v3_syn.sdc"
report_area   > "${OUT_DIR}/report_area.rpt"
report_power  > "${OUT_DIR}/report_power.rpt"
report_qor    > "${OUT_DIR}/report_qor.rpt"

puts "=== TOP V3 SYNTHESIS DONE ==="
exit
