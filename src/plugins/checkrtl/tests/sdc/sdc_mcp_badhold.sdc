create_clock -name clk -period 10 [get_ports clk]
set_multicycle_path -setup 3 -from [get_cells a_q_reg*] -to [get_cells b_q_reg*]
set_multicycle_path -hold 1 -from [get_cells a_q_reg*] -to [get_cells b_q_reg*]
