-- A constant of a VHDL-2019 SEQUENTIAL block (`blk: block is constant c :
-- integer := a + 1;` inside a process) is elaborated each time the block
-- runs, and may read the process's variables (#2186, nvc seqblock1).  It
-- was treated as a compile-time parameter, did not fold, and read X.
entity vhdl19_seq_block_const_var is
  port (d : in integer range 0 to 100; c_o : out integer range 1 to 101; e_o : out integer range 2 to 102);
end entity;
architecture a of vhdl19_seq_block_const_var is
begin
  process (d) is
    variable a : integer;
  begin
    a := d;
    blk: block is
      constant c : integer := a + 1;
      constant e : integer := c * 2;
    begin
      c_o <= c;
      e_o <= e - d;
    end block blk;
  end process;
end architecture;
