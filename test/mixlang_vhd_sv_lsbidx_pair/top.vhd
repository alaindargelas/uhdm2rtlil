library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_lsbidx_pair is
  port (r_0 : in std_logic_vector(7 downto 0);
        idx_0 : out std_logic_vector(2 downto 0);
        vld_0 : out std_logic;
        r_1 : in std_logic_vector(3 downto 0);
        idx_1 : out std_logic_vector(1 downto 0);
        vld_1 : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_lsbidx_pair is
  component lsbidx is
    generic (W : integer := 8;
             B : integer := 3);
    port (r : in std_logic_vector(W-1 downto 0);
          idx : out unsigned(B-1 downto 0);
          vld : out std_logic);
  end component;
  signal u0_idx : unsigned(2 downto 0);
  signal u1_idx : unsigned(1 downto 0);
begin
  idx_0 <= std_logic_vector(u0_idx);
  u0 : lsbidx
    generic map (W => 8, B => 3)
    port map (r => r_0,
              idx => u0_idx,
              vld => vld_0);
  idx_1 <= std_logic_vector(u1_idx);
  u1 : lsbidx
    generic map (W => 4, B => 2)
    port map (r => r_1,
              idx => u1_idx,
              vld => vld_1);
end architecture;
