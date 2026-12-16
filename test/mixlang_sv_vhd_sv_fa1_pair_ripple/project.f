# SV two instances (different generics) of VHDL generate ripple chain of SV
# fa1 (full adder). Reference: ref.sv, an independent behavioural SV model
# (read_verilog, and the co-sim's RTL side).
# top: mixlang_sv_vhd_sv_fa1_pair_ripple
# mode: uhdm-only
# simref: ref.sv mixlang_sv_vhd_sv_fa1_pair_ripple_ref
fa1.sv
fa1_ripple1.vhd
top.sv
