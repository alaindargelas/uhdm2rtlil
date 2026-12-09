create_clock -name clk -period 10 [get_ports clk]
set_multicycle_path -setup 2 -to [get_cells x_q_reg*]
set_multicycle_path -hold 1 -to [get_cells x_q_reg*]
