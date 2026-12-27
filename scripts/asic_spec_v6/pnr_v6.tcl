# Cadence Innovus Place & Route script for viterbi_top v6
# 6 createFence domains matching the 6 submodules (wire-only top)
file mkdir build/asic_spec_v6/pnr

set PDK_DIR "/home/edabk/A_25"
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_spec_v6/syn/viterbi_top_v6_syn.v}
set init_top_cell {viterbi_top}
set init_lef_file [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
set init_mmmc_file {scripts/asic_spec_v6/viterbi_v6.mmmc}

init_design

setDesignMode -process 130
setMaxRouteLayer 5

# Core 104 x 104 um ([6..110] x [6..110]), 6 um ring margin
floorPlan -site unithd -s 104.0 104.0 6.0 6.0 6.0 6.0

# 6 non-overlapping createFence domains with 2 um routing channels
# Left column: u_bmu (bottom) & u_fsm_ctrl (top)
createFence u_bmu       6.0  6.0  40.0  24.0
createFence u_fsm_ctrl  6.0 26.0  40.0 110.0
# Middle column: u_acs (4 butterflies unified)
createFence u_acs      42.0  6.0  76.0 110.0
# Right column: u_pmu, u_tbd, u_tbu
createFence u_pmu      78.0  6.0 110.0  44.0
createFence u_tbd      78.0 46.0 110.0  76.0
createFence u_tbu      78.0 78.0 110.0 110.0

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

addStripe -nets {VDD VSS} -layer met4 -direction vertical   -width 1.2 -spacing 1.2 -set_to_set_distance 28 -start_offset 12
addStripe -nets {VDD VSS} -layer met5 -direction horizontal -width 1.6 -spacing 1.6 -set_to_set_distance 32 -start_offset 14
sroute -connect {corePin} -layerChangeRange {li1 met5} -corePinTarget {firstAfterRowEnd} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

setNanoRouteMode -routeBottomRoutingLayer 2
setPlaceMode -place_global_ignore_scan true
place_opt_design

# Clock Tree Synthesis
set_ccopt_property buffer_cells {sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8 sky130_fd_sc_hd__clkbuf_16}
set_ccopt_property inverter_cells {sky130_fd_sc_hd__clkinv_1 sky130_fd_sc_hd__clkinv_2 sky130_fd_sc_hd__clkinv_4 sky130_fd_sc_hd__clkinv_8 sky130_fd_sc_hd__clkinv_16}
set_ccopt_property use_inverters true
set_ccopt_property target_max_trans 0.5
set_ccopt_property target_skew 0.2
create_ccopt_clock_tree_spec
ccopt_design

# Routing & Post-Route Timing Optimization
routeDesign -globalDetail
setExtractRCMode -engine postRoute -effortLevel low
setAnalysisMode -analysisType onChipVariation -cppr both
optDesign -postRoute -setup -hold

addFiller -cell {sky130_fd_sc_hd__fill_8 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1} -prefix FILLER
globalNetConnect VDD -type pgpin -pin VPWR -inst * -override
globalNetConnect VSS -type pgpin -pin VGND -inst * -override
globalNetConnect VDD -type pgpin -pin VPB  -inst * -override
globalNetConnect VSS -type pgpin -pin VNB  -inst * -override

verify_drc -report build/asic_spec_v6/pnr/drc.rpt
verifyConnectivity -type all -report build/asic_spec_v6/pnr/connectivity.rpt

timeDesign -postRoute       -outDir build/asic_spec_v6/pnr/timing_setup
timeDesign -postRoute -hold -outDir build/asic_spec_v6/pnr/timing_hold

report_area  > build/asic_spec_v6/pnr/report_area.rpt
report_power > build/asic_spec_v6/pnr/report_power.rpt
summaryReport -outFile build/asic_spec_v6/pnr/summary.rpt

saveNetlist build/asic_spec_v6/pnr/viterbi_top_v6_pnr.v
write_sdf -ideal_clock_network build/asic_spec_v6/pnr/viterbi_top_v6_pnr.sdf
defOut -floorplan -netlist -routing build/asic_spec_v6/pnr/viterbi_top_v6_pnr.def
saveDesign build/asic_spec_v6/pnr/viterbi_top_v6_pnr.enc

puts "=== INNOVUS V6 PNR DONE ==="
exit
