-- A conversion between closely related RECORD types matches elements by
-- NAME (VHDL-2019, LRM 9.3.6; nvc conv9, #2189): t_rec2(r1) with t_rec1
-- (x, y) and t_rec2 (y, x) gives r2.x = r1.x.  The bits were copied by
-- position, so x and y swapped.
entity vhdl19_record_conversion_by_name is
    port ( a, b : in integer range -1000 to 1000; x_o, y_o : out integer );
end entity;
architecture test of vhdl19_record_conversion_by_name is
    type t_rec1 is record x, y : integer; end record;
    type t_rec2 is record y, x : integer; end record;
    signal r1 : t_rec1;
    signal r2 : t_rec2;
begin
    r1 <= (x => a, y => b);
    r2 <= t_rec2(r1);
    x_o <= r2.x;
    y_o <= r2.y;
end architecture;
