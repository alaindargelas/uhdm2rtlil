-- #2413: arrays of ONE-BIT elements whose range does not start at 0.
--  * a QUALIFIED keyed aggregate (`CHAR_PART'('a' => p, ...)`, indexed by
--    character or by an enumeration) is laid out like the unqualified one:
--    its left element at the LSB of the ascending array (GhdlVests tc2440);
--  * the declaration initializer of a DESCENDING one-bit array keeps its
--    left element at the MSB, like an assignment does (GhdlVests tc2085).
entity vhdl_onebit_array_agg_layout is
  port (p, q : in bit;
        c1, c2, c3, s1, s2, s3, d4, d1, r0, rm3, m3 : out boolean);
end entity;
architecture a of vhdl_onebit_array_agg_layout is
  type boolean_v is array (integer range <>) of boolean;
begin
  process (all)
    type char_arr is array (character range <>) of bit;
    subtype char_part is char_arr('a' to 'c');
    type sev_arr is array (severity_level range <>) of bit;
    subtype sev_part is sev_arr(warning to failure);
    variable cv : char_part;
    variable sv : sev_part;
    variable lo : boolean_v(4 downto 1) := (false, false, true, true);
    variable ro : boolean_v(1 to 4) := (true, true, false, false);
    variable m  : boolean_v(3 downto 0) := (false, true, true, true);
    variable res : boolean_v(4 downto -3);
  begin
    cv := char_part'('a' => p, 'b' => q, 'c' => p xor q);
    sv := sev_part'(warning => q, error => p, failure => p and q);
    c1 <= cv('a') = '1';
    c2 <= cv('b') = '1';
    c3 <= cv('c') = '1';
    s1 <= sv(warning) = '1';
    s2 <= sv(error) = '1';
    s3 <= sv(failure) = '1';
    res := lo & ro;
    d4  <= res(4) = (p = '1');
    d1  <= res(1) = (p = '1');
    r0  <= res(0) = (q = '1');
    rm3 <= res(-3) = (q = '1');
    m3  <= m(3) = (p = '1');
  end process;
end architecture;
