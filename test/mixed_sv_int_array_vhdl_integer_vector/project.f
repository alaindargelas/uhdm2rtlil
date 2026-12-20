# An SV `int v [0:2]` at a VHDL integer_vector input and output port:
# converted per element, not resized as one vector (#2312).  Negative
# elements check the sign extension.  (Surelog MixedLangCob
# sv_top_vhdl_integer_vector.)
# top: mixed_sv_int_array_vhdl_integer_vector
# mode: uhdm-only
vsum.vhd
top.sv
