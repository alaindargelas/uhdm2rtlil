-- A string signal of 2**21 + 1 characters, 16777224 bits: past the 2**24
-- bits read_uhdm builds a netlist object of (#2432; GHDL issue666's
-- 50M-character string took read_uhdm past 21 GB).
entity vhdl_huge_object_refused is
  port (i : in character; o : out character);
end;
architecture rtl of vhdl_huge_object_refused is
  constant n : positive := 2**21 + 1;
  signal s : string(1 to n);
begin
  s(1) <= i;
  o <= s(1);
end;
