create_clock -name clk_a -period 10 [get_ports clk_a]
create_clock -name clk_b -period 7 [get_ports clk_b]
set_false_path -to [get_cells s1_reg]
set_false_path -to [get_cells *_q_reg]
