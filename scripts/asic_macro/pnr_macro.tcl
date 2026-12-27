# Innovus PnR + LEF/LIB extraction for a single submodule macro
# Usage: innovus -no_gui -execute "set MOD_NAME bmu" -files scripts/asic_macro/pnr_macro.tcl
if {![info exists MOD_NAME]} { error "MOD_NAME not set" }

set OUT_DIR "build/asic_macro/macros/${MOD_NAME}"
set PDK_DIR "/home/edabk/A_25"

set init_gnd_net {VSS}
set init_pwr_net {VDD}
set init_verilog "${OUT_DIR}/${MOD_NAME}_syn.v"
set init_top_cell $MOD_NAME
set init_lef_file [list "${PDK_DIR}/sky130_fd_sc_hd.tlef" "${PDK_DIR}/sky130_fd_sc_hd.lef"]

# Simple MMMC for macro extraction
set mmmc_file "${OUT_DIR}/${MOD_NAME}.mmmc"
set fp [open $mmmc_file w]
puts $fp "create_library_set -name slow_libs -timing [list ${PDK_DIR}/lib/sky130_fd_sc_hd__ss_100C_1v60.lib]"
puts $fp "create_library_set -name fast_libs -timing [list ${PDK_DIR}/lib/sky130_fd_sc_hd__ff_100C_1v95.lib]"
puts $fp "create_constraint_mode -name func_mode -sdc_files [list ${OUT_DIR}/${MOD_NAME}_syn.sdc]"
puts $fp "create_rc_corner -name rc_typ -qrc_tech ${PDK_DIR}/qrcTechFile_RCgen"
puts $fp "create_delay_corner -name dc_ss -library_set slow_libs -rc_corner rc_typ"
puts $fp "create_delay_corner -name dc_ff -library_set fast_libs -rc_corner rc_typ"
puts $fp "create_analysis_view -name view_ss -constraint_mode func_mode -delay_corner dc_ss"
puts $fp "create_analysis_view -name view_ff -constraint_mode func_mode -delay_corner dc_ff"
puts $fp "set_analysis_view -setup {view_ss} -hold {view_ff}"
close $fp

if {[catch {
set init_mmmc_file $mmmc_file
init_design

setDesignMode -process 130
setMaxRouteLayer 4

# Compact macro floorplan (~82% utilization, 1.5um ring margin)
floorPlan -site unithd -r 1.0 0.82 1.5 1.5 1.5 1.5
if {$MOD_NAME eq "tbu"} {
    setPinAssignMode -pinEditInBatch true
    editPin -pin {p0* p1* clk rstn tbu*} -layer met2 -spreadType center -side {LEFT BOTTOM}
    editPin -pin {p2* p3* best_state* trace_ptr* tb_reg*} -layer met3 -spreadType center -side {RIGHT TOP}
    setPinAssignMode -pinEditInBatch false
} else {
    editPin -pin * -layer met3 -spreadType center -side {LEFT RIGHT TOP BOTTOM}
}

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

if {$MOD_NAME ne "tbd"} {
    set_ccopt_property buffer_cells {sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8 sky130_fd_sc_hd__buf_1 sky130_fd_sc_hd__buf_2 sky130_fd_sc_hd__buf_4}
    set_ccopt_property inverter_cells {sky130_fd_sc_hd__clkinv_1 sky130_fd_sc_hd__clkinv_2 sky130_fd_sc_hd__clkinv_4 sky130_fd_sc_hd__inv_1 sky130_fd_sc_hd__inv_2}
    set_ccopt_property use_inverters true
    set_ccopt_property target_max_trans 0.5
    create_ccopt_clock_tree_spec
    ccopt_design
}

routeDesign -globalDetail
addFiller -cell {sky130_fd_sc_hd__fill_8 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1} -prefix FILLER

# Export LEF abstract and timing LIB for top-level assembly
write_lef_abstract -5.8 -stripePin -PGpinLayers {4} "${OUT_DIR}/${MOD_NAME}.lef"
setAnalysisMode -analysisType bcwc
set_analysis_view -setup {view_ss} -hold {view_ss}
do_extract_model -view view_ss "${OUT_DIR}/${MOD_NAME}_ss.lib"
set_analysis_view -setup {view_ff} -hold {view_ff}
do_extract_model -view view_ff "${OUT_DIR}/${MOD_NAME}_ff.lib"
saveDesign "${OUT_DIR}/${MOD_NAME}.enc"

puts "=== MACRO ${MOD_NAME} DONE ==="
} err]} {
    puts "FATAL ERROR in ${MOD_NAME}: $err"
    exit 1
}
exit
