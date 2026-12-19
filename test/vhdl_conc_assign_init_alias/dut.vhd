-- Signals with different initial values assigned concurrently from one
-- net (#2267).
entity vhdl_conc_assign_init_alias is
  port ( clk : in bit;
         a : in integer range -100 to 100;
         b : in bit;
         n : in integer range 0 to 7;
         c1, c2 : out boolean;
         q : out bit;
         q2 : out integer range 0 to 7 );
end entity;
architecture test of vhdl_conc_assign_init_alias is
  -- the issue: both elements are a
  signal s2 : integer_vector(1 to 2) := (0, 1);
  -- two scalars on one input
  signal s3 : bit := '0';
  signal s4 : bit := '1';
  -- a register keeps its initial value, and so does the signal assigned
  -- from it with the same one
  signal r : bit := '1';
  signal t : bit := '1';
  -- a register array keeps its initial value; the one of the array
  -- assigned from it is not observable
  signal r2 : integer_vector(1 to 2) := (1, 2);
  signal t2 : integer_vector(1 to 2) := (5, 6);
begin
  s2 <= (others => a);
  c1 <= s2(1) = a and s2(2) = a;
  s3 <= b;
  s4 <= b;
  c2 <= s3 = b and s4 = b;
  process (clk) begin
    if clk'event and clk = '1' then r <= b; r2 <= (n, n); end if;
  end process;
  t <= r;
  q <= t;
  t2 <= r2;
  q2 <= t2(1);
end architecture;
