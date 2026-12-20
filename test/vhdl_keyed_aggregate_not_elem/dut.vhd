-- A `not` as the value of a range choice in an aggregate (`(2 downto 0 =>
-- not x)`, #2364) was computed at the width of the WHOLE pattern:
-- ~{2'h0, x} instead of {~x, ~x, ~x}.  A bit_vector target was not keyed
-- like a std_logic_vector one, and an array target's own type was not
-- consulted.  Also an array of bit_vector, a process variable, and an
-- `others` choice.
entity vhdl_keyed_aggregate_not_elem is
  port ( x : in bit; y : in bit_vector(1 downto 0);
         t : out bit_vector(2 downto 0);
         w0, w1, w2 : out bit_vector(1 downto 0);
         v : out bit_vector(3 downto 0);
         o : out bit_vector(3 downto 0) );
end entity;
architecture a of vhdl_keyed_aggregate_not_elem is
  type bv2_arr is array (natural range <>) of bit_vector(1 downto 0);
  signal w : bv2_arr(0 to 2);
begin
  t <= (2 downto 0 => not x);
  w <= (0 to 2 => not y);
  w0 <= w(0); w1 <= w(1); w2 <= w(2);
  process (x)
    variable pv : bit_vector(3 downto 0);
  begin
    pv := (3 downto 1 => not x, 0 => x);
    v <= pv;
  end process;
  o <= (3 => x, others => not x);
end architecture;
