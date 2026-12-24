-- and_table('U', 'U') is 'U', so check_1 is FALSE in VHDL.  In read_uhdm's
-- 1-bit std_ulogic 'U' and 'X' are both x: the comparison folded TRUE.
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
entity vhdl_std_ulogic_table_meta_u_refused is port (check_1 : out boolean); end;
architecture a of vhdl_std_ulogic_table_meta_u_refused is
begin
  check_1 <= and_table('U', 'U') = 'X';
end;
