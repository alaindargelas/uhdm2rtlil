-- An unconstrained vector formal takes its ACTUAL's index range in a
-- compile-time fold (#2360): a string literal (`rev("1101")`) or a
-- positional aggregate is `0 to n-1` (the index subtype, natural, from
-- 0, ascending), and an ascending constant keeps its range.  Taken as
-- `n-1 downto 0`, `p(i)` read the literal's characters reversed.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_func_literal_actual_range is
  port (x : in std_logic_vector(3 downto 0);
        y_lit, y_agg, y_asc, y_desc : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of vhdl_func_literal_actual_range is
  function rev (p : std_logic_vector) return std_logic_vector is
    variable r : std_logic_vector(p'length - 1 downto 0);
  begin
    for i in p'length - 1 downto 0 loop
      r(p'length - 1 - i) := p(i);
    end loop;
    return r;
  end function;
  constant CA : std_logic_vector(0 to 3) := "1100";
  constant CD : std_logic_vector(3 downto 0) := "1100";
  constant K_LIT  : std_logic_vector(3 downto 0) := rev("1101");
  constant K_AGG  : std_logic_vector(3 downto 0) := rev(('1', '0', '0', '0'));
  constant K_ASC  : std_logic_vector(3 downto 0) := rev(CA);
  constant K_DESC : std_logic_vector(3 downto 0) := rev(CD);
begin
  y_lit  <= K_LIT xor x;
  y_agg  <= K_AGG xor x;
  y_asc  <= K_ASC xor x;
  y_desc <= K_DESC xor x;
end architecture;
