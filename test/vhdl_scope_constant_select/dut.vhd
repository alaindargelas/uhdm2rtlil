-- A constant declared in a PROCESS, selected: an element of an unconstrained
-- one (its range comes from the value, ascending from 0) and a slice of a
-- constrained one.  Surelog makes them parameters of the process scope,
-- valued by a param_assign there; no module wire carries them.
entity vhdl_scope_constant_select is
  port (s : in bit; y : out bit; z : out bit_vector(1 downto 0));
end entity;
architecture rtl of vhdl_scope_constant_select is
begin
  process (s)
    constant L : bit_vector := "110";
    constant M : bit_vector(2 downto 0) := "010";
  begin
    if s = '1' then
      y <= L(1);
      z <= M(1 downto 0);
    else
      y <= L(2);
      z <= M(2 downto 1);
    end if;
  end process;
end architecture;
