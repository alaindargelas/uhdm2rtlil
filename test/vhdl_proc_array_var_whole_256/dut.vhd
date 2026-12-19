-- A 256-entry process array variable cleared whole and written and read by
-- a dynamic index (#2273): one 2048-bit register, masked writes.
entity vhdl_proc_array_var_whole_256 is
  port ( clk : in bit; s : in bit; i, j : in integer range 0 to 255;
         d : in bit_vector(7 downto 0); o : out bit_vector(7 downto 0) );
end entity;
architecture test of vhdl_proc_array_var_whole_256 is
  type mem_t is array (0 to 255) of bit_vector(7 downto 0);
begin
  process (clk)
    variable m : mem_t;
  begin
    if clk'event and clk = '1' then
      if s = '1' then m := (others => x"00"); end if;
      m(i) := d;
      o <= m(j);
    end if;
  end process;
end architecture;
