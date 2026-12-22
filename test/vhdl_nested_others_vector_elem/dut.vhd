-- A nested (others => (others => v)) aggregate on an array whose element
-- is a std_logic_vector / bit_vector (#2405): the inner fill takes the
-- element's width.  It read one bit, zero-extended, so every element of
-- a constant `(others => (others => '1'))` came out 000001.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_nested_others_vector_elem is
    port ( sel : in std_logic_vector(1 downto 0);
           d   : in std_logic_vector(5 downto 0);
           y   : out std_logic_vector(5 downto 0);
           z   : out bit_vector(3 downto 0);
           w   : out std_logic_vector(3 downto 0) );
end entity;

architecture rtl of vhdl_nested_others_vector_elem is
    type slv_arr is array (natural range <>) of std_logic_vector;
    type bv_arr is array (natural range <>) of bit_vector(3 downto 0);
    constant K : slv_arr(0 to 3)(5 downto 0) := (others => (others => '1'));
    constant B : bv_arr(0 to 3) := (others => (others => '1'));
    -- never assigned: it holds its initial value
    signal S : slv_arr(0 to 1)(3 downto 0) := (others => (others => '1'));
begin
    y <= K(to_integer(unsigned(sel))) xor d;
    z <= B(to_integer(unsigned(sel))) xor to_bitvector(d(3 downto 0));
    w <= S(to_integer(unsigned(sel(0 downto 0)))) xor d(3 downto 0);
end architecture;
