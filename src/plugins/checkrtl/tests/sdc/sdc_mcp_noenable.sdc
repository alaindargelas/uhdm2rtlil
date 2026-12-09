create_clock -name clk -period 10 [get_ports clk]
set_multicycle_path -setup 2 -from [get_cells c_q_reg*] -to [get_cells e_q_reg*]
set_multicycle_path -hold 1 -from [get_cells c_q_reg*] -to [get_cells e_q_reg*]
