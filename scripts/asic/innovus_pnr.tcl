# Cadence Innovus Place & Route script for viterbi_top on Sky130 HD
file mkdir build/asic/pnr

set PDK_DIR "/home/edabk/A_25"
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic/syn/viterbi_top_syn.v}
set init_top_cell {viterbi_top}
set init_lef_file [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
set init_mmmc_file {scripts/asic/viterbi.mmmc}

init_design

setDesignMode -process 130
setMaxRouteLayer 5

# Floorplan: aspect ratio 1.0, core utilization 0.78, 4um core-to-die margin for power rings
floorPlan -site unithd -r 1.0 0.78 4.0 4.0 4.0 4.0

globalNetConnect VDD -type pgpin -pin VPWR -inst * -override
globalNetConnect VSS -type pgpin -pin VGND -inst * -override
globalNetConnect VDD -type pgpin -pin VPB  -inst * -override
globalNetConnect VSS -type pgpin -pin VNB  -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

# Power rings & stripes (met4 vertical, met5 horizontal)
addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top met5 bottom met5 left met4 right met4} \
    -width {top 1.6 bottom 1.6 left 1.6 right 1.6} \
    -spacing {top 0.8 bottom 0.8 left 0.8 right 0.8} \
    -offset {top 1.2 bottom 1.2 left 1.2 right 1.2}

addStripe -nets {VDD VSS} -layer met4 -direction vertical -width 0.8 -spacing 0.8 -set_to_set_distance 25 -start_offset 10
sroute -connect {corePin} -layerChangeRange {li1 met5} -corePinTarget {firstAfterRowEnd} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

# Placement & Pre-CTS optimization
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

# Filler cells
addFiller -cell {sky130_fd_sc_hd__fill_8 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1} -prefix FILLER

# Physical & Timing Sign-off
verify_drc -report build/asic/pnr/drc.rpt
verifyConnectivity -type all -report build/asic/pnr/connectivity.rpt

timeDesign -postRoute       -outDir build/asic/pnr/timing_setup
timeDesign -postRoute -hold -outDir build/asic/pnr/timing_hold

report_area  > build/asic/pnr/report_area.rpt
report_power > build/asic/pnr/report_power.rpt
summaryReport -outFile build/asic/pnr/summary.rpt

saveNetlist build/asic/pnr/viterbi_top_pnr.v
write_sdf -ideal_clock_network build/asic/pnr/viterbi_top_pnr.sdf
defOut -floorplan -netlist -routing build/asic/pnr/viterbi_top_pnr.def
saveDesign build/asic/pnr/viterbi_top_pnr.enc

puts "=== INNOVUS PNR DONE ==="
exit
