library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_macs_dir_dir_pair is
  port (a_0 : in signed(2 downto 0);
        b_0 : in signed(2 downto 0);
        c_0 : in signed(5 downto 0);
        y_0 : out signed(5 downto 0);
        a_1 : in signed(3 downto 0);
        b_1 : in signed(3 downto 0);
        c_1 : in signed(7 downto 0);
        y_1 : out signed(7 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_macs_dir_dir_pair is
  component macs_dir1 is
    generic (W : integer := 4);
    port (a_0 : in signed(W-1 downto 0);
          b_0 : in signed(W-1 downto 0);
          c_0 : in signed(2*W-1 downto 0);
          y_0 : out signed(2*W-1 downto 0);
          a_1 : in signed((W+1)-1 downto 0);
          b_1 : in signed((W+1)-1 downto 0);
          c_1 : in signed(2*(W+1)-1 downto 0);
          y_1 : out signed(2*(W+1)-1 downto 0));
  end component;
begin
  u0 : macs_dir1
    generic map (W => 3)
    port map (a_0 => a_0,
              b_0 => b_0,
              c_0 => c_0,
              y_0 => y_0,
              a_1 => a_1,
              b_1 => b_1,
              c_1 => c_1,
              y_1 => y_1);
end architecture;
