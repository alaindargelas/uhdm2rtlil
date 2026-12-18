-- #2225: `case` on a bit select of a subprogram formal (`case sv(j) is`).
entity vhdl_case_formal_bit_select is
  port (sel : in  bit_vector(3 downto 0);
        n   : out natural range 0 to 4;
        w   : out natural range 0 to 6);
end entity;

architecture a of vhdl_case_formal_bit_select is
  -- Concurrent procedure call: count the ones.
  procedure count_ones (sv : bit_vector(3 downto 0); signal o : out natural) is
    variable cnt : natural;
  begin
    cnt := 0;
    for j in 0 to 3 loop
      case sv(j) is
        when '1' => cnt := cnt + 1;
        when others => null;
      end case;
    end loop;
    o <= cnt;
  end count_ones;

  -- Function: sum of the positions of the ZERO bits, from a process.
  function zero_weight (v : bit_vector(3 downto 0)) return natural is
    variable s : natural := 0;
  begin
    for j in 0 to 3 loop
      case v(j) is
        when '0' => s := s + j;
        when '1' => null;
      end case;
    end loop;
    return s;
  end function;
begin
  count_ones(sel, n);

  process (sel) is
  begin
    w <= zero_weight(sel);
  end process;
end architecture;
