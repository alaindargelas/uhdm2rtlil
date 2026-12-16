-- A SIGNED field of a record (#2134): `resize(rq.lhs, 5)` zero-extended,
-- since the path `rq.lhs` has no typespec of its own and resize decided
-- the sign from one.  resize now follows its bound overload, and a field
-- path is as signed as the member's type in compares and arithmetic.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_record_signed_field is
  port (a, b : in  signed(3 downto 0);
        y    : out signed(5 downto 0);    -- resize(rq.lhs, 6)
        n    : out std_logic;              -- rq.lhs < rq.rhs
        s    : out signed(4 downto 0));    -- resize(rq.lhs, 5) + rq.rhs
end entity;

architecture rtl of vhdl_record_signed_field is
  type req_t is record
    lhs : signed(3 downto 0);
    rhs : signed(3 downto 0);
  end record;
  signal rq : req_t;
begin
  rq <= (lhs => a, rhs => b);
  y <= resize(rq.lhs, 6);
  n <= '1' when rq.lhs < rq.rhs else '0';
  s <= resize(rq.lhs, 5) + rq.rhs;
end architecture;
