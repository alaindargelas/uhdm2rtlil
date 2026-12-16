library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_acc_dir_pair is
  port (clk : in std_logic;
        rst_n : in std_logic;
        en_0 : in std_logic;
        d_0 : in std_logic_vector(4 downto 0);
        q_0 : out std_logic_vector(6 downto 0);
        en_1 : in std_logic;
        d_1 : in std_logic_vector(3 downto 0);
        q_1 : out std_logic_vector(5 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_acc_dir_pair is
  component acc_pair1 is
    generic (W : integer := 6);
    port (clk : in std_logic;
          rst_n : in std_logic;
          en_0 : in std_logic;
          d_0 : in signed(W-1 downto 0);
          q_0 : out signed(W+2-1 downto 0);
          en_1 : in std_logic;
          d_1 : in signed((W-1)-1 downto 0);
          q_1 : out signed((W-1)+2-1 downto 0));
  end component;
  signal u0_d_0 : signed(4 downto 0);
  signal u0_q_0 : signed(6 downto 0);
  signal u0_d_1 : signed(3 downto 0);
  signal u0_q_1 : signed(5 downto 0);
begin
  u0_d_0 <= signed(d_0);
  q_0 <= std_logic_vector(u0_q_0);
  u0_d_1 <= signed(d_1);
  q_1 <= std_logic_vector(u0_q_1);
  u0 : acc_pair1
    generic map (W => 5)
    port map (clk => clk,
              rst_n => rst_n,
              en_0 => en_0,
              d_0 => u0_d_0,
              q_0 => u0_q_0,
              en_1 => en_1,
              d_1 => u0_d_1,
              q_1 => u0_q_1);
end architecture;
