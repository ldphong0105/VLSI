# Hierarchical Viterbi Decoder SDC (208.3 MHz = 4.8 ns: keeps Area <= 7000 um2 with 9 preserved submodules)
create_clock -name clk -period 4.8 [get_ports clk]
set_max_area 6500
set_clock_uncertainty -setup 0.15 [get_clocks clk]
set_clock_uncertainty -hold  0.05 [get_clocks clk]
set_clock_transition 0.1 [get_clocks clk]

set_input_delay  0.4 -clock clk [remove_from_collection [all_inputs] [get_ports {clk rstn}]]
set_output_delay 0.4 -clock clk [all_outputs]
set_false_path -from [get_ports rstn]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 [remove_from_collection [all_inputs] [get_ports clk]]
set_load 0.02 [all_outputs]
