-- PROCEDURES of a protected-type process variable, and a process procedure
-- with an argument called inside an `if` arm (#2200).  A protected
-- procedure (`w.increment;`) was inlined against nothing and its write was
-- lost; a procedure with arguments called in an arm wrote the process
-- variable at the ROOT of the process, so the register took the new value
-- whatever the condition.
library ieee;
use ieee.numeric_bit.all;
entity vhdl_protected_procedure is
  port (clk, e, f : in bit;
        d : in bit_vector(3 downto 0);
        p, s : out bit_vector(7 downto 0));
end entity;
architecture a of vhdl_protected_procedure is
  type t_counter is protected
    procedure increment;
    procedure add(n : natural);
    impure function get return natural;
  end protected;
  type t_counter is protected body
    variable count : natural range 0 to 255 := 0;
    procedure increment is begin count := (count + 1) mod 256; end procedure;
    procedure add(n : natural) is begin count := (count + n) mod 256; end procedure;
    impure function get return natural is begin return count; end function;
  end protected body;
begin
  process (clk) is
    variable w : t_counter;
    variable acc : natural range 0 to 255 := 0;
    procedure bump(n : natural) is begin acc := (acc + n) mod 256; end procedure;
  begin
    if rising_edge(clk) then
      if f = '1' then w.add(to_integer(unsigned(d))); bump(to_integer(unsigned(d))); end if;
      if e = '1' then w.increment; end if;
      w.increment;
      p <= bit_vector(to_unsigned(w.get, 8));
      s <= bit_vector(to_unsigned(acc, 8));
    end if;
  end process;
end architecture;
