-- Array aggregates in a compile-time evaluated function (#2420): a local
-- sized by a formal, an ascending declaration initialiser, an aggregate
-- into an array element and into a slice of one.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_eval_array_aggregate is
  port (a  : in  std_logic_vector(7 downto 0);
        o1 : out std_logic_vector(7 downto 0);
        o2 : out integer;
        o3 : out integer;
        o4 : out std_logic_vector(7 downto 0);
        o5 : out std_logic_vector(7 downto 0));
end;

architecture rtl of vhdl_eval_array_aggregate is
  type int_array is array (integer range <>) of integer;
  type byte_array is array (natural range <>) of std_logic_vector(7 downto 0);

  function gen_mask (len : natural) return std_logic_vector is
    variable res : std_logic_vector(len - 1 downto 0);
  begin
    res := (0 => '1', 2 => '1', others => '0');
    return res;
  end function;

  function pick (k : natural) return integer is
    variable v : int_array(0 to 2) := (10, 20, 30);
  begin
    return v(k);
  end function;

  function elem (k : natural) return std_logic_vector is
    variable m : byte_array(0 to 3) := (others => (others => '0'));
  begin
    m(1) := (7 => '1', others => '0');
    m(2) := (others => '1');
    m(3)(3 downto 0) := (others => '1');
    return m(k);
  end function;

  constant c1 : std_logic_vector(7 downto 0) := gen_mask(8);
  constant c4 : std_logic_vector(7 downto 0) := elem(1) or elem(3);
  constant c5 : std_logic_vector(7 downto 0) := elem(2);
begin
  o1 <= a and c1;
  o2 <= pick(0);
  o3 <= pick(2);
  o4 <= c4;
  o5 <= c5;
end;
