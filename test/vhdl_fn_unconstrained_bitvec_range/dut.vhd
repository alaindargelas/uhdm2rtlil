-- A loop over 'range of an UNCONSTRAINED bit_vector formal (#2213): the
-- range was unknown and the loop did not run.
entity vhdl_fn_unconstrained_bitvec_range is
  port (s    : in  bit_vector(3 downto 0);
        f    : in  bit;
        any1 : out boolean;      -- some bit of s equals f
        cnt  : out integer range 0 to 4);   -- how many bits equal f
end entity;
architecture test of vhdl_fn_unconstrained_bitvec_range is
  function any_rng(str : bit_vector; find : bit) return boolean is
    variable r : boolean := false;
  begin
    for i in str'range loop
      if str(i) = find then r := true; end if;
    end loop;
    return r;
  end function;
  function count(str : bit_vector; find : bit) return natural is
    variable c : natural := 0;
  begin
    for i in str'low to str'high loop
      if str(i) = find then c := c + 1; end if;
    end loop;
    return c;
  end function;
begin
  any1 <= any_rng(s, f);
  cnt <= count(s, f);
end architecture;
