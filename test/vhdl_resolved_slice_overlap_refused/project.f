# Two concurrent drivers of overlapping slices of a resolved std_logic_vector,
# resolved bit by bit; a shared bit that can be 'X' reaches a comparison,
# which reads 'X' as an ordinary value: refused by name (#2211).
# top: vhdl_resolved_slice_overlap_refused
# mode: uhdm-only
dut.vhd
