-- Never-assigned SCALAR signals start at T'left (#2170): an integer read 0
-- instead of integer'low, because the 2-state tie ran first.
entity vhdl_implicit_scalar_init is
  port (a  : in  bit_vector(3 downto 0);
        y1 : out bit_vector(3 downto 0);    -- a when i < 0 (it is)
        y2 : out bit_vector(3 downto 0));   -- a xor "1111" when b = '0' (it is)
end entity;
architecture x of vhdl_implicit_scalar_init is
  signal i : integer;
  signal b : bit;
begin
  y1 <= a when i < 0 else not a;
  y2 <= not a when b = '0' else a;
end architecture;
