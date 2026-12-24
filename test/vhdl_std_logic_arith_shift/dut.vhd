library ieee; use ieee.std_logic_1164.all; use ieee.std_logic_arith.all;
entity vhdl_std_logic_arith_shift is port (x, n : in std_logic_vector(3 downto 0);
  u_shl, u_shr : out unsigned(3 downto 0); s_shl, s_shr : out signed(3 downto 0);
  v_shl, v_shr : out unsigned(3 downto 0)); end;
architecture rtl of vhdl_std_logic_arith_shift is begin
  process (all)
    variable v0, cnt : unsigned(3 downto 0);
  begin
    u_shl <= shl(unsigned(x), unsigned(n));
    u_shr <= shr(unsigned(x), unsigned(n));
    s_shl <= shl(signed(x), unsigned(n));
    s_shr <= shr(signed(x), unsigned(n));
    v0 := unsigned(x); cnt := unsigned(n);
    v_shl <= shl(v0, cnt);
    v_shr <= shr(v0, cnt);
  end process;
end;
