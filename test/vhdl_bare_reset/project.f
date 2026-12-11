# A VHDL-2008 bare condition (`if rst then`, `if not rstn then`) as the
# async reset of a clocked process.  The edge lowering knew only
# `rst = '1'` / `rst = '0'`, so the process stayed combinational and
# inlined IEEE rising_edge's body ("Could not find wire 'cvt_to_x01'").
# top: vhdl_bare_reset
# mode: uhdm-only
# ghdl: vhdl_bare_reset dut.vhd -e vhdl_bare_reset
# simref: ghdl_ref.v vhdl_bare_reset
dut.vhd
