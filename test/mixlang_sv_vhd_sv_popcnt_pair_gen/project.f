# SV two instances (different generics) of VHDL generate loop of 2 of SV
# popcnt (population count). Reference: ref.sv, an independent behavioural
# SV model (read_verilog, and the co-sim's RTL side).
# top: mixlang_sv_vhd_sv_popcnt_pair_gen
# mode: uhdm-only
# simref: ref.sv mixlang_sv_vhd_sv_popcnt_pair_gen_ref
popcnt.sv
popcnt_gen1.vhd
top.sv
