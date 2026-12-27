# Top-level Innovus PnR assembling 9 hardened submodule macros
set OUT_DIR "build/asic_macro/top/pnr"
file mkdir $OUT_DIR
set PDK_DIR "/home/edabk/A_25"

if {[catch {
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_macro/top/syn/viterbi_top_macro_syn.v}
set init_top_cell {viterbi_top}

set lefs [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
foreach m {bmu acs pmu tbd tbu fsm_control} {
    lappend lefs "build/asic_macro/macros/${m}/${m}.lef"
}
set init_lef_file $lefs
set init_mmmc_file {scripts/asic_macro/viterbi_top_macro.mmmc}

init_design

setDesignMode -process 130
setMaxRouteLayer 5

# Die ~164 x 128 um (Core [6..158] x [6..122]) with clean channels between all 9 macros
floorPlan -site unithd -s 152.0 116.0 6.0 6.0 6.0 6.0

# Place all 9 hardened submodule macros cleanly inside the core in 3 columns
# Left column: bmu (bottom), tbu (middle), u_fsm_ctrl (top)
placeInstance bmu         10.0 10.0 R0
placeInstance tbu         10.0 35.0 R0
placeInstance u_fsm_ctrl  10.0 64.0 R0

# Middle column: u_acs1, u_acs2, u_acs3
placeInstance u_acs1      62.0 10.0 R0
placeInstance u_acs2      62.0 46.0 R0
placeInstance u_acs3      62.0 82.0 R0

# Right column: u_acs4, pmu, tbd
placeInstance u_acs4     104.0 10.0 R0
placeInstance pmu        104.0 46.0 R0
placeInstance tbd        104.0 90.0 R0

# Add placement halos around macros for clean top-level pin routing
addHaloToBlock 2.0 2.0 2.0 2.0 -allBlock

globalNetConnect VDD -type pgpin -pin VPWR -inst * -override
globalNetConnect VSS -type pgpin -pin VGND -inst * -override
globalNetConnect VDD -type pgpin -pin VPB  -inst * -override
globalNetConnect VSS -type pgpin -pin VNB  -inst * -override
globalNetConnect VDD -type pgpin -pin VDD  -inst * -override
globalNetConnect VSS -type pgpin -pin VSS  -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top met5 bottom met5 left met4 right met4} \
    -width {top 1.6 bottom 1.6 left 1.6 right 1.6} \
    -spacing {top 0.8 bottom 0.8 left 0.8 right 0.8} \
    -offset {top 1.2 bottom 1.2 left 1.2 right 1.2}

addStripe -nets {VDD VSS} -layer met4 -direction vertical -width 0.8 -spacing 0.8 -set_to_set_distance 30 -start_offset 12
addStripe -nets {VDD VSS} -layer met5 -direction horizontal -width 0.8 -spacing 0.8 -set_to_set_distance 30 -start_offset 12
sroute -connect {blockPin corePin} -layerChangeRange {li1 met5} -corePinTarget {firstAfterRowEnd} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

setNanoRouteMode -routeBottomRoutingLayer 2
setPlaceMode -place_global_ignore_scan true
place_opt_design

set_ccopt_property buffer_cells {sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8 sky130_fd_sc_hd__buf_1 sky130_fd_sc_hd__buf_2 sky130_fd_sc_hd__buf_4}
set_ccopt_property inverter_cells {sky130_fd_sc_hd__clkinv_1 sky130_fd_sc_hd__clkinv_2 sky130_fd_sc_hd__clkinv_4 sky130_fd_sc_hd__inv_1 sky130_fd_sc_hd__inv_2}
set_ccopt_property use_inverters true
set_ccopt_property target_max_trans 0.5
create_ccopt_clock_tree_spec
ccopt_design

routeDesign -globalDetail
setExtractRCMode -engine postRoute -effortLevel low
setAnalysisMode -analysisType onChipVariation -cppr both
optDesign -postRoute -setup -hold

addFiller -cell {sky130_fd_sc_hd__fill_8 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1} -prefix FILLER

verify_drc -report "${OUT_DIR}/drc.rpt"
timeDesign -postRoute       -outDir "${OUT_DIR}/timing_setup"
timeDesign -postRoute -hold -outDir "${OUT_DIR}/timing_hold"
report_area  > "${OUT_DIR}/report_area.rpt"
report_power > "${OUT_DIR}/report_power.rpt"

saveNetlist "${OUT_DIR}/viterbi_top_macro_pnr.v"
saveDesign  "${OUT_DIR}/viterbi_top_macro_pnr.enc"

puts "=== TOP MACRO PNR DONE ==="
} err]} {
    puts "FATAL ERROR in top macro PnR: $err"
    exit 1
}
exit
