# A VHDL-2019 record type with no elements (`type r4 is record end
# record;`) has no bits: its signals are 0-bit wires, and two of its values
# are always equal (#2194).  They were 1-bit undriven wires, so `s4 = s4b`
# was not constant TRUE.  Reference: nvc co-sim, and the checks proven in
# test_structural.ys.  Also an empty record as a record field, a function
# argument.
# top: vhdl19_empty_record
# mode: uhdm-only
dut.vhd
