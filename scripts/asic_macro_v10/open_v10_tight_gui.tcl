# Open v10 tight 6-hard-macro layout in Innovus GUI
restoreDesign build/asic_macro_v10/top_tight/pnr/viterbi_top_v10_tight_pnr.enc.dat viterbi_top
gui_set_draw_view place
fit
puts "=== V10 TIGHT 6-MACRO LAYOUT LOADED IN GUI ==="
