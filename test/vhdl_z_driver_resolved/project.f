# A 'Z' driven onto a RESOLVED std_logic signal is "no contribution": the
# signal's value is that of its other drivers (#2211).  An inout port of a
# child entity driven 'Z' inside and read inside returns its outer driver
# (scalar and vector), and a local signal with a 'Z' driver and a second
# driver takes the second one, whether that is a concurrent assignment, a
# clocked process or a child instance's out port.  A partly-'Z' constant
# ("ZZ01") drives its 0 / 1 bits and is kept.  A conditional 'Z' (`y <= d when en = '1' else
# 'Z'`) is a real tristate and is kept.  Before, the 'Z' was connected as
# a constant and overrode the real driver.  Reference: nvc co-sim, and the
# equalities proven in test_structural.ys.
# top: vhdl_z_driver_resolved
# mode: uhdm-only
dut.vhd
