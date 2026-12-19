# A slice write to an ASCENDING function-local vector lands on the bits of
# its own index range (#2203): `rv(2 to 3)` of `rv : std_logic_vector(1 to
# 3)` is bits [1:0], including through a descending alias (`ra(1 downto 0)`,
# which Surelog emits as rv[2:3]), also with a bound from an alias of
# the formal (`ra(xa'left downto 0)`).  It was placed at min(l, r), past the
# end, reported out of bounds and dropped.  A descending local is unchanged.
# Reference: GHDL.
# top: vhdl_func_local_asc_slice_write
# mode: uhdm-only
# ghdl: vhdl_func_local_asc_slice_write dut.vhd -e vhdl_func_local_asc_slice_write
# simref: ghdl_ref.v vhdl_func_local_asc_slice_write
dut.vhd
