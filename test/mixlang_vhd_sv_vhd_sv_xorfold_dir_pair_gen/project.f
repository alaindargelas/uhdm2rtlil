# VHDL instance of SV two instances (different generics) of VHDL generate
# loop of 2 of SV xorfold (XOR fold of K chunks). Reference: ref.sv, an
# independent behavioural SV model (read_verilog, and the co-sim's RTL
# side).
# top: mixlang_vhd_sv_vhd_sv_xorfold_dir_pair_gen
# mode: uhdm-only
# simref: ref.sv mixlang_vhd_sv_vhd_sv_xorfold_dir_pair_gen_ref
xorfold.sv
xorfold_gen2.vhd
xorfold_pair1.sv
top.vhd
