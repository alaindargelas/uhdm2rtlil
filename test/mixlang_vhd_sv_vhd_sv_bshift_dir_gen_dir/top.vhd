library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_bshift_dir_gen_dir is
  port (d : in std_logic_vector(15 downto 0);
        amt : in std_logic_vector(5 downto 0);
        left : in std_logic_vector(1 downto 0);
        q : out std_logic_vector(15 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_bshift_dir_gen_dir is
  component bshift_gen1 is
    generic (SB : integer := 3;
             ROT : boolean := false);
    port (d : in std_logic_vector(2*(2**SB)-1 downto 0);
          amt : in unsigned(2*(SB)-1 downto 0);
          left : in std_logic_vector(1 downto 0);
          q : out std_logic_vector(2*(2**SB)-1 downto 0));
  end component;
  signal u0_amt : unsigned(5 downto 0);
begin
  u0_amt <= unsigned(amt);
  u0 : bshift_gen1
    generic map (SB => 3, ROT => true)
    port map (d => d,
              amt => u0_amt,
              left => left,
              q => q);
end architecture;
