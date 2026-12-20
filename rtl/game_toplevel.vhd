library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;
use work.game_pkg.all;

entity game_toplevel is
    port (
        clk         : in  std_logic;
        rst_n       : in  std_logic;
        btn_left_n  : in  std_logic;
        btn_right_n : in  std_logic;
        frame_tick  : in  std_logic;
        x, y        : in  coord_t;
        en          : out std_logic;
        color_idx   : out color_idx_t
    );
end entity game_toplevel;

architecture rtl of game_toplevel is
    signal pad_x   : pos_t;
    signal ball_x  : pos_t;
    signal ball_y  : pos_t;
    signal bricks  : bricks_t;
    signal hit     : std_logic;
    signal hit_idx : brick_idx_t;

begin
    u_logic : entity work.game_logic
        port map (
            clk         => clk,
            rst_n       => rst_n,
            frame_tick  => frame_tick,
            btn_left_n  => btn_left_n,
            btn_right_n => btn_right_n,
            hit         => hit,
            hit_idx     => hit_idx,
            pad_x       => pad_x,
            ball_x      => ball_x,
            ball_y      => ball_y,
            bricks      => bricks
        );

    u_draw : entity work.game_draw
        port map (
            x         => x,
            y         => y,
            pad_x     => pad_x,
            ball_x    => ball_x,
            ball_y    => ball_y,
            bricks    => bricks,
            en        => en,
            color_idx => color_idx,
            hit       => hit,
            hit_idx   => hit_idx
        );
end architecture rtl;
