-- A VHDL-2019 mode-view BLOCK port over an unconstrained array of records,
-- associated element by element (#2009, NvcRegress issue1366).  The port
-- reaches the reader with the DECLARED type (data unconstrained), so its
-- elements are narrower than the field the block writes.
entity vhdl_view_block_port is
  port (a : in bit_vector(1 downto 0); y0, y1 : out bit_vector(1 downto 0));
end entity;
architecture rtl of vhdl_view_block_port is
  type axis_t is record
    data : bit_vector;
  end record;
  type axis_arr_t is array (natural range <>) of axis_t;
  view s_axis_v of axis_t is
    data : out;
  end view;
  signal s_axis : axis_arr_t(0 to 1)(data(1 downto 0));
begin
  b1 : block
    port (s_axis : view (s_axis_v) of axis_arr_t);
    port map (s_axis(0) => s_axis(0), s_axis(1) => s_axis(1));
  begin
    s_axis(1).data <= a;
    s_axis(0).data <= not a;
  end block;
  y0 <= s_axis(0).data;
  y1 <= s_axis(1).data;
end architecture;
