-- A record signal with an initial value, one field of it written (#2210):
-- the fields nothing writes keep their initial value.  They read undriven.
entity vhdl_record_init_partly_written is
  port (d1 : in  bit_vector(7 downto 0);
        k  : in  natural range 0 to 10;
        ya : out bit_vector(7 downto 0);   -- mc.a = d1
        yb : out bit_vector(7 downto 0);   -- d1 xor mc.b
        yc : out natural range 0 to 20);   -- mc.count + k
end entity;
architecture test of vhdl_record_init_partly_written is
  type rec_t is record
    a, b  : bit_vector(7 downto 0);
    count : natural;
  end record;
  signal mc : rec_t := (a => x"00", b => x"5a", count => 4);
begin
  mc.a <= d1;
  ya <= mc.a;
  yb <= d1 xor mc.b;
  yc <= mc.count + k;
end architecture;
