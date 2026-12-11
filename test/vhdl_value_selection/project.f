# A selection of a value (`f(x)(3 downto 0)`, `to_unsigned(n, 8)(7 downto 4)`):
# Surelog #4492 hands it over as a hier_path headed by the call, whose selects
# index the call's result.  The reader made a wire of the whole text.
# Reference: GHDL's synthesis.
# top: vhdl_value_selection
# mode: uhdm-only
# ghdl: vhdl_value_selection dut.vhd -e vhdl_value_selection
# simref: ghdl_ref.v vhdl_value_selection
dut.vhd
