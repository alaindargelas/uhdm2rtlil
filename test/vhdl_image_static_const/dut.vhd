-- T'image of a STATIC integer folds to its decimal string (#2190); it was
-- imported empty, and a comparison with it was a silent constant.
entity vhdl_image_static_const is
  port ( sel : in boolean; a : in bit; q : out bit );
end entity;
architecture a of vhdl_image_static_const is
  constant K : integer := 12;
  constant M : integer := -305;
begin
  q <= a when sel and integer'image(K) = "12" and integer'image(M) = "-305"
            and integer'image(M) /= "305" else not a;
end architecture;
