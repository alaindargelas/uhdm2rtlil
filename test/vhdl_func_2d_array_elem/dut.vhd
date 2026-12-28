-- An inlined VHDL function reads and writes elements of 2-D arrays (#2498):
-- x(i, j) of a 2-D formal, r(i, j) := and r(i)(j) := on a local.
package vhdl_func_2d_array_elem_pkg is
  type m_t is array (1 to 2, 3 downto 2) of bit_vector(3 downto 0);
  type v_t is array (0 to 2) of bit_vector(1 downto 0);
  function sw(x : m_t) return m_t;
  function pick(x : m_t; i : integer) return bit_vector;
  function vb(x : v_t) return v_t;
end package;
package body vhdl_func_2d_array_elem_pkg is
  function sw(x : m_t) return m_t is
    variable r : m_t;
  begin
    r(1, 3) := x(2, 2);
    r(1, 2) := x(2, 3);
    r(2, 3) := not x(1, 2);
    r(2, 2) := x(1, 3);
    return r;
  end function;
  function pick(x : m_t; i : integer) return bit_vector is
  begin
    return x(i, 2) xor x(1, 3);
  end function;
  function vb(x : v_t) return v_t is
    variable r : v_t := x;
  begin
    r(1)(0) := not x(1)(0);
    r(2) := x(0) xor x(2);
    return r;
  end function;
end package body;
use work.vhdl_func_2d_array_elem_pkg.all;
entity vhdl_func_2d_array_elem is
  port (a : in bit_vector(15 downto 0); b : in bit_vector(5 downto 0);
        y : out bit_vector(15 downto 0); z : out bit_vector(3 downto 0); q : out bit_vector(5 downto 0));
end entity;
architecture rtl of vhdl_func_2d_array_elem is
begin
  process (all)
    variable m, n : m_t;
    variable v, u : v_t;
  begin
    m(1, 3) := a(15 downto 12); m(1, 2) := a(11 downto 8);
    m(2, 3) := a(7 downto 4);   m(2, 2) := a(3 downto 0);
    n := sw(m);
    y <= n(1, 3) & n(1, 2) & n(2, 3) & n(2, 2);
    z <= pick(m, 2);
    v(0) := b(5 downto 4); v(1) := b(3 downto 2); v(2) := b(1 downto 0);
    u := vb(v);
    q <= u(0) & u(1) & u(2);
  end process;
end architecture;
