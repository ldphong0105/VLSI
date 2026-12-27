# Open v9 optimized sequential 6-hard-macro layout in Innovus GUI
restoreDesign build/asic_macro_v9/top/pnr/viterbi_top_v9_pnr.enc.dat viterbi_top
gui_set_draw_view place
fit
puts "=== V9 OPTIMIZED 6-MACRO LAYOUT LOADED IN GUI ==="
