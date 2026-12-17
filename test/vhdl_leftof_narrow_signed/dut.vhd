-- T'leftof / T'pred / T'succ of a NARROW signed integer (#2192): the
-- 11-bit `n - 1` was zero-extended, so `integer'leftof(n) + 1 = n` failed
-- at n = 0.
entity vhdl_leftof_narrow_signed is
  port (n          : in  integer range -1000 to 1000;
        lo, pr, sc : out integer range -1001 to 1001;
        ok         : out boolean);
end entity;
architecture a of vhdl_leftof_narrow_signed is
begin
  lo <= integer'leftof(n);
  pr <= integer'pred(n);
  sc <= integer'succ(n);
  ok <= integer'leftof(n) + 1 = n and integer'rightof(n) - 1 = n;
end architecture;
