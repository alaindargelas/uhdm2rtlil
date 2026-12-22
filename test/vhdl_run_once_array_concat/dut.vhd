-- #2383: a run-once process (it reads no signal) whose value the integer
-- interpreter cannot compute -- a concatenation of a slice of an array of
-- bit_vector with an element -- is lowered as a combinational process
-- that starts from the variables' initial values.  It was refused.
entity vhdl_run_once_array_concat is
  port (a : in bit_vector(3 downto 0);
        y : out bit_vector(3 downto 0));
end;

architecture rtl of vhdl_run_once_array_concat is
  signal c1, c2, c3, c4 : boolean;
begin
  process (all)
    type bva is array (natural range <>) of bit_vector;
    variable v : bva(0 to 3)(7 downto 0) := (others => (others => '0'));
    variable w : bva(0 to 3)(7 downto 0) := (x"11", x"22", x"33", x"44");
  begin
    v := v(1 to 3) & bit_vector'(x"FF");
    w := w(1 to 3) & w(0);
    c1 <= v(0) = x"00" and v(2) = x"00";
    c2 <= v(3) = x"FF";
    c3 <= w(0) = x"22" and w(3) = x"11";
    c4 <= v(3) = x"00";                 -- false
  end process;

  -- c1, c2, c3 hold and c4 does not, so y = a.
  y <= a when c1 and c2 and c3 and not c4 else not a;
end;
