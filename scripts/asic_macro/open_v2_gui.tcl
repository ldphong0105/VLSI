# Run in Innovus GUI inside VNC from ~/phong_k68/VLSI:
#   innovus -init scripts/asic_macro/open_v2_gui.tcl
restoreDesign build/asic_macro_v2/top/pnr/viterbi_top_v2_pnr.enc.dat viterbi_top
win
setLayerPreference allM0 -isVisible 0
setLayerPreference allM1 -isVisible 0
setLayerPreference allM2 -isVisible 1
setLayerPreference allM3 -isVisible 1
setLayerPreference allM4 -isVisible 1
setLayerPreference allM5 -isVisible 1
fit
