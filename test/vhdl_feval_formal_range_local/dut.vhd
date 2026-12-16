-- A RAM initialised by a function that calls numeric_std's resize in a
-- loop.  resize's local `result : UNSIGNED(new_size - 1 downto 0)` was
-- measured against the MODULE, where the formal new_size is unknown: each
-- of the compile-time calls fabricated a `new_size` wire and a $sub cell
-- in the module (GhdlGna issue715, 16384 calls, out of memory).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_feval_formal_range_local is
  generic (start : integer := 0);
  port (clk : in std_logic;
        we  : in std_logic;
        wa  : in std_logic_vector(3 downto 0);
        wd  : in std_logic_vector(7 downto 0);
        ra  : in std_logic_vector(3 downto 0);
        rd  : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of vhdl_feval_formal_range_local is
  type ram_t is array (0 to 15) of std_logic_vector(7 downto 0);
  impure function init return ram_t is
    variable b : std_logic_vector(31 downto 0);
    variable m : ram_t := (others => (others => '1'));
  begin
    for i in start to 13 loop
      exit when i = 99;
      b := std_logic_vector(to_unsigned(3 * i + 1, 32));
      m(i) := std_logic_vector(resize(unsigned(b), 8));
    end loop;
    return m;
  end function;
  -- init's result, folded INSIDE another folded body: element 1 must be
  -- word 1 of the evaluator's own layout, not of the reader's.
  impure function init2 return ram_t is
    variable t : ram_t := init;
  begin
    t(1) := x"AA";
    return t;
  end function;
  signal ram : ram_t := init2;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        ram(to_integer(unsigned(wa))) <= wd;
      end if;
      rd <= ram(to_integer(unsigned(ra)));
    end if;
  end process;
end architecture;
