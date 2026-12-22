-- T'val(expr) of an enumeration type inside a function folded at compile
-- time (#2319): f(0).d and g(0) folded to a wrong value, silently.  Every
-- check is TRUE under nvc 1.23.1.
package vhdl_feval_enum_val_p is
  type day_t is (sun, mon, tue, wed, thu, fri, sat);
  type rec_t is record n : integer; d : day_t; end record;
  function f (k : integer) return rec_t;
  function g (k : integer) return day_t;
end;
package body vhdl_feval_enum_val_p is
  function f (k : integer) return rec_t is
    variable r : rec_t;
  begin
    r.n := k;
    r.d := day_t'val((k + 4) mod 7);
    return r;
  end;
  function g (k : integer) return day_t is
  begin
    return day_t'val((k + 4) mod 7);
  end;
end;
use work.vhdl_feval_enum_val_p.all;
entity vhdl_feval_enum_val is port (c1, c2, c3, c4, c5 : out boolean); end;
architecture a of vhdl_feval_enum_val is
  constant R : rec_t := f(0);
  constant K : integer := 0;
begin
  c1 <= R.n = 0;
  c2 <= R.d = thu;
  c3 <= g(0) = thu and g(5) = tue;
  c4 <= day_t'val(4) = thu;
  c5 <= day_t'val((K + 4) mod 7) = thu;
end;
