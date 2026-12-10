-- A process variable used as a byte-enabled RAM, inside a `block`
-- (GhdlSynth issue1780 imem): the memory is named `\verbose.memory`.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_block_var_mem_byte_write is
  port (
    clk_i  : in  std_ulogic;
    wren_i : in  std_ulogic;
    ben_i  : in  std_ulogic_vector(3 downto 0);
    addr_i : in  std_ulogic_vector(3 downto 0);
    data_i : in  std_ulogic_vector(31 downto 0);
    data_o : out std_ulogic_vector(31 downto 0)
  );
end entity;

architecture rtl of vhdl_block_var_mem_byte_write is
  type ram_t is array(0 to 15) of std_ulogic_vector(31 downto 0);
begin
  verbose: block
  begin
    process(clk_i)
      variable memory : ram_t;
    begin
      if rising_edge(clk_i) then
        data_o <= memory(to_integer(unsigned(addr_i)));
        if wren_i = '1' then
          for x in 0 to 3 loop
            if ben_i(x) = '1' then
              memory(to_integer(unsigned(addr_i)))((x+1)*8-1 downto x*8) :=
                data_i((x+1)*8-1 downto x*8);
            end if;
          end loop;
        end if;
      end if;
    end process;
  end block;
end architecture;
