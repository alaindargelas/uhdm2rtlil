# A variable slice whose bounds are a constant apart without being the same
# expression plus a constant: ((cnt+1)*W - 1 downto cnt*W) (#2006).  Every
# write landed in slot 0.  Reference: GHDL's synthesis.
# top: vhdl_variable_slice_write
# mode: uhdm-only
# ghdl: vhdl_variable_slice_write dut.vhd -e vhdl_variable_slice_write
# simref: ghdl_ref.v vhdl_variable_slice_write
dut.vhd
