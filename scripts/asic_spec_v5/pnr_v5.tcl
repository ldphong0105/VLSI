# Cadence Innovus Place & Route script for viterbi_top v5
# 9 createFence domains matching Design Specification (wire-only top)
file mkdir build/asic_spec_v5/pnr

set PDK_DIR "/home/edabk/A_25"
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_spec_v5/syn/viterbi_top_v5_syn.v}
set init_top_cell {viterbi_top}
set init_lef_file [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
set init_mmmc_file {scripts/asic_spec_v5/viterbi_v5.mmmc}

init_design

setDesignMode -process 130
setMaxRouteLayer 5

# Core 108 x 108 um ([6..114] x [6..114]), 6 um ring margin
floorPlan -site unithd -s 108.0 108.0 6.0 6.0 6.0 6.0

# 9 non-overlapping createFence domains with 2 um routing channels
# Left column: BMU (bottom) & FSM Control (top)
createFence bmu        6.0  6.0  40.0  24.0
createFence u_fsm_ctrl 6.0 26.0  40.0 114.0
# Middle column: 4 parallel ACS instances
createFence u_acs1    42.0  6.0  78.0  31.5
createFence u_acs2    42.0 33.5  78.0  59.0
createFence u_acs3    42.0 61.0  78.0  86.5
createFence u_acs4    42.0 88.5  78.0 114.0
# Right column: PMU, TBD, TBU
createFence pmu       80.0  6.0 114.0  46.0
createFence tbd       80.0 48.0 114.0  78.0
createFence tbu       80.0 80.0 114.0 114.0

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

verify_drc -report build/asic_spec_v5/pnr/drc.rpt
verifyConnectivity -type all -report build/asic_spec_v5/pnr/connectivity.rpt

timeDesign -postRoute       -outDir build/asic_spec_v5/pnr/timing_setup
timeDesign -postRoute -hold -outDir build/asic_spec_v5/pnr/timing_hold

report_area  > build/asic_spec_v5/pnr/report_area.rpt
report_power > build/asic_spec_v5/pnr/report_power.rpt
summaryReport -outFile build/asic_spec_v5/pnr/summary.rpt

saveNetlist build/asic_spec_v5/pnr/viterbi_top_v5_pnr.v
write_sdf -ideal_clock_network build/asic_spec_v5/pnr/viterbi_top_v5_pnr.sdf
defOut -floorplan -netlist -routing build/asic_spec_v5/pnr/viterbi_top_v5_pnr.def
saveDesign build/asic_spec_v5/pnr/viterbi_top_v5_pnr.enc

puts "=== INNOVUS V5 PNR DONE ==="
exit
