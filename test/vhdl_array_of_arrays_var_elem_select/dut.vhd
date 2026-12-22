-- v(i)(j) reads and writes element j of row i of a process VARIABLE whose
-- element is an integer array, constant or dynamic indices, each read at
-- the variable's in-flight value (GHDL VESTs tc341 / tc1409).  `s(2) = (3,
-- 4)` compares a ROW with an aggregate laid out as the row is (#2320).
entity t2320v is
  port ( a : in integer range -100 to 100; i : in integer range 1 to 4; j : in integer range 1 to 3;
         o1, o2, o3 : out integer;
         check_1, check_2 : out boolean );
end entity;
architecture test of t2320v is
    type MemBlockType is array (integer range <>) of integer_vector;
    type int_vec2 is array (natural range <>) of integer_vector;
    signal s : int_vec2(1 to 3)(1 to 2) := ( (1, 2), (3, 4), (5, 6) );
begin
    process (all)
      variable v : MemBlockType(6 downto 3)(1 to 3);
    begin
      for r in 3 to 6 loop
        for c in 1 to 3 loop
          v(r)(c) := r * 10 + c;
        end loop;
      end loop;
      o1 <= v(i + 2)(j);
      v(5)(3) := a;
      o2 <= v(5)(3);
      v(i + 2)(1) := -5;
      o3 <= v(i + 2)(j);
    end process;
    check_1 <= s(2) = (3, 4);
    check_2 <= s(3) /= (6, 5);
end architecture;
