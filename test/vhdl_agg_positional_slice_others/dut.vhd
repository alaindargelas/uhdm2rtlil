-- A VHDL-2008 aggregate whose POSITIONAL element is a vector -- a signal,
-- or a call returning one -- beside an `others` choice: the element fills
-- as many positions as it has bits, its left bit first (#2434).  Cut to
-- one element it kept only s7(0): (s7, others => '0') read
-- {s7(0), 31 zeros} where nvc gives s7 & 25 zeros.
entity vhdl_agg_positional_slice_others is
  port (s7 : in bit_vector(6 downto 0); a4 : in bit_vector(0 to 3);
        b, c : in bit;
        d : out bit_vector(15 downto 0); e : out bit_vector(0 to 9);
        f : out bit_vector(11 downto 0));
end entity;
architecture rtl of vhdl_agg_positional_slice_others is
  function inv(x : bit_vector) return bit_vector is
  begin
    return not x;
  end function;
begin
  process (all)
    variable v : bit_vector(15 downto 0);
  begin
    v := (s7, others => b);
    d <= v;
    e <= (c, a4, others => b);
    f <= (inv(a4), c, others => b);
  end process;
end architecture;
