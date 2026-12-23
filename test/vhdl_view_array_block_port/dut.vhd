-- VHDL-2019 mode views (#2180, nvc issue856): a procedure's SIGNAL formal
-- of mode `view t_rec_out` writes s.f(i), an element of an array field of
-- the record (the write was lost: only a BIT of a field was modelled as a
-- target), and a block port `view (t_rec_in) of t_rec_array` associated
-- element by element (p(1) => s) is read as p(i).f(j).x inside a
-- for-generate (the read did not resolve).  check_1 / check_2 are TRUE for
-- every k (nvc --std=2019 runs them so).
entity vhdl_view_array_block_port is
    port ( k : in natural range 0 to 15 := 0;
           g_o : out natural;
           check_1, check_2 : out boolean );
end entity;

architecture test of vhdl_view_array_block_port is
    type t_point is record
        x, y : natural;
    end record;

    type t_point_array is array (natural range <>) of t_point;

    type t_rec is record
        f : t_point_array(1 to 3);
        g : natural;
    end record;

    view t_rec_in of t_rec is
        f : in;
        g : out;
    end view;

    alias t_rec_out is t_rec_in'converse;

    type t_rec_array is array (natural range <>) of t_rec;

    procedure do_write (signal s : view t_rec_out; k : natural) is
    begin
        for i in s.f'range loop
            s.f(i) <= (i*2 + k, i*2 + 1);
        end loop;
    end procedure;

    signal s : t_rec;
begin

    p1: process (k) is
    begin
        do_write(s, k);
    end process;

    b: block is
        port ( p : view (t_rec_in) of t_rec_array );
        port map ( p(1) => s );
    begin

        g: for i in p'range generate
            p2: process (all)
                variable sum : integer;
            begin
                sum := 0;
                for j in p(i).f'range loop
                    sum := sum + p(i).f(j).x + p(i).f(j).y;
                end loop;
                p(i).g <= sum;
            end process;
        end generate;

    end block;

    g_o <= s.g;
    -- (2+k + 3) + (4+k + 5) + (6+k + 7)
    check_1 <= s.g = 27 + 3 * k;
    -- the upstream value
    check_2 <= s.g = 27 when k = 0 else true;

end architecture;
