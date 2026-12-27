# Open v8 sequential 6-hard-macro layout in Innovus GUI
restoreDesign build/asic_macro_v8/top/pnr/viterbi_top_v8_pnr.enc.dat viterbi_top
gui_set_draw_view place
fit
puts "=== V8 SEQUENTIAL 6-MACRO LAYOUT LOADED IN GUI ==="
