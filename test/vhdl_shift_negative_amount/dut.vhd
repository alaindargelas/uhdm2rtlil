-- A VHDL shift / rotate amount is an INTEGER; a negative one shifts the
-- other way (`x ror -n` = `x rol n`, `x sla -n` = `x sra n`, `x sll -n` =
-- `x srl n`).  NvcUnit simp/shift2.
entity vhdl_shift_negative_amount is
  port (a : in bit_vector(4 downto 0);
        n : in integer range -8 to 8;
        yror, yrol, ysra, ysla, ysll, ysrl : out bit_vector(4 downto 0));
end entity;

architecture rtl of vhdl_shift_negative_amount is
begin
  yror <= a ror n;
  yrol <= a rol n;
  ysra <= a sra n;
  ysla <= a sla n;
  ysll <= a sll n;
  ysrl <= a srl n;
end architecture;
