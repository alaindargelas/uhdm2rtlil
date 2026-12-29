-- A clocked process that writes a BIT and a SLICE of a loop-indexed array
-- element, `tbl(i)(4) <= ..; tbl(i)(3 downto 0) <= ..` in a for loop, keeps
-- its flip-flops (#2518).  The element writes got no register: q came out
-- as `rst ? 5'b10101 : x`.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_loop_elem_slice_ff is
  port (clk, rst, en : in std_logic;
        d  : in std_logic_vector(3 downto 0);
        q0, q1, q2 : out std_logic_vector(4 downto 0);
        r0, r1 : out std_logic_vector(2 downto 0);
        u0, u1 : out std_logic_vector(2 downto 0));
end entity;
architecture rtl of vhdl_loop_elem_slice_ff is
  subtype e_t is std_logic_vector(4 downto 0);
  type a_t is array (0 to 2) of e_t;
  type b_t is array (0 to 1) of std_logic_vector(2 downto 0);
  -- the same writes into an ASCENDING element (#2519)
  type c_t is array (0 to 1) of std_logic_vector(0 to 2);
  signal tbl : a_t;
  signal ta  : b_t;
  signal tu  : c_t;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        for i in 0 to 2 loop
          tbl(i)(4) <= '1';
          tbl(i)(3 downto 0) <= "0101";
        end loop;
        for i in 0 to 1 loop
          ta(i)(2) <= '0';
          ta(i)(1 downto 0) <= "10";
          tu(i)(0) <= '0';
          tu(i)(1 to 2) <= "10";
        end loop;
      elsif en = '1' then
        for i in 0 to 2 loop
          tbl(i)(3 downto 0) <= d;
          tbl(i)(4) <= d(i);
        end loop;
        for i in 0 to 1 loop
          ta(i)(1 downto 0) <= d(i + 1 downto i);
          tu(i)(1 to 2) <= d(i + 1 downto i);
        end loop;
      end if;
    end if;
  end process;
  q0 <= tbl(0);
  q1 <= tbl(1);
  q2 <= tbl(2);
  r0 <= ta(0);
  r1 <= ta(1);
  u0 <= tu(0);
  u1 <= tu(1);
end architecture;
