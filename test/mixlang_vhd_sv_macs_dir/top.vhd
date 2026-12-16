library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_macs_dir is
  port (a : in signed(4 downto 0);
        b : in signed(4 downto 0);
        c : in signed(9 downto 0);
        y : out signed(9 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_macs_dir is
  component macs is
    generic (W : integer := 4);
    port (a : in signed(W-1 downto 0);
          b : in signed(W-1 downto 0);
          c : in signed(2*W-1 downto 0);
          y : out signed(2*W-1 downto 0));
  end component;
begin
  u0 : macs
    generic map (W => 5)
    port map (a => a,
              b => b,
              c => c,
              y => y);
end architecture;
