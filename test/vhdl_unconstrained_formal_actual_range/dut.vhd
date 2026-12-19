-- An unconstrained formal takes its range from its actual (#2196).  A
-- function inlined into a combinational process sized such a formal by its
-- TYPE (one bit / one element), so `x'left` of a slice actual read the
-- wrong bound; a qualified aggregate actual (`t_array'(c, a)`) was laid
-- out element-reversed and its range not taken from its index subtype.
entity vhdl_unconstrained_formal_actual_range is
  port ( a, c : in integer range -100 to 100;
         k : in bit_vector(3 downto 0);
         lft_o, lm_o, len_o, first_o : out integer );
end entity;
architecture test of vhdl_unconstrained_formal_actual_range is
  type t_array is array (natural range <>) of integer;
  function leftmost (x : t_array) return integer is
  begin
    return x(x'left);
  end function;
  function lft (x : bit_vector) return integer is
  begin
    return x'left + x'length;
  end function;
  procedure first (x : bit_vector; variable idx : out integer) is
  begin
    idx := -1;
    for i in x'range loop
      if x(i) = '1' then idx := i; return; end if;
    end loop;
  end procedure;
begin
  process (all) is
    variable f : integer;
  begin
    first(k, f);
    first_o <= f;
    lft_o <= lft(k(2 downto 1)) + a;     -- 2 + 2 + a
    lm_o <= leftmost(t_array'(c, a));   -- c
    len_o <= lft(k) + c;                -- 3 + 4 + c
  end process;
end architecture;
