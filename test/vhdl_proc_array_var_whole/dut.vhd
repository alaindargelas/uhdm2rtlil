-- A process array variable used WHOLE (#2273).
entity vhdl_proc_array_var_whole is
  port ( clk : in bit; s : in bit;
         i : in integer range 0 to 3;
         d : in integer range 0 to 7;
         o : out bit_vector(1 to 6);
         o2 : out integer range 0 to 7;
         o3 : out integer range 0 to 7 );
end entity;
architecture test of vhdl_proc_array_var_whole is
  type t_abc is (xa, xb, xc);
  type t_abc_vec is array (natural range <>) of t_abc;
  type t_int_vec is array (natural range <>) of integer range 0 to 7;
  signal q : t_abc_vec(1 to 3);
  signal r : t_int_vec(0 to 3);
  function enc(x : t_abc) return bit_vector is
  begin
    case x is
      when xa => return "01";
      when xb => return "10";
      when xc => return "11";
    end case;
  end function;
begin
  -- the issue: an array of an enumeration, assigned and read whole
  process (clk)
    variable t : t_abc_vec(1 to 3);
  begin
    if clk'event and clk = '1' then
      if s = '1' then t := (xb, xc, xa); else t := (xa, xb, xc); end if;
      q <= t;
    end if;
  end process;
  o <= enc(q(1)) & enc(q(2)) & enc(q(3));
  -- also written by a dynamic index, and read by one and whole: state
  -- kept across clocks
  process (clk)
    variable m : t_int_vec(0 to 3) := (others => 0);
  begin
    if clk'event and clk = '1' then
      if s = '1' then m := (1, 2, 3, 4); end if;
      m(i) := d;
      o3 <= m(3 - i);
      r <= m;
    end if;
  end process;
  o2 <= r(i);
end architecture;
