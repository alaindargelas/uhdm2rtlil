library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity condrev_dir1 is
  generic (W : integer := 6);
  port (d : in std_logic_vector(W-1 downto 0);
        en : in boolean;
        q : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of condrev_dir1 is
  component condrev_dir2 is
    generic (W : integer := 6);
    port (d : in std_logic_vector(W-1 downto 0);
          en : in boolean;
          q : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : condrev_dir2
    generic map (W => W)
    port map (d => d,
              en => en,
              q => q);
end architecture;
