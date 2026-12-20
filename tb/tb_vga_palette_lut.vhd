library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;

entity tb_vga_palette_lut is
end entity tb_vga_palette_lut;

architecture sim of tb_vga_palette_lut is
    signal color_idx : color_idx_t := "0000";
    signal r, g, b   : color_ch_t;

    type level_t is array (0 to 3) of natural;
    constant LEVEL : level_t := (0, 511, 768, 1023);

    type rgb_t   is array (0 to 2) of natural;
    type table_t is array (0 to 15) of rgb_t;
    constant EXPECTED : table_t := (
        (0, 0, 0), (3, 0, 0), (0, 3, 0), (3, 3, 0),
        (0, 0, 3), (3, 0, 3), (0, 3, 3), (3, 3, 3),
        (1, 0, 0), (0, 1, 0), (0, 0, 1), (3, 1, 0),
        (0, 1, 1), (3, 0, 1), (1, 1, 1), (2, 2, 2)
    );

begin
    dut : entity work.vga_palette_lut
        port map (
            color_idx => color_idx,
            r         => r,
            g         => g,
            b         => b
        );

    stim : process
    begin
        for i in 0 to 15 loop
            color_idx <= std_logic_vector(to_unsigned(i, 4));
            wait for 1 ns;
            assert to_integer(unsigned(r)) = LEVEL(EXPECTED(i)(0)) severity error;
            assert to_integer(unsigned(g)) = LEVEL(EXPECTED(i)(1)) severity error;
            assert to_integer(unsigned(b)) = LEVEL(EXPECTED(i)(2)) severity error;
        end loop;
        wait;
    end process stim;
end architecture sim;
