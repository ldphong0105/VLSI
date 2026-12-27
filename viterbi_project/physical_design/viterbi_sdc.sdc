# ####################################################################

#  Created by Genus(TM) Synthesis Solution 21.19-s055_1 on Wed Dec 16 23:09:55 +07 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design viterbi_top

create_clock -name "clk" -period 4.8 -waveform {0.0 2.4} [get_ports clk]
set_clock_transition 0.1 [get_clocks clk]
set_load -pin_load 0.02 [get_ports {output_data[7]}]
set_load -pin_load 0.02 [get_ports {output_data[6]}]
set_load -pin_load 0.02 [get_ports {output_data[5]}]
set_load -pin_load 0.02 [get_ports {output_data[4]}]
set_load -pin_load 0.02 [get_ports {output_data[3]}]
set_load -pin_load 0.02 [get_ports {output_data[2]}]
set_load -pin_load 0.02 [get_ports {output_data[1]}]
set_load -pin_load 0.02 [get_ports {output_data[0]}]
set_load -pin_load 0.02 [get_ports output_done]
set_false_path -from [get_ports rstn]
group_path -weight 1.000000 -name cg_enable_group_clk -through [list \
  [get_pins u_bmu/RC_CG_HIER_INST8/enable]  \
  [get_pins u_bmu/RC_CG_HIER_INST8/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST9/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST9/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST10/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST10/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST11/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST11/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST12/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST12/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST13/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST13/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST14/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST14/RC_CGIC_INST/GATE]  \
  [get_pins u_pmu/RC_CG_HIER_INST15/enable]  \
  [get_pins u_pmu/RC_CG_HIER_INST15/RC_CGIC_INST/GATE]  \
  [get_pins u_bmu/RC_CG_HIER_INST8/enable]  \
  [get_pins u_bmu/RC_CG_HIER_INST8/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST9/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST9/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST10/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST10/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST11/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST11/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST12/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST12/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST13/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST13/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST14/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST14/RC_CGIC_INST/GATE]  \
  [get_pins u_pmu/RC_CG_HIER_INST15/enable]  \
  [get_pins u_pmu/RC_CG_HIER_INST15/RC_CGIC_INST/GATE]  \
  [get_pins u_bmu/RC_CG_HIER_INST8/enable]  \
  [get_pins u_bmu/RC_CG_HIER_INST8/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST9/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST9/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST10/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST10/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST11/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST11/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST12/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST12/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST13/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST13/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST14/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST14/RC_CGIC_INST/GATE]  \
  [get_pins u_pmu/RC_CG_HIER_INST15/enable]  \
  [get_pins u_pmu/RC_CG_HIER_INST15/RC_CGIC_INST/GATE]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST/RC_CGIC_INST/GATE]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST/RC_CGIC_INST/GATE]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST/RC_CGIC_INST/GATE]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST11/RC_CGIC_INST/GATE]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST11/RC_CGIC_INST/GATE]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST11/RC_CGIC_INST/GATE]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST/enable]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST/RC_CGIC_INST/GATE]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST11/enable]  \
  [get_pins u_acs/RC_CG_DECLONE_HIER_INST11/RC_CGIC_INST/GATE]  \
  [get_pins u_bmu/RC_CG_HIER_INST8/enable]  \
  [get_pins u_bmu/RC_CG_HIER_INST8/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST9/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST9/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST10/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST10/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST11/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST11/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST12/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST12/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST13/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST13/RC_CGIC_INST/GATE]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST14/enable]  \
  [get_pins u_fsm_ctrl/RC_CG_HIER_INST14/RC_CGIC_INST/GATE]  \
  [get_pins u_pmu/RC_CG_HIER_INST15/enable]  \
  [get_pins u_pmu/RC_CG_HIER_INST15/RC_CGIC_INST/GATE] ]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports viterbi_enable]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[15]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[14]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[13]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[12]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[11]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[10]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[9]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[8]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[7]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[6]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[5]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[4]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[3]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[2]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[1]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {input_data[0]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {output_data[7]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {output_data[6]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {output_data[5]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {output_data[4]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {output_data[3]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {output_data[2]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {output_data[1]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports {output_data[0]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.4 [get_ports output_done]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports rstn]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports viterbi_enable]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[15]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[14]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[13]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[12]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[11]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[10]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[9]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[8]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[7]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[6]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[5]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[4]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[3]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[2]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[1]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -library sky130_fd_sc_hd__ss_100C_1v60 -pin "X" [get_ports {input_data[0]}]
set_clock_uncertainty -setup 0.15 [get_clocks clk]
set_clock_uncertainty -hold 0.05 [get_clocks clk]
## List of unsupported SDC commands ##
set_max_area 6500
