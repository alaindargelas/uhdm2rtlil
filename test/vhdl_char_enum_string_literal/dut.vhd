-- A string literal of an array of a CHARACTER enumeration is the aggregate
-- of the characters' enumeration literals (#2215).
entity vhdl_char_enum_string_literal is
  port ( clk : in bit; s : in bit := '0';
         o_v, o_w, o_d, o_q : out bit_vector(1 to 6);
         c1, c2, c3, c4, c5, c6 : out boolean );
end entity;
architecture test of vhdl_char_enum_string_literal is
  type t_abc is ('a', 'b', 'c');
  type t_abc_vec is array (natural range <>) of t_abc;
  constant f : t_abc_vec(1 to 3) := "abc";
  signal v, w, q : t_abc_vec(1 to 3);
  signal d : t_abc_vec(3 downto 1);
  function enc(x : t_abc) return bit_vector is
  begin
    case x is
      when 'a' => return "01";
      when 'b' => return "10";
      when 'c' => return "11";
    end case;
  end function;
begin
  v <= "abc";
  w <= "abc" when s = '1' else "cab";
  d <= "abc";
  process (clk)
  begin
    if clk'event and clk = '1' then
      if s = '1' then q <= "bca"; else q <= f; end if;
    end if;
  end process;
  o_v <= enc(v(1)) & enc(v(2)) & enc(v(3));
  o_w <= enc(w(1)) & enc(w(2)) & enc(w(3));
  o_d <= enc(d(1)) & enc(d(2)) & enc(d(3));
  o_q <= enc(q(1)) & enc(q(2)) & enc(q(3));
  c1 <= v = "abc";
  c2 <= (w = "abc") = (s = '1');
  c3 <= d /= "abc";
  c4 <= w /= "cab" or s = '0';
  c5 <= v = f;
  c6 <= d = "abc";
end architecture;
