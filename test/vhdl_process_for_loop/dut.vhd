library ieee;
use ieee.std_logic_1164.all;

-- A `for` loop inside a process, at the top of the body and inside an if
-- arm.  Surelog gives the VHDL loop a single init / step statement
-- (vpiForInitStmt / vpiForIncStmt), and every process-level unroller read
-- only the SystemVerilog lists: the loop was skipped.
entity vhdl_process_for_loop is
  port (
    clk  : in  std_logic;
    en   : in  std_logic;
    ben  : in  std_logic_vector(3 downto 0);
    d    : in  std_logic_vector(15 downto 0);
    q    : out std_logic_vector(15 downto 0);
    par  : out std_logic);
end vhdl_process_for_loop;

architecture rtl of vhdl_process_for_loop is
begin
  process (clk)
    variable r : std_logic_vector(15 downto 0) := (others => '0');
  begin
    if rising_edge(clk) then
      if en = '1' then
        for x in 0 to 3 loop
          if ben(x) = '1' then
            r((x+1)*4-1 downto x*4) := d((x+1)*4-1 downto x*4);
          end if;
        end loop;
      end if;
      q <= r;
    end if;
  end process;

  process (d)
    variable p : std_logic;
  begin
    p := '0';
    for i in d'range loop
      p := p xor d(i);
    end loop;
    par <= p;
  end process;
end rtl;
