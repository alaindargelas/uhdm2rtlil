# A function of a USER generic package instance reads like any other
# function; twin of vhdl_float_generic_instance_refused (#2284).
# Reference: GHDL's synthesis (# ghdl:), proved port to port.
# top: vhdl_generic_pkg_instance_user
# mode: uhdm-only
# ghdl: vhdl_generic_pkg_instance_user dut.vhd -e vhdl_generic_pkg_instance_user
dut.vhd
