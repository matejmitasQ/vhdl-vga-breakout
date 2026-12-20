library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package vga_pkg is
    constant COORD_W : natural := 12;
    subtype coord_t is unsigned(COORD_W-1 downto 0);

    subtype color_idx_t is std_logic_vector(3 downto 0);

    subtype color_ch_t is std_logic_vector(9 downto 0);
end package vga_pkg;
