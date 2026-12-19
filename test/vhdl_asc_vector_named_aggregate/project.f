# A named-choice aggregate for an ASCENDING vector (#2297): `(1 => x,
# others => '0')` for a std_logic_vector(0 to 3) is "0x00", the left index
# at the MSB.  It came out mirrored, as a signal target, a constant and a
# port actual alike.  Also a range choice on `2 to 7`, and a descending
# control.  Reference: nvc co-sim, and the checks proven in
# test_structural.ys.
# top: vhdl_asc_vector_named_aggregate
# mode: uhdm-only
dut.vhd
