-- VHDL string and record values out of compile-time folds (nvc issue852).
-- s1..s8: a function's string result initialises a signal, read back one
-- character at a time; of these shapes only s4 (return a literal) folded
-- right before: an unconstrained string return was truncated to one bit,
-- a string formal copied whole left in index layout (reversed), and v(i)
-- on a string local selected a bit.
-- mc: a record local whose element ranges come from the formals
-- (mc : rec_t(prefix(1 to prefix'length), memory(0 to n - 1))), which
-- the fold refused, losing the signal's initial value.  m makes every
-- output bit depend on an input.
entity vhdl_fold_string_record_local is
  port ( i   : in natural range 0 to 2;
         d4, d7 : in bit_vector(31 downto 0);
         sel : in natural range 0 to 7;
         m   : in natural range 0 to 255;
         o1, o2, o3, o4, o5, o6, o7, o8, pc : out natural range 0 to 255;
         q   : out bit_vector(31 downto 0);
         wc  : out natural range 0 to 15 );
end entity;
architecture test of vhdl_fold_string_record_local is
  function f1(n0 : natural; p : string := "abc") return string is begin return p; end function;
  function f2(n0 : natural) return string is
    variable v : string(1 to 3);
  begin
    v := "def";
    return v;
  end function;
  function f3(n0 : natural; p : string := "ghi") return string is
    variable v : string(1 to 3);
  begin
    v := p;
    return v;
  end function;
  function f4(n0 : natural) return string is begin return "jkl"; end function;
  function f5(n0 : natural; p : string := "mno") return string is
    variable v : string(1 to 3);
  begin
    v := p;
    return v(1) & v(2) & v(3);
  end function;
  function f6(n0 : natural; p : string) return string is begin return p; end function;
  function f7(n0 : natural) return string is
    variable v : string(1 to 3);
  begin
    v := "stu";
    return v(1) & v(2) & v(3);
  end function;
  function f8(n0 : natural; p : string := "vwx") return string is begin return p(1) & p(2) & p(3); end function;

  type data_array_t is array (natural range <>) of bit_vector(31 downto 0);
  type rec_t is record
    prefix : string;
    memory : data_array_t;
    read_count  : natural;
    write_count : natural;
  end record;
  function init(memory_size : natural; prefix : string := "apb") return rec_t is
    variable mc : rec_t(prefix(1 to prefix'length), memory(0 to memory_size - 1));
  begin
    mc.prefix := prefix;
    mc.memory := (others => (others => '0'));
    mc.read_count := 0;
    mc.write_count := memory_size;
    return mc;
  end function;

  signal s1 : string(1 to 3) := f1(1);
  signal s2 : string(1 to 3) := f2(1);
  signal s3 : string(1 to 3) := f3(1);
  signal s4 : string(1 to 3) := f4(1);
  signal s5 : string(1 to 3) := f5(1);
  signal s6 : string(1 to 3) := f6(1, "pqr");
  signal s7 : string(1 to 3) := f7(1);
  signal s8 : string(1 to 3) := f8(1);
  signal mc : rec_t(prefix(1 to 3), memory(0 to 7)) := init(memory_size => 8);
begin
  o1 <= (character'pos(s1(i + 1)) + m) mod 256;
  o2 <= (character'pos(s2(i + 1)) + m) mod 256;
  o3 <= (character'pos(s3(i + 1)) + m) mod 256;
  o4 <= (character'pos(s4(i + 1)) + m) mod 256;
  o5 <= (character'pos(s5(i + 1)) + m) mod 256;
  o6 <= (character'pos(s6(i + 1)) + m) mod 256;
  o7 <= (character'pos(s7(i + 1)) + m) mod 256;
  o8 <= (character'pos(s8(i + 1)) + m) mod 256;
  mc.memory(4) <= d4;
  mc.memory(7) <= d7;
  q <= mc.memory(sel);
  pc <= (character'pos(mc.prefix(i + 1)) + m) mod 256;
  wc <= (mc.write_count + m) mod 16;
end architecture;
