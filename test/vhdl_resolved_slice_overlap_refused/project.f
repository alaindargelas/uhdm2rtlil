# Two concurrent drivers of overlapping slices of a resolved std_logic_vector
# are refused by name: the reader kept one of them for the shared bits, and
# std_logic resolution is not modelled (#2211).
# top: vhdl_resolved_slice_overlap_refused
# mode: uhdm-only
dut.vhd
