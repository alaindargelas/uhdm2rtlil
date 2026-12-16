# VHDL two instances (different generics) of SV cmpmax (max with boolean
# generic selecting signed compare). Reference: ref.sv, an independent
# behavioural SV model (read_verilog, and the co-sim's RTL side).
# top: mixlang_vhd_sv_cmpmax_pair
# mode: uhdm-only
# simref: ref.sv mixlang_vhd_sv_cmpmax_pair_ref
cmpmax.sv
top.vhd
