# Run in Innovus GUI from ~/phong_k68/VLSI:
#   innovus -init scripts/asic/open_hier_gui.tcl
restoreDesign build/asic_hier/pnr/viterbi_top_hier_pnr.enc.dat viterbi_top
win
setLayerPreference allM0 -isVisible 1
setLayerPreference allM1 -isVisible 1
setLayerPreference allM2 -isVisible 1
setLayerPreference allM3 -isVisible 1
setLayerPreference allM4 -isVisible 1
setLayerPreference allM5 -isVisible 1
fit
