# Innovus PnR + LEF/LIB extraction for a v12 compact 5-macro block (view_tt setup, view_ff hold)
if {![info exists MOD_NAME]} { error "MOD_NAME not set" }

set OUT_DIR "build/asic_macro_v12/macros/${MOD_NAME}"
set PDK_DIR "/home/edabk/A_25"

set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog "${OUT_DIR}/${MOD_NAME}_syn.v"
set init_top_cell $MOD_NAME
set init_lef_file [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]

set mmmc_file "${OUT_DIR}/${MOD_NAME}.mmmc"
set fp [open $mmmc_file w]
puts $fp "create_library_set -name typ_libs  -timing [list ${PDK_DIR}/lib/sky130_fd_sc_hd__tt_025C_1v80.lib]"
puts $fp "create_library_set -name fast_libs -timing [list ${PDK_DIR}/lib/sky130_fd_sc_hd__ff_100C_1v95.lib]"
puts $fp "create_constraint_mode -name func_mode -sdc_files [list ${OUT_DIR}/${MOD_NAME}_syn.sdc]"
puts $fp "create_rc_corner -name rc_typ -qrc_tech ${PDK_DIR}/qrcTechFile_RCgen"
puts $fp "create_delay_corner -name dc_tt -library_set typ_libs  -rc_corner rc_typ"
puts $fp "create_delay_corner -name dc_ff -library_set fast_libs -rc_corner rc_typ"
puts $fp "create_analysis_view -name view_tt -constraint_mode func_mode -delay_corner dc_tt"
puts $fp "create_analysis_view -name view_ff -constraint_mode func_mode -delay_corner dc_ff"
puts $fp "set_analysis_view -setup {view_tt} -hold {view_ff}"
close $fp

if {[catch {
set init_mmmc_file $mmmc_file
init_design

setDesignMode -process 130
setMaxRouteLayer 4

# Ultra-compact floorplan (0.93 utilization, 0.2um margin) with matched 3-col aspect ratios for Die <= 7000 um2
if {$MOD_NAME eq "fsm_control"} {
    floorPlan -site unithd -r 1.60 0.93 0.2 0.2 0.2 0.2
} elseif {$MOD_NAME eq "bmu"} {
    floorPlan -site unithd -r 0.60 0.93 0.2 0.2 0.2 0.2
} elseif {$MOD_NAME eq "tbd"} {
    floorPlan -site unithd -r 0.60 0.93 0.2 0.2 0.2 0.2
} elseif {$MOD_NAME eq "acs"} {
    floorPlan -site unithd -r 0.82 0.93 0.2 0.2 0.2 0.2
} elseif {$MOD_NAME eq "traceback"} {
    floorPlan -site unithd -r 1.95 0.93 0.2 0.2 0.2 0.2
}

setPinAssignMode -pinEditInBatch true
if {$MOD_NAME eq "fsm_control"} {
    editPin -pin {clk rstn viterbi_enable input_data*} -layer met3 -spreadType side -side LEFT -spacing 1.2
    editPin -pin {output_data* output_done} -layer met2 -spreadType side -side TOP -spacing 1.2
    editPin -pin {bmu_en symbol* transaction_init pmu_en commit_pm tbd_init tbd_en tbu* sub_state* trace_ptr* tb_reg*} -layer met3 -spreadType side -side RIGHT -spacing 1.4
} elseif {$MOD_NAME eq "bmu"} {
    editPin -pin {clk rstn bmu_en in_data* sub_state*} -layer met3 -spreadType side -side LEFT -spacing 1.0
    editPin -pin {h_a*} -layer met2 -spreadType side -side TOP -spacing 1.5
} elseif {$MOD_NAME eq "acs"} {
    editPin -pin {clk rstn transaction_init pmu_en commit_pm sub_state*} -layer met3 -spreadType side -side LEFT -spacing 1.4
    editPin -pin {h_a* pm_scan*} -layer met2 -spreadType side -side BOTTOM -spacing 1.5
    editPin -pin {d_out} -layer met3 -spreadType side -side RIGHT -spacing 1.5
} elseif {$MOD_NAME eq "tbd"} {
    editPin -pin {clk rstn tbd_init tbd_en sub_state* pm_in*} -layer met2 -spreadType side -side TOP -spacing 1.4
    editPin -pin {best_state*} -layer met3 -spreadType side -side RIGHT -spacing 1.5
} elseif {$MOD_NAME eq "traceback"} {
    editPin -pin {clk rstn pmu_en sub_state* d_in tbu_load_state tbu_en best_state* trace_ptr* tb_reg*} -layer met3 -spreadType side -side LEFT -spacing 1.5
}
setPinAssignMode -pinEditInBatch false

globalNetConnect VDD -type pgpin -pin VPWR -inst * -override
globalNetConnect VSS -type pgpin -pin VGND -inst * -override
globalNetConnect VDD -type pgpin -pin VPB  -inst * -override
globalNetConnect VSS -type pgpin -pin VNB  -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

sroute -connect {corePin} -layerChangeRange {li1 met4} -corePinTarget {firstAfterRowEnd} -allowJogging 1 -allowLayerChange 1 -nets {VDD VSS}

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
addFiller -cell {sky130_fd_sc_hd__fill_8 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1} -prefix FILLER

write_lef_abstract -5.8 -stripePin -PGpinLayers {4} "${OUT_DIR}/${MOD_NAME}.lef"
setAnalysisMode -analysisType bcwc
set_analysis_view -setup {view_tt} -hold {view_tt}
do_extract_model -view view_tt "${OUT_DIR}/${MOD_NAME}_tt.lib"
set_analysis_view -setup {view_ff} -hold {view_ff}
do_extract_model -view view_ff "${OUT_DIR}/${MOD_NAME}_ff.lib"
saveDesign "${OUT_DIR}/${MOD_NAME}.enc"

puts "=== MACRO_V12 ${MOD_NAME} DONE ==="
} err]} {
    puts "FATAL ERROR in ${MOD_NAME}: $err"
    exit 1
}
exit
