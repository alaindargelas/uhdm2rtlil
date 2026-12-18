-- INTEGER arithmetic over a narrow subtype (#2265) keeps a WIDER operand's
-- width: `0 to 2**40` needs 41 bits, and a natural range 0 to 15 minus it
-- is done at 41 (+ sign), not at INTEGER's 32.  Structural only: nvc's
-- co-sim does not take an integer port wider than 32 bits.
entity vhdl_integer_wide_operand is
  port ( b : in natural range 0 to 15;
         bx : in integer range 0 to 2**40;
         bd : out integer range -2**40 to 15;
         bs : out integer range 0 to 2**40 + 15 );
end entity;
architecture rtl of vhdl_integer_wide_operand is
begin
  bd <= b - bx;
  bs <= bx + b;
end architecture;
