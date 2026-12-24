-- s is 'H' when a is '1', and and_table(s, 'X') is then 'X'.  Read as 1,
-- s selected the row of '1'.
library ieee; use ieee.std_logic_1164.all;
package ti_pkg is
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
library ieee; use ieee.std_logic_1164.all; use work.ti_pkg.all;
entity vhdl_std_ulogic_lh_table_index_refused is port (a : in std_ulogic; o : out std_ulogic); end;
architecture rtl of vhdl_std_ulogic_lh_table_index_refused is
  signal s : std_ulogic;
begin
  s <= 'H' when a = '1' else '0';
  o <= and_table(s, '0');
end;
