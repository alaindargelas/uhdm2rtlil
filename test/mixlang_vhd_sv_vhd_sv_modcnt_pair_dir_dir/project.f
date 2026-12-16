# VHDL two instances (different generics) of SV instance of VHDL instance of
# SV modcnt (modulo-M counter, async active-low reset). Reference: ref.sv,
# an independent behavioural SV model (read_verilog, and the co-sim's RTL
# side).
# top: mixlang_vhd_sv_vhd_sv_modcnt_pair_dir_dir
# mode: uhdm-only
# simref: ref.sv mixlang_vhd_sv_vhd_sv_modcnt_pair_dir_dir_ref
modcnt.sv
modcnt_dir2.vhd
modcnt_dir1.sv
top.vhd
