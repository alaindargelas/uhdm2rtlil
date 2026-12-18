-- #2200: a protected-type object declared INSIDE a protected type body,
-- driven through the outer type's procedures (with and without an
-- argument) from a clocked process.
entity vhdl_protected_nested_procedure is
  port (clk, e, f : in  bit;
        d         : in  bit_vector(3 downto 0);
        q, h      : out bit_vector(3 downto 0));
end entity;

architecture a of vhdl_protected_nested_procedure is
  type t_counter is protected
    procedure increment;
    procedure add (n : natural range 0 to 15);
    impure function get return natural;
  end protected;
  type t_counter is protected body
    variable count : natural range 0 to 15 := 0;
    procedure increment is begin count := (count + 1) mod 16; end procedure;
    procedure add (n : natural range 0 to 15) is begin count := (count + n) mod 16; end procedure;
    impure function get return natural is begin return count; end function;
  end protected body;

  type t_outer is protected
    procedure inc;
    procedure addb (n : natural range 0 to 15);
    impure function get return natural;
    impure function get_hits return natural;
  end protected;
  type t_outer is protected body
    variable c    : t_counter;          -- the nested protected object
    variable hits : natural range 0 to 15 := 0;
    procedure inc is begin c.increment; hits := (hits + 1) mod 16; end procedure;
    procedure addb (n : natural range 0 to 15) is begin c.add(n); end procedure;
    impure function get return natural is begin return c.get; end function;
    impure function get_hits return natural is begin return hits; end function;
  end protected body;

  function to_bv4 (n : natural) return bit_vector is
    variable r : bit_vector(3 downto 0);
    variable k : natural := n;
  begin
    for i in 0 to 3 loop
      if k mod 2 = 1 then r(i) := '1'; else r(i) := '0'; end if;
      k := k / 2;
    end loop;
    return r;
  end function;

  function to_nat (b : bit_vector(3 downto 0)) return natural is
    variable r : natural := 0;
  begin
    for i in 3 downto 0 loop
      r := r * 2;
      if b(i) = '1' then r := r + 1; end if;
    end loop;
    return r;
  end function;
begin
  process (clk) is
    variable v : t_outer;
  begin
    if clk'event and clk = '1' then
      if e = '1' then v.inc; end if;
      if f = '1' then v.addb(to_nat(d)); end if;
      q <= to_bv4(v.get);
      h <= to_bv4(v.get_hits);
    end if;
  end process;
end architecture;
