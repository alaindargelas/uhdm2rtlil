-- An entity with a generic function and no generic type: its one instance
-- binds the function (#2323).
entity gsub_op is
  generic (function op (a, b : bit_vector(3 downto 0)) return bit_vector);
  port (a, b : in bit_vector(3 downto 0); y : out bit_vector(3 downto 0));
end entity;

architecture rtl of gsub_op is
begin
  y <= op(a, b);
end architecture;

entity vhdl_generic_subprog_one_instance is
  port (a, b : in bit_vector(3 downto 0); y : out bit_vector(3 downto 0));
end entity;

architecture rtl of vhdl_generic_subprog_one_instance is
  function xor_not (l, r : bit_vector(3 downto 0)) return bit_vector is
  begin
    return not (l xor r);
  end function;
begin
  u : entity work.gsub_op
    generic map (op => xor_not)
    port map (a => a, b => b, y => y);
end architecture;
