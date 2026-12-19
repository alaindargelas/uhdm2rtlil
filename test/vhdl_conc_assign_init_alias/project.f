# VHDL signals with different initial values assigned concurrently from
# one net (#2267): `signal s2 : integer_vector(1 to 2) := (0, 1)` with
# `s2 <= (others => a)`, and two bit signals on one input.  Their initial
# values are never observable, and yosys aborted on them ("Conflicting init
# values").  A register's initial value is state and is kept: `t2 <= r2`
# with r2 a register array starts at r2's value, not t2's own.
# Reference: nvc co-sim, and test_structural.ys.
# top: vhdl_conc_assign_init_alias
# mode: uhdm-only
dut.vhd
