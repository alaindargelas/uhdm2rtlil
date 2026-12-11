-- A function writes a SLICE of a record field of its local, with variable
-- bounds a constant apart (`ret.b(id+7 downto id)`, GHDL issue2713's
-- register-bank `fillin`), and with constant bounds.  Both writes were
-- dropped without a warning: the field kept the value copied from `r`.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_func_record_slice_write is
  port (clk : in  std_ulogic;
        we  : in  std_ulogic;
        d   : in  std_logic_vector(15 downto 0);
        q   : out std_logic_vector(15 downto 0);
        qc  : out std_logic_vector(15 downto 0));
end;

architecture rtl of vhdl_func_record_slice_write is
  type rec is record
    a : std_logic_vector(15 downto 0);
    b : std_logic_vector(15 downto 0);
  end record;

  function fill (r : rec; d : std_logic_vector(15 downto 0);
                 w : std_ulogic; byte : natural) return rec is
    variable ret : rec;
    variable id  : natural;
  begin
    ret := r;
    if w = '1' then
      id := byte * 8;
      ret.b(id+7 downto id) := d(id+7 downto id);
    end if;
    return ret;
  end;

  function hi (r : rec; d : std_logic_vector(15 downto 0)) return rec is
    variable ret : rec;
  begin
    ret := r;
    ret.a(15 downto 8) := d(7 downto 0);
    return ret;
  end;

  signal hv : rec;
begin
  process (clk)
    variable v : rec;
  begin
    if rising_edge(clk) then
      for i in 0 to 1 loop
        v := fill(v, d, we, i);
      end loop;
      q <= v.b;
    end if;
  end process;

  hv <= hi((a => d, b => d), not d);
  qc <= hv.a;
end;
