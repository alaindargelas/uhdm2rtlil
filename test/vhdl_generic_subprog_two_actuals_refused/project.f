# Two instances binding a generic function differently share one module
# body, in which the call is unbound: main read y0 = y1 = 0 (nvc: y0 = not a,
# y1 = a).  Refused by name (#2323).
# top: vhdl_generic_subprog_two_actuals_refused
# mode: uhdm-only
dut.vhd
