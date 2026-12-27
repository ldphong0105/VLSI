# Cadence Innovus 6-Fence Place & Route script for viterbi_top v11
# Target: Total Die Area (including power ring) <= 7000 um2, >= 200 MHz, 0 DRC
file mkdir build/asic_fence_v11/pnr

set PDK_DIR "/home/edabk/A_25"
set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog {build/asic_fence_v11/syn/viterbi_top_v11_syn.v}
set init_top_cell {viterbi_top}
set init_lef_file [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]
set init_mmmc_file {scripts/asic_fence_v11/viterbi_v11.mmmc}

init_design

setDesignMode -process 130
setMaxRouteLayer 5

# Core [3.68 .. 80.04] x [3.40 .. 79.56] = 76.36 x 76.16 um (5,815.58 um2)
# Die  [0.00 .. 83.72] x [0.00 .. 82.96] = 83.72 x 82.96 um (6,945.41 um2 <= 7000 um2)
floorPlan -site unithd -s 76.36 76.16 3.68 3.40 3.68 3.40

# 6 touching, non-overlapping createFence regions filling the core (each >= 1.09x cell area)
# Col 1: u_fsm_ctrl (full height)
createFence u_fsm_ctrl  3.68  3.40 28.06 79.56
# Col 2: u_bmu + u_tbd (bottom), u_acs (top)
createFence u_bmu      28.06  3.40 37.26 19.72
createFence u_tbd      37.26  3.40 60.26 19.72
createFence u_acs      28.06 19.72 60.26 79.56
# Col 3: u_pmu (bottom), u_tbu (top)
createFence u_pmu      60.26  3.40 80.04 55.08
createFence u_tbu      60.26 55.08 80.04 79.56

globalNetConnect VDD -type pgpin -pin VPWR -inst * -override
globalNetConnect VSS -type pgpin -pin VGND -inst * -override
globalNetConnect VDD -type pgpin -pin VPB  -inst * -override
globalNetConnect VSS -type pgpin -pin VNB  -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top met3 bottom met3 left met4 right met4} \
    -width {top 0.8 bottom 0.8 left 0.8 right 0.8} \
    -spacing {top 0.8 bottom 0.8 left 0.8 right 0.8} \
    -offset {top 0.6 bottom 0.6 left 0.6 right 0.6}

addStripe -nets {VDD VSS} -layer met4 -direction vertical -width 0.8 -spacing 0.8 -set_to_set_distance 25 -start_offset 12
sroute -connect {corePin} -layerChangeRange {li1 met4} -corePinTarget {firstAfterRowEnd} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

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

verify_drc -report build/asic_fence_v11/pnr/drc.rpt
verifyConnectivity -type all -report build/asic_fence_v11/pnr/connectivity.rpt

timeDesign -postRoute       -outDir build/asic_fence_v11/pnr/timing_setup
timeDesign -postRoute -hold -outDir build/asic_fence_v11/pnr/timing_hold

report_area  > build/asic_fence_v11/pnr/report_area.rpt
report_power > build/asic_fence_v11/pnr/report_power.rpt
summaryReport -outFile build/asic_fence_v11/pnr/summary.rpt

saveNetlist build/asic_fence_v11/pnr/viterbi_top_v11_pnr.v
write_sdf -ideal_clock_network build/asic_fence_v11/pnr/viterbi_top_v11_pnr.sdf
defOut -floorplan -netlist -routing build/asic_fence_v11/pnr/viterbi_top_v11_pnr.def
saveDesign build/asic_fence_v11/pnr/viterbi_top_v11_pnr.enc

puts "=== INNOVUS V11 PNR DONE ==="
exit
