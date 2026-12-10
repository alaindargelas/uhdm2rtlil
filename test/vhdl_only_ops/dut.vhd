library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The operators SystemVerilog does not have: rol / ror,
-- nand / nor, abs, ??, and the VHDL-2008 matching relations.  read_uhdm
-- imported each as an empty value.
entity vhdl_only_ops is
  port (
    a      : in  signed(7 downto 0);
    u      : in  unsigned(7 downto 0);
    x, y   : in  bit_vector(7 downto 0);
    n      : in  natural range 0 to 7;
    s      : in  std_ulogic_vector(3 downto 0);
    t      : in  std_ulogic_vector(3 downto 0);
    o_abs  : out signed(7 downto 0);
    o_rol  : out unsigned(7 downto 0);
    o_ror  : out unsigned(7 downto 0);
    o_nand : out bit_vector(7 downto 0);
    o_nor  : out bit_vector(7 downto 0);
    o_meq  : out std_ulogic;
    o_mne  : out std_ulogic;
    o_mlt  : out std_ulogic;
    o_mge  : out std_ulogic;
    o_cond : out std_ulogic);
end vhdl_only_ops;

architecture rtl of vhdl_only_ops is
begin
  o_abs  <= abs a;
  o_rol  <= u rol n;
  o_ror  <= u ror n;
  o_nand <= x nand y;
  o_nor  <= x nor y;
  o_meq  <= s ?= t;
  o_mne  <= s ?/= t;
  o_mlt  <= unsigned(s) ?< unsigned(t);
  o_mge  <= unsigned(s) ?>= unsigned(t);
  o_cond <= '1' when ?? s(0) else '0';
end rtl;
