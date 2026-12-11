# A function writes a slice of a record field of its local, with variable
# bounds a constant apart and with constant bounds.  Both writes were
# dropped.  Reference: GHDL.
# top: vhdl_func_record_slice_write
# mode: uhdm-only
# ghdl: vhdl_func_record_slice_write dut.vhd -e vhdl_func_record_slice_write
# simref: ghdl_ref.v vhdl_func_record_slice_write
dut.vhd
