-- Comparisons of STATIC std_ulogic values, folded exactly from the
-- characters: read_uhdm keeps one bit ('U', 'X', 'W', '-' as x, 'Z' as z,
-- 'L' and 'H' as 0 and 1), and these came out wrong on main (and_table('U',
-- 'U') = 'X' was TRUE).  nvc 1.23.1: every check is TRUE.
library ieee; use ieee.std_logic_1164.all;
package sc_pkg is
  type stdlogic_table is array (std_ulogic, std_ulogic) of std_ulogic;
  constant and_table : stdlogic_table := (
    ( 'U', 'U', '0', 'U', 'U', 'U', '0', 'U', 'U' ),
    ( 'U', 'X', '0', 'X', 'X', 'X', '0', 'X', 'X' ),
    ( '0', '0', '0', '0', '0', '0', '0', '0', '0' ),
    ( 'U', 'X', '0', '1', 'X', 'X', '0', '1', 'X' ),
    ( 'U', 'X', '0', 'X', 'X', 'X', '0', 'X', 'X' ),
    ( 'U', 'X', '0', 'X', 'X', 'X', '0', 'X', 'X' ),
    ( '0', '0', '0', '0', '0', '0', '0', '0', '0' ),
    ( 'U', 'X', '0', '1', 'X', 'X', '0', '1', 'X' ),
    ( 'U', 'X', '0', 'X', 'X', 'X', '0', 'X', 'X' ));
  constant cu : std_ulogic := 'U';
  constant cv : std_ulogic_vector(1 downto 0) := "LH";
  constant cw : std_ulogic_vector(1 downto 0) := "1H";
end package;
library ieee; use ieee.std_logic_1164.all; use work.sc_pkg.all;
entity vhdl_std_ulogic_static_compare is
  port (a : in std_ulogic;
        check_1, check_2, check_3, check_4, check_5, check_6, check_7, check_8, check_9 : out boolean);
end;
architecture rtl of vhdl_std_ulogic_static_compare is
begin
  check_1 <= and_table('U', 'U') = 'U';
  check_2 <= not (and_table('U', 'U') = 'X');
  check_3 <= and_table('L', '1') /= 'L';
  check_4 <= not (and_table('H', '1') = 'H');
  check_5 <= cu /= 'X';
  check_6 <= cv /= "01";
  check_7 <= ?? (cw ?= "11");
  check_8 <= ?? (a ?= '-');
  process (a) begin
    case a is
      when '0' | 'L' => check_9 <= a = '0';
      when others => check_9 <= a /= '0';
    end case;
  end process;
end;
