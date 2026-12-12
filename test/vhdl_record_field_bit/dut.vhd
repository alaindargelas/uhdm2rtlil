-- A bit of a record field, q.keep(0): the index applies to the FIELD.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_record_field_bit is
  port (a : in  std_logic_vector(3 downto 0);
        l : in  std_logic;
        t : out std_logic;   -- q.keep(0)            == l
        u : out std_logic;   -- q.keep(1) xor a(0)   == not l xor a(0)
        v : out std_logic;   -- q.data(2) xor a(3)   == a(2) xor a(3)
        w : out std_logic_vector(1 downto 0));  -- q.data(1 downto 0) == a(1 downto 0)
end entity;

architecture rtl of vhdl_record_field_bit is
  type rec_t is record
    data : std_logic_vector(3 downto 0);
    keep : std_logic_vector(1 downto 0);
  end record;
  signal q : rec_t;
begin
  q.data    <= a;
  q.keep(0) <= l;
  q.keep(1) <= not l;
  t <= q.keep(0);
  u <= q.keep(1) xor a(0);
  v <= q.data(2) xor a(3);
  w <= q.data(1 downto 0);
end architecture;
