# Recursive VHDL entities (GHDL issue2614 recursive_xor, issue1912
# popcount, issue2875 karatsuba): each level's generics differ from its
# parent's.  The levels shared the top's definition name and were bound to
# the top's module, so the netlist instantiated itself (refused by name).
# Each level is now its own $paramod: an xor tree whose top recurses, and an
# unevenly split ones-count child entity at each level (W = 7: 5, 3, 2, 1;
# W = 3: 2, 1).
# Reference: nvc co-sim, and xo = ^xi, cnt = the ones in xi[6:0] proven in
# test_structural.ys.
# top: vhdl_recursive_entity
# mode: uhdm-only
dut.vhd
