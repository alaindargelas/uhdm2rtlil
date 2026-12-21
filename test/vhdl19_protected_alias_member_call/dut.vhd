-- A method call whose prefix is a protected object's private member
-- (pv.c1.increment / pv.c1.get, what Surelog makes of the aliases
-- pv.inc1 / pv.get1, VHDL-2019 LCS-2016-014a) works on pv.c1's state
-- (#2348).  nvc --std=2019: ok1 and ok2 TRUE on every cycle.
entity vhdl19_protected_alias_member_call is
  port ( clk, e : in bit; ok1, ok2 : out boolean );
end entity;
architecture rtl of vhdl19_protected_alias_member_call is
  type counter_t is protected
    procedure increment;
    impure function get return natural;
  end protected;
  type counter_t is protected body
    variable count : natural range 0 to 255 := 0;
    procedure increment is
    begin
      count := (count + 1) mod 256;
    end procedure;
    impure function get return natural is
    begin
      return count;
    end function;
  end protected body;

  type pair_t is protected
    private variable c1 : counter_t;
    private variable c2 : counter_t;
    alias inc1 is c1.increment [];               -- used from outside
    alias get1 is c1.get [return natural];
    alias inc2a is c2.increment [];              -- used inside the body
    alias get2a is c2.get [return natural];
    procedure inc2;
    impure function get return natural;          -- same name as counter_t.get
  end protected;
  type pair_t is protected body
    procedure inc2 is
    begin
      inc2a;
    end procedure;
    impure function get return natural is
    begin
      return get2a;
    end function;
  end protected body;

  signal g1, g2, r : natural := 0;
begin
  process (clk) is
    variable pv : pair_t;
    variable n : natural range 0 to 255 := 0;
  begin
    if clk'event and clk = '1' then
      if e = '1' then
        pv.inc1;
        pv.inc2;
        n := (n + 1) mod 256;
      end if;
      g1 <= pv.get1;
      g2 <= pv.get;
      r <= n;
    end if;
  end process;
  ok1 <= g1 = r;
  ok2 <= g2 = r;
end architecture;
