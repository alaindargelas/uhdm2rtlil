-- A constant ROM computed by an elaboration-time function that calls
-- numeric_std's shift and rotate functions (#2148).  The compile-time
-- evaluator inlined their bodies (XSLL / XROL on a normalised alias) and
-- folded every one of them to 0, so each lane read v alone or zero.  The
-- SIGNED overloads (shift_right, resize) are bound to UNRESOLVED_SIGNED
-- formals, which the evaluator took for unsigned.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_feval_shift_rotate_rom is
  port (addr : in unsigned(2 downto 0);
        q    : out std_logic_vector(43 downto 0));
end entity;
architecture rtl of vhdl_feval_shift_rotate_rom is
  type rom_t is array (0 to 7) of std_logic_vector(43 downto 0);
  function make_rom return rom_t is
    variable r : rom_t;
    variable v : unsigned(7 downto 0);
  begin
    for i in rom_t'range loop
      v := to_unsigned(i * 37 + 139, 8);
      r(i) := std_logic_vector(v xor rotate_left(v, 3))
            & std_logic_vector(rotate_right(v, i + 1))
            & std_logic_vector(shift_left(v, i mod 5))
            & std_logic_vector(shift_right(signed(v), i mod 4 + 1))
            & std_logic_vector(resize(signed(v), 12));
    end loop;
    return r;
  end function;
  constant ROM : rom_t := make_rom;
begin
  q <= ROM(to_integer(addr));
end architecture;
