library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_mskeq_dir_pair is
  port (a_0 : in std_logic_vector(2 downto 0);
        b_0 : in std_logic_vector(2 downto 0);
        m_0 : in std_logic_vector(2 downto 0);
        eq_0 : out std_logic;
        diff_0 : out std_logic_vector(2 downto 0);
        a_1 : in std_logic_vector(4 downto 0);
        b_1 : in std_logic_vector(4 downto 0);
        m_1 : in std_logic_vector(4 downto 0);
        eq_1 : out std_logic;
        diff_1 : out std_logic_vector(4 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_mskeq_dir_pair is
  component mskeq_pair1 is
    generic (W : integer := 6);
    port (a_0 : in std_logic_vector(W-1 downto 0);
          b_0 : in std_logic_vector(W-1 downto 0);
          m_0 : in std_logic_vector(W-1 downto 0);
          eq_0 : out boolean;
          diff_0 : out std_logic_vector(W-1 downto 0);
          a_1 : in std_logic_vector((W+2)-1 downto 0);
          b_1 : in std_logic_vector((W+2)-1 downto 0);
          m_1 : in std_logic_vector((W+2)-1 downto 0);
          eq_1 : out boolean;
          diff_1 : out std_logic_vector((W+2)-1 downto 0));
  end component;
  signal u0_eq_0 : boolean;
  signal u0_eq_1 : boolean;
begin
  eq_0 <= '1' when u0_eq_0 else '0';
  eq_1 <= '1' when u0_eq_1 else '0';
  u0 : mskeq_pair1
    generic map (W => 3)
    port map (a_0 => a_0,
              b_0 => b_0,
              m_0 => m_0,
              eq_0 => u0_eq_0,
              diff_0 => diff_0,
              a_1 => a_1,
              b_1 => b_1,
              m_1 => m_1,
              eq_1 => u0_eq_1,
              diff_1 => diff_1);
end architecture;
