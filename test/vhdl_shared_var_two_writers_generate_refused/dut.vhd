-- A shared variable declared in an ELABORATED generate scope and written by
-- two clocked processes of that scope: refused by name like one of the
-- architecture (#2572), not read as two flops driving one wire.  A scope
-- the generics do not elaborate is never read and does not matter.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_shared_var_two_writers_generate_refused is
  generic (USE_FLAG : boolean := true);
  port (clk_a, clk_b, set_a, set_b : in std_logic; q : out std_logic);
end entity;
architecture rtl of vhdl_shared_var_two_writers_generate_refused is
begin
  g : if USE_FLAG generate
    shared variable flag : std_logic := '0';
  begin
    pa : process (clk_a) begin
      if rising_edge(clk_a) then
        if set_a = '1' then flag := '1'; end if;
      end if;
    end process;
    pb : process (clk_b) begin
      if rising_edge(clk_b) then
        if set_b = '1' then flag := '0'; end if;
      end if;
    end process;
    q <= flag;
  end generate;
  ng : if not USE_FLAG generate
    q <= '0';
  end generate;
end architecture;
