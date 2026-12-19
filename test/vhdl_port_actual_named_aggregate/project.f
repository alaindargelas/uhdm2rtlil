# An aggregate with named choices used as a port ACTUAL takes the formal's
# subtype (#2268): `(3 => x, 2 => x, others => '0')` for a
# std_logic_vector(3 downto 0) formal came out 3 bits, sized by its
# choices, and its elements landed one position low.  Also low and range
# choices, and a formal whose range does not start at 0.  (An ascending
# std_logic_vector formal waits on #2297.)  Reference: nvc co-sim, and the checks
# proven in test_structural.ys.
# top: vhdl_port_actual_named_aggregate
# mode: uhdm-only
dut.vhd
