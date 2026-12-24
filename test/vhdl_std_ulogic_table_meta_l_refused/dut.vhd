-- and_table('L', '1') is '0', so check_1 is FALSE in VHDL; 'L' read as 0
-- made it TRUE.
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
entity vhdl_std_ulogic_table_meta_l_refused is port (check_1 : out boolean); end;
architecture a of vhdl_std_ulogic_table_meta_l_refused is
begin
  check_1 <= and_table('L', '1') = 'L';
end;
