set OUT_DIR "build/asic_fence_v4/pnr"
file mkdir $OUT_DIR
set PDK_DIR "/home/edabk/A_25"

if {[catch {
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_fence_v4/syn/viterbi_top_v4_syn.v}
set init_top_cell {viterbi_top}
set init_lef_file [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
set init_mmmc_file {scripts/asic_fence_v4/viterbi_v4.mmmc}

init_design
setDesignMode -process 130
setMaxRouteLayer 5

# Core [6..100] x [6..98] (94 x 92 um)
floorPlan -site unithd -s 94.0 92.0 6.0 6.0 6.0 6.0

# 3 non-overlapping Fences with 2um channels between domains
createFence u_ctrl   6.0  6.0  34.0 98.0
createFence u_dp    36.0 34.0 100.0 98.0
createFence u_mem_tb 36.0 6.0 100.0 32.0

setPinAssignMode -pinEditInBatch true
editPin -pin {clk rstn viterbi_enable input_data*} -layer met3 -side LEFT -spreadType range -start 0.0 10.0 -end 0.0 94.0
editPin -pin {output_data* output_done} -layer met2 -side TOP -spreadType range -start 8.0 104.0 -end 32.0 104.0
setPinAssignMode -pinEditInBatch false

globalNetConnect VDD -type pgpin -pin VPWR -inst * -override
globalNetConnect VSS -type pgpin -pin VGND -inst * -override
globalNetConnect VDD -type pgpin -pin VPB  -inst * -override
globalNetConnect VSS -type pgpin -pin VNB  -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top met5 bottom met5 left met4 right met4} \
    -width {top 1.6 bottom 1.6 left 1.6 right 1.6} \
    -spacing {top 1.6 bottom 1.6 left 1.6 right 1.6} \
    -offset {top 1.2 bottom 1.2 left 1.2 right 1.2}

addStripe -nets {VDD VSS} -layer met4 -direction vertical   -width 1.2 -spacing 1.2 -set_to_set_distance 32 -start_offset 12
addStripe -nets {VDD VSS} -layer met5 -direction horizontal -width 1.6 -spacing 1.6 -set_to_set_distance 30 -start_offset 12
sroute -connect {corePin} -layerChangeRange {li1 met5} -corePinTarget {firstAfterRowEnd} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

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

saveNetlist "${OUT_DIR}/viterbi_top_v4_pnr.v"
saveDesign  "${OUT_DIR}/viterbi_top_v4_pnr.enc"

puts "=== V4 PNR DONE ==="
} err]} {
    puts "FATAL ERROR in V4 PnR: $err"
    exit 1
}
exit
