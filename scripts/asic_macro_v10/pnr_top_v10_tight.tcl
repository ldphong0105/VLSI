set OUT_DIR "build/asic_macro_v10/top_tight/pnr"
file mkdir $OUT_DIR
set PDK_DIR "/home/edabk/A_25"

if {[catch {
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_macro_v10/top/syn/viterbi_top_v10_syn.v}
set init_top_cell {viterbi_top}

set lefs [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
foreach m {fsm_control bmu acs pmu tbd tbu} {
    lappend lefs "build/asic_macro_v10/macros/${m}/${m}.lef"
}
set init_lef_file $lefs
set init_mmmc_file {scripts/asic_macro_v10/viterbi_top_v10.mmmc}

init_design
setDesignMode -process 130
setMaxRouteLayer 5

# Compact floorplan with 3.68 / 3.40 um ring margins (Die ~132.02 x 69.36 = 9,156.91 um2)
floorPlan -site unithd -s 124.66 62.56 3.68 3.40 3.68 3.40

placeInstance u_fsm_ctrl  4.14  4.08 R0
placeInstance u_bmu      40.02  4.08 R0
placeInstance u_tbd      60.26  4.08 R0
placeInstance u_acs      40.02 19.04 R0
placeInstance u_pmu      95.68  4.08 R0
placeInstance u_tbu      95.68 46.24 R0

setPinAssignMode -pinEditInBatch true
editPin -pin {clk rstn viterbi_enable input_data*} -layer met3 -side LEFT -spreadType range -start 0.0 4.08 -end 0.0 61.88
editPin -pin {output_data* output_done} -layer met2 -side TOP -spreadType range -start 4.14 69.36 -end 36.80 69.36
setPinAssignMode -pinEditInBatch false

addHaloToBlock 0.8 0.8 0.8 0.8 -allBlock

globalNetConnect VDD -type pgpin -pin VPWR -inst * -override
globalNetConnect VSS -type pgpin -pin VGND -inst * -override
globalNetConnect VDD -type pgpin -pin VPB  -inst * -override
globalNetConnect VSS -type pgpin -pin VNB  -inst * -override
globalNetConnect VDD -type pgpin -pin VDD  -inst * -override
globalNetConnect VSS -type pgpin -pin VSS  -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top met3 bottom met3 left met4 right met4} \
    -width {top 0.8 bottom 0.8 left 0.8 right 0.8} \
    -spacing {top 0.8 bottom 0.8 left 0.8 right 0.8} \
    -offset {top 0.6 bottom 0.6 left 0.6 right 0.6}

addStripe -nets {VDD VSS} -layer met5 -direction horizontal -width 1.6 -spacing 1.6 -set_to_set_distance 24 -start_offset 10
sroute -connect {blockPin corePin} -layerChangeRange {li1 met5} -corePinTarget {firstAfterRowEnd} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

setNanoRouteMode -routeBottomRoutingLayer 2
setPlaceMode -place_global_ignore_scan true
place_design

set_ccopt_property buffer_cells {sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8}
set_ccopt_property inverter_cells {sky130_fd_sc_hd__clkinv_1 sky130_fd_sc_hd__clkinv_2 sky130_fd_sc_hd__clkinv_4}
set_ccopt_property use_inverters true
set_ccopt_property target_max_trans 0.5
create_ccopt_clock_tree_spec
ccopt_design

routeDesign -globalDetail
setExtractRCMode -engine postRoute -effortLevel low
setAnalysisMode -analysisType onChipVariation -cppr both
optDesign -postRoute -setup -hold
routeDesign -globalDetail
ecoRoute -fix_drc

verify_drc -report "${OUT_DIR}/drc.rpt"
timeDesign -postRoute       -outDir "${OUT_DIR}/timing_setup"
timeDesign -postRoute -hold -outDir "${OUT_DIR}/timing_hold"
report_area  > "${OUT_DIR}/report_area.rpt"
report_power > "${OUT_DIR}/report_power.rpt"

saveNetlist "${OUT_DIR}/viterbi_top_v10_tight_pnr.v"
saveDesign  "${OUT_DIR}/viterbi_top_v10_tight_pnr.enc"

puts "=== TOP V10 TIGHT PNR DONE ==="
} err]} {
    puts "FATAL ERROR in top v10 tight PnR: $err"
    exit 1
}
exit
