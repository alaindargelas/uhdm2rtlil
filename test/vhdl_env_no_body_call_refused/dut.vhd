-- A call of std.env's gmtime, a subprogram with no body: its value is the
-- simulator's clock at run time.  Main read it as an empty value, so year
-- came out 0 and check_1 FALSE, silently (#2323).  Refused by name.
use std.env.all;
entity vhdl_env_no_body_call_refused is
  port (clk : in bit; year : out integer; check_1 : out boolean);
end entity;
architecture rtl of vhdl_env_no_body_call_refused is
begin
  process (clk)
    variable t : time_record;
  begin
    if clk'event and clk = '1' then
      t := gmtime;
      year <= t.year;
      check_1 <= t.year >= 2024;
    end if;
  end process;
end architecture;
