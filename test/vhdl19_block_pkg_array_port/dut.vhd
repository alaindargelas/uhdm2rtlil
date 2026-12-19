-- A whole-array write to an OUTPUT port of type integer_vector(1 to 2)
-- (#2188, nvc gentype7: the value comes from a signal of a generic package
-- instantiated in a block).  The port got THREE element wires, [0] [1] [2]
-- (0-based from the port, range-based from the array net), the write drove
-- all three from a zero-extended value, and v_o(2) read 0.
entity vhdl19_block_pkg_array_port is
    port ( k : in integer range -100 to 100;
           v_o, w_o : out integer_vector(1 to 2) );
end entity;
architecture test of vhdl19_block_pkg_array_port is
    signal v : integer_vector(1 to 2);
begin
    b3: block is
        package gp is
            generic ( type array_type is array (natural range <>) of integer );
            signal s : array_type(1 to 2);
        end package;
        package p is new gp generic map ( array_type => integer_vector );
    begin
        p.s <= (k, k + 1);
        v <= p.s;
    end block;
    v_o <= v;
    w_o <= (k - 1, -k);
end architecture;
