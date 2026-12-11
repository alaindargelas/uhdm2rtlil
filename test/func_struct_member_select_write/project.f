# A function writes selects of a struct member of its local (constant
# slice, bit, `+:` and `-:` windows).  read_verilog cannot parse such a
# target, so this is uhdm-only: the read_slang miter (test_slang_equiv.ys)
# and the Verilator co-sim are the gates.
# top: func_struct_member_select_write
# mode: uhdm-only

dut.sv
