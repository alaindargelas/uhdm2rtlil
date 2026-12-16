library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity satadd_dir1 is
  generic (W : integer := 8);
  port (a_0 : in unsigned(W-1 downto 0);
        b_0 : in unsigned(W-1 downto 0);
        s_0 : out unsigned(W-1 downto 0);
        ovf_0 : out std_logic;
        a_1 : in unsigned((W+1)-1 downto 0);
        b_1 : in unsigned((W+1)-1 downto 0);
        s_1 : out unsigned((W+1)-1 downto 0);
        ovf_1 : out std_logic);
end entity;
architecture rtl of satadd_dir1 is
  component satadd_pair2 is
    generic (W : integer := 8);
    port (a_0 : in unsigned(W-1 downto 0);
          b_0 : in unsigned(W-1 downto 0);
          s_0 : out unsigned(W-1 downto 0);
          ovf_0 : out std_logic;
          a_1 : in unsigned((W+1)-1 downto 0);
          b_1 : in unsigned((W+1)-1 downto 0);
          s_1 : out unsigned((W+1)-1 downto 0);
          ovf_1 : out std_logic);
  end component;
begin
  u0 : satadd_pair2
    generic map (W => W)
    port map (a_0 => a_0,
              b_0 => b_0,
              s_0 => s_0,
              ovf_0 => ovf_0,
              a_1 => a_1,
              b_1 => b_1,
              s_1 => s_1,
              ovf_1 => ovf_1);
end architecture;
