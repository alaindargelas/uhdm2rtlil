-- A compile-time fold of IEEE To_X01Z over a SLICE of an ascending local
-- (std_logic_1164's to_hstring: `To_X01Z(padded_value(4*i-3 to 4*i))`,
-- GhdlSynthCob img03).  Three things went wrong: the evaluator collected
-- the slice lowest index first, so p(5 to 8) = "1000" read "0001"; it
-- interpreted To_X01Z's body (a `1 to s'length` local and a table lookup),
-- which returned "1111"; and it measured an actual whose bounds name the
-- caller's loop variable by importing them, which made `i` a module wire.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_func_asc_slice_x01z is
  port (a : in  std_ulogic_vector(3 downto 0);
        y : out std_ulogic_vector(7 downto 0);   -- a & a xor swapn(x"81")
        z : out std_ulogic_vector(3 downto 0));  -- a xor pick(x"C2", 1) xor pick(x"5A", 2)
end entity;
architecture rtl of vhdl_func_asc_slice_x01z is
  -- the two nibbles of v, exchanged
  function swapn (v : std_ulogic_vector(7 downto 0)) return std_ulogic_vector is
    variable p : std_ulogic_vector(1 to 8);
  begin
    p := v;
    return To_X01Z(p(5 to 8)) & To_X01Z(p(1 to 4));
  end function;
  -- nibble k of v, counted from the left
  function pick (v : std_ulogic_vector(7 downto 0); k : integer) return std_ulogic_vector is
    variable p : std_ulogic_vector(1 to 8);
    variable q : std_ulogic_vector(1 to 4) := "0000";
  begin
    p := v;
    for i in 1 to 2 loop
      if i = k then
        q := To_X01Z(p(4*i-3 to 4*i));
      end if;
    end loop;
    return q;
  end function;
begin
  y <= (a & a) xor swapn(x"81");
  z <= a xor pick(x"C2", 1) xor pick(x"5A", 2);
end architecture;
