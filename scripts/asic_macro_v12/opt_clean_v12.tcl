set OUT_DIR "build/asic_macro_v12/top/pnr_clean"
file mkdir $OUT_DIR

set PDK_DIR "/home/edabk/A_25"
set MACROS {fsm_control bmu acs tbd traceback}

set lefs [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
foreach m $MACROS {
    lappend lefs "build/asic_macro_v12/macros/${m}/${m}.lef"
}

if {[catch {
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_macro_v12/top/syn/viterbi_top_v12_syn.v}
set init_top_cell {viterbi_top}
set init_lef_file $lefs
set init_mmmc_file {scripts/asic_macro_v12/viterbi_top_v12.mmmc}

init_design
setDesignMode -process 130
setDesignMode -topRoutingLayer met5
setMaxRouteLayer 5

# Core [2.76..117.76] x [2.72..55.08] = 115.00 x 52.36 um
# Die  [0.00..120.52] x [0.00..57.80] = 120.52 x 57.80 um = 6,966.06 um2 (<= 7000 um2)
floorPlan -site unithd -s 115.00 52.36 2.76 2.72 2.76 2.72

placeInstance u_fsm_ctrl   2.76  2.72 R0
placeInstance u_bmu       40.94  2.72 R0
placeInstance u_tbd       61.64  2.72 MY
placeInstance u_acs       40.94 19.04 R0
placeInstance u_traceback 89.70  2.72 R0

setPinAssignMode -pinEditInBatch true
editPin -pin {clk rstn viterbi_enable input_data*} -layer met3 -side LEFT -spreadType range -start 0.0 2.72 -end 0.0 55.08
editPin -pin {output_data* output_done} -layer met2 -side TOP -spreadType range -start 2.76 57.80 -end 38.18 57.80
setPinAssignMode -pinEditInBatch false

addHaloToBlock 0.4 0.4 0.4 0.4 -allBlock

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
    -width {top 0.6 bottom 0.6 left 0.6 right 0.6} \
    -spacing {top 0.6 bottom 0.6 left 0.6 right 0.6} \
    -offset {top 0.5 bottom 0.5 left 0.5 right 0.5}

addStripe -nets {VDD VSS} -layer met5 -direction horizontal -width 1.6 -spacing 1.6 -set_to_set_distance 24 -start_offset 8
sroute -connect {blockPin floatingStripe} -layerChangeRange {li1 met5} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

set_dont_touch [get_nets rstn] true

setNanoRouteMode -routeBottomRoutingLayer 2
setNanoRouteMode -drouteEndIteration 20
setNanoRouteMode -droutePostRouteSwapVia multiCut
setNanoRouteMode -droutePostRouteSpreadWire true
setPlaceMode -place_global_ignore_scan true
place_design

set_ccopt_property buffer_cells {sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8}
set_ccopt_property inverter_cells {sky130_fd_sc_hd__clkinv_1 sky130_fd_sc_hd__clkinv_2 sky130_fd_sc_hd__clkinv_4}
set_ccopt_property use_inverters true
set_ccopt_property target_max_trans 0.5
create_ccopt_clock_tree_spec
ccopt_design

routeDesign -globalDetail
routeDesign -viaOpt -wireOpt
ecoRoute -fix_drc

verify_drc -report "${OUT_DIR}/drc.rpt"
verifyProcessAntenna -report "${OUT_DIR}/antenna.rpt"
verifyConnectivity -type all -error 1000 -warning 50 -report "${OUT_DIR}/connectivity.rpt"

setExtractRCMode -engine postRoute -effortLevel low
setAnalysisMode -analysisType onChipVariation -cppr both
timeDesign -postRoute       -outDir "${OUT_DIR}/timing_setup"
timeDesign -postRoute -hold -outDir "${OUT_DIR}/timing_hold"
report_area  > "${OUT_DIR}/report_area.rpt"
report_power > "${OUT_DIR}/report_power.rpt"
summaryReport -noHtml -outfile "${OUT_DIR}/summary.rpt"

saveNetlist "${OUT_DIR}/viterbi_top_v12_clean.v"
saveDesign  "${OUT_DIR}/viterbi_top_v12_clean.enc"

puts "=== OPT CLEAN V12 DONE ==="
} err]} {
    puts "FATAL ERROR in opt_clean_v12: $err"
    exit 1
}
exit
