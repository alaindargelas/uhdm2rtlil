# Several drivers of a resolved std_logic signal, one of them a weak 'H':
# refused by name.  Read as 1, 'H' would not resolve as the std_logic
# table does ('H' with '0' is '0') (#2211).
# top: vhdl_resolved_multi_driver_refused
# mode: uhdm-only
dut.vhd
