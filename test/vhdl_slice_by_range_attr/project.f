# A slice by another object's range attribute, `v(o'range)` /
# `v(o'reverse_range)` (GhdlSynth issue2177 vlm5030_gl, #2027): Surelog's
# bit select indexed by the attribute imported EMPTY and the read was
# dropped (a constant 0 output).  Reference: GHDL.
# top: vhdl_slice_by_range_attr
# mode: uhdm-only
# ghdl: vhdl_slice_by_range_attr dut.vhd -e vhdl_slice_by_range_attr
# simref: ghdl_ref.v vhdl_slice_by_range_attr
dut.vhd
