-- `f(x)'length` of a call whose result length depends on a run-time
-- value (#2393): `img(st)` returns state_t'image(st), 3 to 8 characters.
-- The attribute imported as an EMPTY operand and the comparison was
-- silently wrong.  It is refused, like a run-time 'image (#2190).
-- Passing twin: vhdl_call_result_length (a static result length).
entity vhdl_call_length_runtime_refused is
  port (k : in natural range 0 to 3;
        y : out boolean);
end entity;
architecture rtl of vhdl_call_length_runtime_refused is
  type state_t is (IDLE, CHECKING, FOO, BAR);
  function img (x : state_t) return string is
  begin
    return state_t'image(x);
  end function;
  signal st : state_t;
begin
  st <= state_t'val(k);
  y <= img(st)'length = 4;
end architecture;
