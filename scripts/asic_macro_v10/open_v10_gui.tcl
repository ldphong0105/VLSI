# Open v10 optimized sequential 6-hard-macro layout in Innovus GUI
restoreDesign build/asic_macro_v10/top/pnr/viterbi_top_v10_pnr.enc.dat viterbi_top
gui_set_draw_view place
fit
puts "=== V10 OPTIMIZED 6-MACRO LAYOUT LOADED IN GUI ==="
