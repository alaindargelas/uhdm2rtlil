create_clock -period 10 -name clkin [get_ports clkin]
# Renaming auto-derived clocks (UG903): no -source on a PLL output.
create_generated_clock -name c2a_clk [get_pins u_pll2/CLKOUT0]
create_generated_clock -name c2b_clk [get_pins u_pll2/CLKOUT1]
