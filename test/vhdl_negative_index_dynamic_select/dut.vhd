-- c(k) with k = -1 on `array (-1 to 1) of bit` read X: the select only
-- compared k with 0 and 1 (#2283, nvc reflect6).
entity r6 is
    port ( k : in integer range -1 to 1 := 0;
           bits : in bit_vector(2 downto 0) := "000";
           y : out bit;
           check_1 : out boolean ) ;
end entity ;
architecture arch of r6 is
    type c_t is array(-1 to 1) of bit ;
    signal c : c_t ;
begin
    c <= (bits(2), bits(1), bits(0)) ;
    y <= c(k) ;
    check_1 <= k < -1 or k > 1 or c(k) = bits(1 - k) ;
end architecture ;
