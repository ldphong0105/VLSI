# Run in Innovus GUI inside VNC from ~/phong_k68/VLSI:
#   innovus -init scripts/asic_fence_v4/open_v4_gui.tcl
restoreDesign build/asic_fence_v4/pnr/viterbi_top_v4_pnr.enc.dat viterbi_top
win
setLayerPreference allM0 -isVisible 0
setLayerPreference allM1 -isVisible 0
setLayerPreference allM2 -isVisible 1
setLayerPreference allM3 -isVisible 1
setLayerPreference allM4 -isVisible 1
setLayerPreference allM5 -isVisible 1
fit
