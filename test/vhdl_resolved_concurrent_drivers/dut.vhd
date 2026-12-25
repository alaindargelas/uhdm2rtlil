-- Several concurrent assignments drive one resolved std_logic signal: each
-- is a value and an enable (`d when c else 'Z'` is d enabled by c), and
-- the std_logic resolution is read bit by bit.  With none enabled the bit
-- is 'Z'; with the enabled ones agreeing, their value; else 'X'.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_resolved_concurrent_drivers is
  port (
    di     : in  std_logic_vector(3 downto 0);
    en     : in  std_logic_vector(3 downto 0);
    b      : in  std_logic_vector(7 downto 0);
    c, d   : in  std_logic;
    bus_o  : out std_logic;
    inv_o  : out std_logic;
    two_o  : out std_logic;
    part_o : out std_logic_vector(7 downto 0);
    vec_o  : out std_logic_vector(3 downto 0);
    nest_o : out std_logic
  );
end entity;

architecture rtl of vhdl_resolved_concurrent_drivers is
  signal s_bus : std_logic;
begin
  -- A tri-state bus of four drivers.
  s_bus <= di(0) when en(0) = '1' else 'Z';
  s_bus <= di(1) when en(1) = '1' else 'Z';
  s_bus <= di(2) when en(2) = '1' else 'Z';
  s_bus <= di(3) when en(3) = '1' else 'Z';
  bus_o <= s_bus;
  inv_o <= not s_bus;

  -- Two plain drivers: their value when they agree, else 'X'.
  two_o <= c;
  two_o <= d;

  -- A whole write and a one-bit write.
  part_o    <= b;
  part_o(5) <= '0';

  -- A vector driver with (others => 'Z') and a one-bit driver.
  vec_o    <= di when c = '1' else (others => 'Z');
  vec_o(3) <= d when en(0) = '1' else 'Z';

  -- A 'Z' in the middle of a when / else chain.
  nest_o <= di(0) when en(0) = '1' else 'Z' when en(1) = '1' else di(1);
  nest_o <= di(2) when en(1) = '1' else 'Z';
end architecture;
