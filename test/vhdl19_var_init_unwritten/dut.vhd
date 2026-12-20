-- A VHDL variable read but never written holds its declared initial
-- value (#2328): a process variable was imported as an undriven wire, and
-- a variable of a sequential block in a function read X.  Without an
-- initial value a ranged integer holds its left bound and a bit '0'.
entity vhdl19_var_init_unwritten is
  port ( a : in integer range 0 to 8;
         y1, y2, y3 : out integer range 0 to 15;
         y4 : out bit_vector(3 downto 0) );
end entity;
architecture rtl of vhdl19_var_init_unwritten is
  impure function f (x : integer) return integer is
  begin
    blk : block is
      variable t : integer := 7;
    begin
      return x + t;
    end block blk;
  end function;
begin
  process (a) is
    variable n : integer := 7;
    variable v : bit_vector(3 downto 0) := "1010";
    variable r : integer range 3 to 9;
    variable b : bit;
  begin
    y1 <= a + n;
    y2 <= a + r;
    if b = '0' and a > 4 then
      y4 <= v;
    else
      y4 <= not v;
    end if;
  end process;
  y3 <= f(a);
end architecture;
