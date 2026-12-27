# Cadence Innovus Hierarchical Place & Route script for viterbi_top
# Preserves all 9 submodules and groups each into its own visible floorplan guide.
file mkdir build/asic_hier/pnr

set PDK_DIR "/home/edabk/A_25"
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_hier/syn/viterbi_top_hier_syn.v}
set init_top_cell {viterbi_top}
set init_lef_file [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
set init_mmmc_file {scripts/asic/viterbi_hier.mmmc}

init_design

setDesignMode -process 130
setMaxRouteLayer 5

# Core ~94 x 93 um (utilization ~0.78, 4um ring margin)
floorPlan -site unithd -r 1.0 0.78 4.0 4.0 4.0 4.0

# Create distinct placement guides for each of the 9 submodules (dataflow layout)
# Left column: BMU (bottom) & FSM Control (top)
createGuide bmu        4.0  4.0 34.0 22.0
createGuide u_fsm_ctrl 4.0 24.0 34.0 96.0
# Middle column: 4 parallel ACS instances
createGuide u_acs1    36.0  4.0 66.0 26.0
createGuide u_acs2    36.0 27.0 66.0 49.0
createGuide u_acs3    36.0 50.0 66.0 72.0
createGuide u_acs4    36.0 73.0 66.0 96.0
# Right column: PMU, TBD, TBU
createGuide pmu       68.0  4.0 97.0 42.0
createGuide tbd       68.0 44.0 97.0 68.0
createGuide tbu       68.0 70.0 97.0 96.0

globalNetConnect VDD -type pgpin -pin VPWR -inst * -override
globalNetConnect VSS -type pgpin -pin VGND -inst * -override
globalNetConnect VDD -type pgpin -pin VPB  -inst * -override
globalNetConnect VSS -type pgpin -pin VNB  -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top met5 bottom met5 left met4 right met4} \
    -width {top 1.6 bottom 1.6 left 1.6 right 1.6} \
    -spacing {top 0.8 bottom 0.8 left 0.8 right 0.8} \
    -offset {top 1.2 bottom 1.2 left 1.2 right 1.2}

addStripe -nets {VDD VSS} -layer met4 -direction vertical -width 0.8 -spacing 0.8 -set_to_set_distance 25 -start_offset 10
sroute -connect {corePin} -layerChangeRange {li1 met5} -corePinTarget {firstAfterRowEnd} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

setNanoRouteMode -routeBottomRoutingLayer 2
place_opt_design

# Clock Tree Synthesis
set_ccopt_property buffer_cells {sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8 sky130_fd_sc_hd__clkbuf_16 sky130_fd_sc_hd__buf_1 sky130_fd_sc_hd__buf_2 sky130_fd_sc_hd__buf_4 sky130_fd_sc_hd__buf_8}
set_ccopt_property inverter_cells {sky130_fd_sc_hd__clkinv_1 sky130_fd_sc_hd__clkinv_2 sky130_fd_sc_hd__clkinv_4 sky130_fd_sc_hd__clkinv_8 sky130_fd_sc_hd__clkinv_16 sky130_fd_sc_hd__inv_1 sky130_fd_sc_hd__inv_2 sky130_fd_sc_hd__inv_4 sky130_fd_sc_hd__inv_8}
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

verify_drc -report build/asic_hier/pnr/drc.rpt
verifyConnectivity -type all -report build/asic_hier/pnr/connectivity.rpt

timeDesign -postRoute       -outDir build/asic_hier/pnr/timing_setup
timeDesign -postRoute -hold -outDir build/asic_hier/pnr/timing_hold

report_area  > build/asic_hier/pnr/report_area.rpt
report_power > build/asic_hier/pnr/report_power.rpt
summaryReport -outFile build/asic_hier/pnr/summary.rpt

saveNetlist build/asic_hier/pnr/viterbi_top_hier_pnr.v
write_sdf -ideal_clock_network build/asic_hier/pnr/viterbi_top_hier_pnr.sdf
defOut -floorplan -netlist -routing build/asic_hier/pnr/viterbi_top_hier_pnr.def
saveDesign build/asic_hier/pnr/viterbi_top_hier_pnr.enc

puts "=== INNOVUS HIERARCHICAL PNR DONE ==="
exit
