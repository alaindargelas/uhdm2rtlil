-- A bare `loop` with `exit when` / `next when` and labelled `exit outer` /
-- `next rows` in a process (all) that reads no signal: it runs once
-- (#2489).  Every condition holds (nvc 1.23.1), so y = a.  A loop ending
-- in a plain `exit` in a combinational process runs its body once: z.
entity vhdl_run_once_bare_loop is
  port (a : in  bit_vector(3 downto 0);
        y : out bit_vector(3 downto 0);
        z : out bit);
end entity;

architecture rtl of vhdl_run_once_bare_loop is
  signal c1, c2, c3, c4 : boolean;
begin
  process (all) is
    variable n, m : integer;
  begin
    n := 0;
    loop
      exit when n = 10;
      n := n + 1;
    end loop;
    c1 <= n = 10;
    n := 0; m := 0;
    loop
      n := n + 1;
      next when (n mod 2) = 0;
      m := m + 1;
      exit when m = 10;
    end loop;
    c2 <= n = 19 and m = 10;
    n := 0;
    outer: loop
      for i in 1 to 10 loop
        n := n + 1;
        exit outer when n = 50;
      end loop;
    end loop;
    c3 <= n = 50;
    n := 0; m := 0;
    rows: for i in 1 to 4 loop
      for j in 1 to 4 loop
        next rows when j > i;
        n := n + 1;
      end loop;
      m := m + 1;
    end loop;
    c4 <= n = 10 and m = 1;
  end process;

  process (all) is
  begin
    loop
      z <= a(0) xor a(3);
      exit;
    end loop;
  end process;

  y(0) <= a(0) when c1 else not a(0);
  y(1) <= a(1) when c2 else not a(1);
  y(2) <= a(2) when c3 else not a(2);
  y(3) <= a(3) when c4 else not a(3);
end architecture;
