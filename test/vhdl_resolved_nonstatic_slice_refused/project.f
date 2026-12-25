# Concurrent drivers of a resolved signal through slices whose bounds are
# not static: each drives the whole signal (longest static prefix), so they
# are refused, not resolved bit by bit (#2211).
# top: vhdl_resolved_nonstatic_slice_refused
# mode: uhdm-only
dut.vhd
