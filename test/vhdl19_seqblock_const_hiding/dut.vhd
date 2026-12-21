-- A constant of a VHDL-2019 sequential block is elaborated in declaration
-- order (#2342): 'a' in c's initial value is the PROCESS variable, which
-- the block's later 'variable a' hides only from its declaration on; d,
-- declared after it, reads the block's a.  nvc --std=2019: all TRUE.
entity vhdl19_seqblock_const_hiding is
  port ( clk : in bit; n : in integer range 1 to 100; ok1, ok2, ok3, ok4, ok5 : out boolean );
end entity;
architecture rtl of vhdl19_seqblock_const_hiding is
begin
  process (n) is
    variable a : integer;
  begin
    a := n;
    block is
      variable b : integer := 7;
      constant c : integer := a + b;   -- outer a, inner b's initial value
      variable a : integer := 99;
      constant d : integer := a * 2;   -- inner a: 198
    begin
      b := 1000;
      ok1 <= c = n + 7;
      ok2 <= d = 198;
      a := 5;
      ok3 <= c = n + 7 and d = 198;
    end block;
  end process;
  process (clk) is
    variable a : integer := 0;
  begin
    if clk'event and clk = '1' then
      a := n;
      block is
        constant c : integer := a + 1;
        variable a : integer := 50;
      begin
        ok4 <= c = n + 1;
        ok5 <= a = 50;
      end block;
    end if;
  end process;
end architecture;
