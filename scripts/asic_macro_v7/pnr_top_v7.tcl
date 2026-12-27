set OUT_DIR "build/asic_macro_v7/top/pnr"
file mkdir $OUT_DIR
set PDK_DIR "/home/edabk/A_25"

if {[catch {
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_macro_v7/top/syn/viterbi_top_v7_syn.v}
set init_top_cell {viterbi_top}

set lefs [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
foreach m {fsm_control bmu acs pmu tbd tbu} {
    lappend lefs "build/asic_macro_v7/macros/${m}/${m}.lef"
}
set init_lef_file $lefs
set init_mmmc_file {scripts/asic_macro_v7/viterbi_top_v7.mmmc}

init_design
setDesignMode -process 130
setMaxRouteLayer 5

# Core [6..230] x [6..100] (224 x 94 um): compact 2-row/4-col packing with zero wasted top space
floorPlan -site unithd -s 224.0 94.0 6.0 6.0 6.0 6.0

# Clean non-overlapping placement (0-DRC x=69.0 for u_acs, u_tbu right beside u_tbd)
placeInstance u_bmu       10.0 10.0 R0
placeInstance u_fsm_ctrl  10.0 34.0 R0
placeInstance u_acs       69.0 20.0 R0
placeInstance u_pmu      143.0 10.0 R0
placeInstance u_tbd      143.0 52.0 R0
placeInstance u_tbu      196.0 52.0 R0

setPinAssignMode -pinEditInBatch true
editPin -pin {clk rstn viterbi_enable input_data*} -layer met3 -side LEFT -spreadType range -start 0.0 34.0 -end 0.0 82.0
editPin -pin {output_data* output_done} -layer met2 -side TOP -spreadType range -start 12.0 106.0 -end 58.0 106.0
setPinAssignMode -pinEditInBatch false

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
    -spacing {top 1.6 bottom 1.6 left 1.6 right 1.6} \
    -offset {top 1.2 bottom 1.2 left 1.2 right 1.2}

addStripe -nets {VDD VSS} -layer met4 -direction vertical   -width 1.2 -spacing 1.2 -set_to_set_distance 46 -start_offset 20
addStripe -nets {VDD VSS} -layer met5 -direction horizontal -width 1.6 -spacing 1.6 -set_to_set_distance 32 -start_offset 14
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

saveNetlist "${OUT_DIR}/viterbi_top_v7_pnr.v"
saveDesign  "${OUT_DIR}/viterbi_top_v7_pnr.enc"

puts "=== TOP V7 PNR DONE ==="
} err]} {
    puts "FATAL ERROR in top v7 PnR: $err"
    exit 1
}
exit
