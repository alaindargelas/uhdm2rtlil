create_clock -period 10 -name clkin [get_ports clkin]
create_generated_clock -name cm0 -source [get_pins u_mux/I0] -divide_by 1 [get_pins u_mux/O]
create_generated_clock -name cm1 -source [get_pins u_mux/I1] -divide_by 1 -add -master_clock [get_clocks -of [get_pins u_mux/I1]] [get_pins u_mux/O]
set_clock_groups -physically_exclusive -group cm0 -group cm1
set_false_path -from [get_clocks -of_objects [get_pins u_pll/CLKOUT0]] -to [get_clocks {cm0 cm1}]
