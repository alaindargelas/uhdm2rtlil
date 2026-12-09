create_clock -period 10 -name clkin [get_ports clkin]
# No -source, and not on an output of a clock generator: nothing to rename.
create_generated_clock -name d_clk [get_ports d]
