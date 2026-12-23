-- Run-once processes (they read no signal, so they run once, #2383):
--   * a `case` with value, `|` and range choices inside a 1000-iteration
--     loop (GhdlVests tc1507): the interpreter did not run a case, and the
--     combinational fallback unrolled the loop symbolically (8 GB);
--   * element writes `q(1) := 1` to an array variable (GhdlVests tc1069):
--     the fallback scanned them before promoting the process variables and
--     failed on "Could not find wire 'q'".
-- c1 and c2 hold and c3 does not, so y = a.
entity vhdl_run_once_case_elem is
  port (a : in bit_vector(3 downto 0);
        y : out bit_vector(3 downto 0));
end;

architecture rtl of vhdl_run_once_case_elem is
  type iv is array (natural range <>) of integer range 0 to 15;
  signal c1, c2, c3 : boolean;
begin
  p1: process (all)
    variable s1, s2, s3, s4 : integer := 0;
  begin
    for i in 1 to 1000 loop
      case i is
        when 1 =>                       s1 := s1 + 1;
        when 2 | 3 =>                   s2 := s2 + 1;
        when 4 to 100 | 200 to 201 =>   s3 := s3 + 1;
        when others =>                  s4 := s4 + 1;
      end case;
    end loop;
    c1 <= s1 = 1 and s2 = 2 and s3 = 99 and s4 = 898;
  end process;

  p2: process (all)
    variable q : iv(1 to 4) := (others => 0);
  begin
    q(1) := 3;
    q(2) := 5;
    c2 <= q(1 to 2) = (3, 5) and q(3) = 0;
    c3 <= q(1 to 2) = (5, 3);           -- false
  end process;

  y <= a when c1 and c2 and not c3 else not a;
end;
