library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_mskeq_pair is
  port (a_0 : in std_logic_vector(5 downto 0);
        b_0 : in std_logic_vector(5 downto 0);
        m_0 : in std_logic_vector(5 downto 0);
        eq_0 : out std_logic;
        diff_0 : out std_logic_vector(5 downto 0);
        a_1 : in std_logic_vector(2 downto 0);
        b_1 : in std_logic_vector(2 downto 0);
        m_1 : in std_logic_vector(2 downto 0);
        eq_1 : out std_logic;
        diff_1 : out std_logic_vector(2 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_mskeq_pair is
  component mskeq is
    generic (W : integer := 6);
    port (a : in std_logic_vector(W-1 downto 0);
          b : in std_logic_vector(W-1 downto 0);
          m : in std_logic_vector(W-1 downto 0);
          eq : out boolean;
          diff : out std_logic_vector(W-1 downto 0));
  end component;
  signal u0_eq : boolean;
  signal u1_eq : boolean;
begin
  eq_0 <= '1' when u0_eq else '0';
  u0 : mskeq
    generic map (W => 6)
    port map (a => a_0,
              b => b_0,
              m => m_0,
              eq => u0_eq,
              diff => diff_0);
  eq_1 <= '1' when u1_eq else '0';
  u1 : mskeq
    generic map (W => 3)
    port map (a => a_1,
              b => b_1,
              m => m_1,
              eq => u1_eq,
              diff => diff_1);
end architecture;
