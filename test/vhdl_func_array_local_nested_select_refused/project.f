# A VHDL function's nested select write into a local `r : x'subtype` of an
# array of vectors (`r(i)(j) := x`) is refused by name: the write was
# dropped (nvc: y = not a).
# top: vhdl_func_array_local_nested_select_refused
# mode: uhdm-only
dut.vhd
