-- A table indexed by std_ulogic (`array (std_ulogic, std_ulogic)`, as
-- std_logic_1164 declares and_table) is selected by the POSITION of a literal
-- index: '0' is the third row, not row 0.  Read as the one-bit value, every
-- entry came from the wrong row.  Only entries that are 0 or 1 are compared.
library ieee; use ieee.std_logic_1164.all;
package tbl_pkg is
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
end package;
library ieee; use ieee.std_logic_1164.all; use work.tbl_pkg.all;
entity vhdl_std_ulogic_table_index is port (check_1, check_2, check_3, check_4 : out boolean); end;
architecture a of vhdl_std_ulogic_table_index is
begin
  check_1 <= and_table('0', '1') = '0';
  check_2 <= and_table('1', '1') = '1';
  check_3 <= and_table('1', '0') = '0';
  check_4 <= and_table('0', '0') = '0';
end;
