# Open v6 6-fence layout in Innovus GUI
restoreDesign build/asic_spec_v6/pnr/viterbi_top_v6_pnr.enc.dat viterbi_top
gui_set_draw_view fplan
fit
puts "=== V6 6-FENCE LAYOUT LOADED IN GUI ==="
