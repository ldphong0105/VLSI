if {[catch {
set OUT_DIR "build/asic_macro_v12/top/pnr"
restoreDesign "${OUT_DIR}/viterbi_top_v12_pnr.enc.dat" viterbi_top

editDelete -net {pm_scan[3] pm_scan[4]}
setNanoRouteMode -drouteFixAntenna true -drouteEndIteration 20
ecoRoute -fix_drc
verify_drc -report "${OUT_DIR}/drc.rpt"

set fh [open "${OUT_DIR}/drc.rpt" r]
set drc_txt [read $fh]
close $fh
if {![regexp {Total Violations : 0 Viols\.} $drc_txt]} {
    puts "INFO: First ecoRoute still has DRC, rerouting pm_scan* with routeDesign..."
    editDelete -net {pm_scan*}
    routeDesign -globalDetail
    ecoRoute -fix_drc
    verify_drc -report "${OUT_DIR}/drc.rpt"
}

timeDesign -postRoute       -outDir "${OUT_DIR}/timing_setup"
timeDesign -postRoute -hold -outDir "${OUT_DIR}/timing_hold"
report_area  > "${OUT_DIR}/report_area.rpt"
report_power > "${OUT_DIR}/report_power.rpt"

saveNetlist "${OUT_DIR}/viterbi_top_v12_pnr.v"
saveDesign  "${OUT_DIR}/viterbi_top_v12_pnr.enc"

puts "=== FIX DRC V12 DONE ==="
} err]} {
    puts "FATAL ERROR in fix_drc_v12: $err"
    exit 1
}
exit
