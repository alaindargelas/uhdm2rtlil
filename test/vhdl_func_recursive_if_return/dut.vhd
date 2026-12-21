-- A recursive VHDL function in the if / return form (#2349):
--   if size = 1 then return bvarray'(0 => init); end if;
--   return init & create_if(size - 1, init);
-- `size` folds at every level, so at size = 1 the `if` is constant TRUE.
-- Imported under a switch anyway, its `return` left the return flag a mux,
-- the recursive tail behind it was inlined again at every level down to
-- the depth limit, and the read grew past 47 GB.
entity vhdl_func_recursive_if_return is
  port (b  : in bit_vector(1 downto 0);
        o3 : out bit_vector(5 downto 0);
        o4 : out bit_vector(7 downto 0));
end entity;
architecture rtl of vhdl_func_recursive_if_return is
  type bvarray is array (natural range <>) of bit_vector(1 downto 0);
  function create_if (size : natural; init : bit_vector(1 downto 0)) return bvarray is
  begin
    if size = 1 then
      return bvarray'(0 => init);
    end if;
    return init & create_if(size - 1, init);
  end function;
begin
  process (b) is
    variable w3 : bvarray(0 to 2);
    variable w4 : bvarray(0 to 3);
  begin
    w3 := create_if(3, b);
    w4 := create_if(4, not b);
    o3 <= w3(0) & w3(1) & w3(2);
    o4 <= w4(0) & w4(1) & w4(2) & w4(3);
  end process;
end architecture;
