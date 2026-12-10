create_clock -name clk -period 5 [get_ports clk]
set clk_a [get_clocks -of_objects [get_pins u_pll_a/CLKOUT0]]
set clk_b [get_clocks -of_objects [get_pins u_pll_b/CLKOUT0]]
set_false_path -from $clk_a -to $clk_b
set_false_path -from $clk_b -to $clk_a
