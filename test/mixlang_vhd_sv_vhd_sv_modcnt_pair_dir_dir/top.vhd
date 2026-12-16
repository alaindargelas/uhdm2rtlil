library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_modcnt_pair_dir_dir is
  port (clk : in std_logic;
        rst_n : in std_logic;
        en_0 : in std_logic;
        q_0 : out std_logic_vector(3 downto 0);
        wrap_0 : out std_logic;
        en_1 : in std_logic;
        q_1 : out std_logic_vector(2 downto 0);
        wrap_1 : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_modcnt_pair_dir_dir is
  component modcnt_dir1 is
    generic (W : integer := 4;
             M : integer := 10);
    port (clk : in std_logic;
          rst_n : in std_logic;
          en : in std_logic;
          q : out unsigned(W-1 downto 0);
          wrap : out std_logic);
  end component;
  signal u0_q : unsigned(3 downto 0);
  signal u1_q : unsigned(2 downto 0);
begin
  q_0 <= std_logic_vector(u0_q);
  u0 : modcnt_dir1
    generic map (W => 4, M => 11)
    port map (clk => clk,
              rst_n => rst_n,
              en => en_0,
              q => u0_q,
              wrap => wrap_0);
  q_1 <= std_logic_vector(u1_q);
  u1 : modcnt_dir1
    generic map (W => 3, M => 7)
    port map (clk => clk,
              rst_n => rst_n,
              en => en_1,
              q => u1_q,
              wrap => wrap_1);
end architecture;
