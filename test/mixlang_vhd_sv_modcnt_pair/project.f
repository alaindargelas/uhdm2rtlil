# VHDL two instances (different generics) of SV modcnt (modulo-M counter,
# async active-low reset). Reference: ref.sv, an independent behavioural SV
# model (read_verilog, and the co-sim's RTL side).
# top: mixlang_vhd_sv_modcnt_pair
# mode: uhdm-only
# simref: ref.sv mixlang_vhd_sv_modcnt_pair_ref
modcnt.sv
top.vhd
