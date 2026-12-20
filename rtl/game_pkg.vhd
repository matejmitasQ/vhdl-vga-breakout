library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;

package game_pkg is
    constant SCR_W    : natural := 800;
    constant SCR_H    : natural := 600;
    constant TOP_WALL : natural := 0;

    constant BR_COLS  : natural := 12;
    constant BR_ROWS  : natural := 5;
    constant BR_COUNT : natural := BR_COLS * BR_ROWS;
    constant BR_X0    : natural := 16;
    constant BR_Y0    : natural := 64;
    constant BR_W     : natural := 60;
    constant BR_H     : natural := 24;

    constant PAD_W     : natural := 120;
    constant PAD_H     : natural := 12;
    constant PAD_Y     : natural := 572;
    constant PAD_SPEED : natural := 6;

    constant BALL_SIZE  : natural := 12;
    constant BALL_SPEED : natural := 4;

    subtype pos_t       is natural range 0 to 1023;
    subtype brick_idx_t is natural range 0 to BR_COUNT-1;
    subtype bricks_t    is std_logic_vector(BR_COUNT-1 downto 0);

    constant COL_BG   : color_idx_t := "0000";
    constant COL_BALL : color_idx_t := "0111";
    constant COL_PAD  : color_idx_t := "1111";

    type row_colors_t is array (0 to BR_ROWS-1) of color_idx_t;
    constant ROW_COLORS : row_colors_t := (
        "0001",
        "1011",
        "0011",
        "0010",
        "0110"
    );
end package game_pkg;
