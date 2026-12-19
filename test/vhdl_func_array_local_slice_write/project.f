# Slice writes into an ARRAY variable of a function (`variable rv :
# integer_vector(1 to 4)`, #2288): `rv(2 to 3) := (p, q)` puts p at index 2
# and q at index 3, on an ascending and a descending local, from an
# aggregate (also a one-element `(0 => p)`) or another array variable.  The
# slice was placed at min(l, r) elements and the aggregate came out one
# element wide.  Also the `(others => 9)` initial value of such a local,
# which replicated bit 0 of 9.  Reference: nvc co-sim, and the checks
# proven in test_structural.ys.
# top: vhdl_func_array_local_slice_write
# mode: uhdm-only
dut.vhd
