create_clock -period 10 -name clk_a [get_ports clk_a]
create_clock -period 8 -name clk_b [get_ports clk_b]
create_clock -period 7 -name clk_c [get_ports clk_c]
set_clock_groups -asynchronous -group clk_a -group clk_b -group clk_c
set_false_path -to [get_pins u_inv/S]
