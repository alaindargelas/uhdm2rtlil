-- iw(1) and iw(2) are never written: they hold 20 and 30 for ever.  They
-- were left undriven (#2361, Vhdl2019Cob lrm_inferred_constraints).
entity topiv is
    port ( k : in natural range 0 to 15;
           s1o, s2o : out natural;
           check_1, check_2, check_3 : out boolean );
end entity;
architecture test of topiv is
    signal s1, s2, s3 : natural;
begin
    process (k) is
        variable iw : integer_vector(0 to 2) := (10, 20, 30);
    begin
        iw(0) := k;
        s1 <= iw(0) + iw(1) + iw(2);
        s2 <= iw(1);
        s3 <= iw(0);
    end process;
    s1o <= s1;
    s2o <= s2;
    check_1 <= s1 = k + 50;
    check_2 <= s2 = 20;
    check_3 <= s3 = k;
end architecture;
