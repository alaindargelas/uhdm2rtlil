-- A top-level entity whose INTEGER generic has no default (#2313): nvc
-- refuses it ("must have default value or be specified using -gNAME=VALUE");
-- read_uhdm read it as 0 and built (-1 downto 0) ports.  (A positive /
-- natural one takes its 'left, as GHDL does: #2040.)
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_generic_no_default_refused is
  generic (W : integer);
  port (a : in std_logic_vector(W-1 downto 0); y : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of vhdl_generic_no_default_refused is
begin
  y <= not a;
end architecture;
