-- One element layout for VHDL array VALUES (#2286): every value -- a call's
-- result, folded at compile time or inlined, an aggregate, a constant --
-- keeps its LEFT element at the low end, and only an assignment into a
-- DESCENDING target (which keeps its lowest index there) reorders it.
--   * an aggregate returned from a function with a CONSTRAINED array
--     return type was laid out first-at-MSB, reversed for an ascending type;
--   * an inlined function returning a descending local, and any call
--     assigned to a descending signal, landed reversed;
--   * a function-local array CONSTANT concatenated whole (`x & two`) read
--     reversed when inlined, and folded to X when folded (its aggregate,
--     `(0 => -x)` included, was not modelled by the evaluator);
--   * `constant C : ia3 := f3;` with f3 returning `(1, 2, 3)` read C(0) = 3;
--   * a returned descending FORMAL (`idf(x : id3) return id3 is return x`)
--     holds its actual as an object does, lowest index first, and a constant
--     actual (`idf(CD)`) has to be put in that layout.
-- Each output reads element i of its signal counting from the LEFT (plus b
-- for a folded value, so every output bit depends on an input).
entity vhdl_array_value_single_layout is
  port ( a : in integer range -1000 to 1000;
         i : in natural range 0 to 2;
         b : in integer range -1000 to 1000;
         o_fa, o_fd, o_ia, o_id, o_xa, o_ca, o_cd, o_la, o_ld, o_lp, o_kd, o_hd, o_c,
         o_if, o_ic, o_ir :
           out integer range -1100 to 1100 );
end entity;
architecture test of vhdl_array_value_single_layout is
    subtype ia3 is integer_vector(0 to 2);
    subtype id3 is integer_vector(2 downto 0);
    function fa (x : integer) return ia3 is begin return (x, x + 1, x + 2); end function;
    function fd (x : integer) return id3 is begin return (x, x + 1, x + 2); end function;
    function fdn (x : integer) return integer_vector is
        variable r : integer_vector(2 downto 0);
        variable c : integer := x;
    begin
        for k in r'range loop
            r(k) := c; c := c + 1;
        end loop;
        return r;
    end function;
    function pa (x : integer) return integer_vector is
        constant two : integer_vector(0 to 1) := (x + 1, x + 2);
    begin
        return x & two;
    end function;
    function pd (x : integer) return integer_vector is
        constant two : integer_vector(1 downto 0) := (x + 1, x + 2);
    begin
        return x & two;
    end function;
    function p1 (x : integer) return integer_vector is
        constant one : integer_vector(0 to 0) := (0 => -x);
    begin
        return x & one & (x + 5);
    end function;
    function q (x : integer) return integer_vector is
    begin
        return x & integer_vector'(0 => -x) & (x + 1);
    end function;
    function f3 return ia3 is begin return (1, 2, 3); end function;
    function idf (x : id3) return id3 is begin return x; end function;
    constant CD : id3 := (7, 8, 9);
    constant C : ia3 := f3;
    signal sfa, sia, sxa, sca, sqa, slp : ia3 := (others => 0);
    signal sfd, sid, scd, sqd, skd, shd, sif, sic : id3 := (others => 0);
    signal sir : ia3 := (others => 0);
begin
    sfa <= fa(10);  sfd <= fd(10);       -- folded, constrained returns
    sia <= fa(a);   sid <= fd(a);        -- inlined, constrained returns
    sxa <= fd(a);                        -- descending value, ascending target
    sca <= fdn(a);  scd <= fdn(10);      -- a returned descending local
    sqa <= pa(a);   sqd <= pd(10);       -- local array constants concatenated
    slp <= p1(10);                       -- a single-choice named constant
    skd <= q(a);    shd <= q(10);        -- concatenations into descending targets
    o_fa <= sfa(i) + b; o_fd <= sfd(2 - i) + b;
    o_ia <= sia(i); o_id <= sid(2 - i);
    o_xa <= sxa(i);
    o_ca <= sca(i); o_cd <= scd(2 - i) + b;
    o_la <= sqa(i); o_ld <= sqd(2 - i) + b;
    o_lp <= slp(i) + b;
    o_kd <= skd(2 - i); o_hd <= shd(2 - i) + b;
    o_c <= C(i) + b;
    sif <= idf(sid);  sic <= idf(CD);    -- a descending FORMAL returned, inlined and folded
    sir <= idf(sid);                     -- ...into an ascending target
    o_if <= sif(2 - i); o_ic <= sic(2 - i) + b; o_ir <= sir(i);
end architecture;
