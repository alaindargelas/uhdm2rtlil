-- Constants of an UNCONSTRAINED array type declared in a process, and a loop
-- exit taken from a case arm (#2166, GhdlVests ch_04_fg_04_03):
--   * `array (positive range <>)` takes its bounds from the aggregate, so
--     tab(1) is the first element (it read tab(2));
--   * an element that is itself an aggregate with `others` keeps its own
--     element order (it read reversed, or all `others`);
--   * `exit` in a case arm leaves the loop (it did nothing).
entity vhdl_const_array_unconstrained is
  port (
    sel   : in  bit_vector(1 downto 0);   -- "00" and "01" pick 1
    m     : in  bit_vector(3 downto 0);
    q     : out bit_vector(1 downto 0);
    s     : out bit_vector(3 downto 0);
    n_out : out integer range 0 to 7
  );
end entity;

architecture rtl of vhdl_const_array_unconstrained is
  type sym is (a, t, d, other);
  type sym_str is array (1 to 4) of sym;
  function enc(x : sym) return bit_vector is
  begin
    case x is
      when a => return "00";
      when t => return "01";
      when d => return "10";
      when other => return "11";
    end case;
  end function;
begin
  process (all) is
    type sample_array is array (positive range <>) of sym_str;
    constant tab : sample_array :=
      ( 1 => (a, t, d, others => other),
        2 => (t, others => other),
        3 => (d, d, others => a) );
    type nib_array is array (positive range <>) of bit_vector(3 downto 0);
    constant nib : nib_array := (1 => x"3", 2 => x"5", 3 => x"9");
    variable c   : sym_str;
    variable acc : bit_vector(3 downto 0);
    variable n   : integer range 0 to 7;
    variable idx : integer range 1 to 3;
  begin
    case sel is
      when "10" => idx := 2;
      when "11" => idx := 3;
      when others => idx := 1;
    end case;
    c := tab(idx);
    q <= enc(c(2));
    acc := nib(idx);
    for i in nib'range loop
      if m(i) = '1' then
        acc := acc xor nib(i);
      end if;
    end loop;
    s <= acc;
    n := 0;
    for r in 0 to 1 loop
      for k in 0 to 1 loop
        case m(r * 2 + k) is
          when '1' => exit;
          when others => null;
        end case;
        n := n + 1;
      end loop;
      n := n + 1;
    end loop;
    n_out <= n;
  end process;
end architecture;
