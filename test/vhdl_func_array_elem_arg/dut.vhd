-- An ARRAY ELEMENT passed to an unconstrained formal, `f(m(0))`, binds the
-- element: `x'length` is the element's 8 bits, not the array's 2 elements
-- (#2521) -- at a constant index, in a clocked process, with the element
-- subtype sized by a generic, and at a signal index.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_func_array_elem_arg is
  generic (WIDTH : integer := 8);
  port (clk  : in  std_logic;
        d    : in  std_logic_vector(7 downto 0);
        sel  : in  std_logic;
        radr : in  std_logic_vector(1 downto 0);
        q, qg, qa, qc : out std_logic_vector(7 downto 0);
        ln   : out integer range 0 to 15);
end entity;
architecture rtl of vhdl_func_array_elem_arg is
  subtype e_t is std_logic_vector(7 downto 0);
  subtype g_t is std_logic_vector(WIDTH - 1 downto 0);
  type m_t is array (1 downto 0) of e_t;
  type n_t is array (1 downto 0) of g_t;
  type mem_t is array (0 to 3) of std_logic_vector(7 downto 0);
  signal m : m_t;
  signal n : n_t;
  signal mem : mem_t;
  function sv_u(x : std_logic_vector) return unsigned is
    variable r : unsigned(x'length - 1 downto 0);
  begin
    r := unsigned(x);
    return r;
  end function;
  function len(x : std_logic_vector) return integer is
  begin
    return x'length;
  end function;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      m(0) <= d;
      m(1) <= std_logic_vector(sv_u(m(0)));
    end if;
  end process;
  q <= m(1) when sel = '1' else m(0);
  n(0) <= not d;
  n(1) <= d;
  qg <= std_logic_vector(sv_u(n(0)));
  mem(0) <= d;
  mem(1) <= not d;
  mem(2) <= d(3 downto 0) & d(7 downto 4);
  mem(3) <= x"A5";
  qa <= std_logic_vector(sv_u(mem(to_integer(resize(sv_u(radr), 2)))));
  qc <= std_logic_vector(sv_u(mem(2)));
  ln <= len(mem(to_integer(unsigned(radr))));
end architecture;
