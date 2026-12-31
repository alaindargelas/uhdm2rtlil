-- Two VHDL attribute reads that imported as NOTHING, so a comparison with
-- them was a silent constant (GHDL VESTs Cob triage):
--  * an attribute of a RANGE (`t'range'left`) is the attribute of the object
--    it is the range of (clifton-labs simple-range-attribute).  'reverse_range
--    is handled the same way, reversed, but is not checked here: nvc 1.23.1,
--    the co-sim's simulator, gives `t'reverse_range'left` as t'left (GHDL
--    gives t'right, as the LRM's reversed range does);
--  * `p'length` of an unconstrained STRING procedure formal is the actual's
--    length in characters (billowitch tc1422 check_2).
entity vhdl_attr_range_string_formal is
  port (a : in  bit_vector(15 downto 0);
        y : out bit_vector(15 downto 0));
end entity;

architecture rtl of vhdl_attr_range_string_formal is
  type my_type is array (2 to 5) of integer;
  type dn_type is array (9 downto 6) of bit;
  signal c1, c2 : bit;                  -- expect '1', '1'
  signal n3     : integer range 0 to 15; -- expect 3
begin
  pr: process (all) is
    procedure proc1(constant p : in string; variable l : out integer) is
    begin
      l := p'length;
    end procedure;
    constant c : string := "Testing";
    variable l, m : integer;
    variable k : integer;
  begin
    c1 <= '0'; c2 <= '0';
    proc1("Testing!", m);
    if m = 8 then c1 <= '1'; end if;
    proc1(c, l);
    if l = c'length then c2 <= '1'; end if;
    proc1("abc", k);
    n3 <= k;
  end process;
  y(0)  <= a(0)  when my_type'range'left = 2 else not a(0);
  y(1)  <= a(1)  when my_type'range'right = 5 else not a(1);
  y(2)  <= a(2)  when my_type'range'high = 5 else not a(2);
  y(3)  <= a(3)  when my_type'range'low = 2 else not a(3);
  y(4)  <= a(4)  when dn_type'range'low = 6 else not a(4);
  y(5)  <= a(5)  when dn_type'range'left = 9 else not a(5);
  y(6)  <= a(6)  when dn_type'range'right = 6 else not a(6);
  y(7)  <= a(7)  when dn_type'range'ascending = false else not a(7);
  y(8)  <= a(8) xor c1 xor '1';
  y(9)  <= a(9) xor c2 xor '1';
  y(15 downto 10) <= a(15 downto 10) when n3 = 3 else not a(15 downto 10);
end architecture;
