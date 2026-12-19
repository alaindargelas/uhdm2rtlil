-- Element ORDER of VHDL array values (#2275, #2277): an array value keeps
-- its LEFT element at the low end; a folded constant and a compile-time
-- function result keep it at the high end and must be converted where they
-- are used as values.
--   * `c1 = (0, 1)` with c1 a constant compared the aggregate in the wrong
--     order (#2275);
--   * a compile-time call of a function returning an ASCENDING array, used
--     as a value (`suc <= fup(10)`), and a function returning a DESCENDING
--     local (`sd <= fdn(a)`) handed their elements over reversed (#2277);
--   * a signal initialised from such a call is read element by element.
entity vhdl_array_value_layout is
    port ( a : in integer range -1000 to 1000;
           i : in natural range 0 to 3;
           b : in natural range 0 to 1000;
           eq_o : out bit_vector(0 to 3);
           sd_o, sup_o : out integer range -1000 to 1003;
           suc_o : out integer range 0 to 1013;
           si_o : out integer range 0 to 1023 );
end entity;
architecture test of vhdl_array_value_layout is
    subtype up_t is integer_vector(1 to 4);
    function fup (base : integer) return up_t is
        variable result : up_t;
        variable counter : integer := base;
    begin
        for k in result'range loop
            result(k) := counter; counter := counter + 1;
        end loop;
        return result;
    end function;
    function fdn (base : integer) return integer_vector is
        variable result : integer_vector(3 downto 0);
        variable counter : integer := base;
    begin
        for k in result'range loop
            result(k) := counter; counter := counter + 1;
        end loop;
        return result;
    end function;
    signal sd : integer_vector(3 downto 0) := (others => 0);
    signal suc, sup : up_t := (others => 0);
    signal si : up_t := fup(20);
begin
    sd <= fdn(a); suc <= fup(10); sup <= fup(a);
    sd_o <= sd(3 - i);      -- a, a+1, a+2, a+3
    suc_o <= suc(i + 1) + b; -- 10..13 (+ b)
    sup_o <= sup(i + 1);     -- a..a+3
    si_o <= si(i + 1) + b;   -- 20..23 (+ b)
    p: process (a) is
        constant c1 : integer_vector(4 to 5) := (0, 1);
        constant c3 : integer_vector(1 downto 0) := (1, 0);
    begin
        eq_o(0) <= '1' when c1 = (0, 1) and a > 0 else '0';
        eq_o(1) <= '1' when c1 /= (1, 0) and a > 1 else '0';
        eq_o(2) <= '1' when c3 = (1, 0) and a > 2 else '0';
        eq_o(3) <= '1' when c3 /= (0, 1) and a > 3 else '0';
    end process;
end architecture;
