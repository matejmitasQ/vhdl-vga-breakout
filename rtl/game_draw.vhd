library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;
use work.game_pkg.all;

entity game_draw is
    port (
        x, y      : in  coord_t;
        pad_x     : in  pos_t;
        ball_x    : in  pos_t;
        ball_y    : in  pos_t;
        bricks    : in  bricks_t;
        en        : out std_logic;
        color_idx : out color_idx_t;
        hit       : out std_logic;
        hit_idx   : out brick_idx_t
    );
end entity game_draw;

architecture rtl of game_draw is
    type ball_shape_t is array (0 to BALL_SIZE-1) of std_logic_vector(0 to BALL_SIZE-1);
    constant BALL_SHAPE : ball_shape_t := (
        "000011110000",
        "001111111100",
        "011111111110",
        "011111111110",
        "111111111111",
        "111111111111",
        "111111111111",
        "111111111111",
        "011111111110",
        "011111111110",
        "001111111100",
        "000011110000"
    );

begin
    process (x, y, pad_x, ball_x, ball_y, bricks)
        variable xi, yi    : natural range 0 to 4095;
        variable dx, dy    : natural range 0 to 4095;
        variable rx, ry    : coord_t;
        variable col       : natural range 0 to 15;
        variable row       : natural range 0 to 7;
        variable idx       : brick_idx_t;
        variable ball_pix  : boolean;
        variable pad_pix   : boolean;
        variable brick_pix : boolean;
    begin
        xi := to_integer(x);
        yi := to_integer(y);

        ball_pix := false;
        if (xi >= ball_x) and (xi < ball_x + BALL_SIZE) and
           (yi >= ball_y) and (yi < ball_y + BALL_SIZE) then
            dx := xi - ball_x;
            dy := yi - ball_y;
            if BALL_SHAPE(dy)(dx) = '1' then
                ball_pix := true;
            end if;
        end if;

        pad_pix := (xi >= pad_x) and (xi < pad_x + PAD_W) and
                   (yi >= PAD_Y) and (yi < PAD_Y + PAD_H);

        brick_pix := false;
        col       := 0;
        row       := 0;
        idx       := 0;
        if (xi >= BR_X0) and (xi < BR_X0 + BR_COLS*64) and
           (yi >= BR_Y0) and (yi < BR_Y0 + BR_ROWS*32) then
            rx  := x - BR_X0;
            ry  := y - BR_Y0;
            col := to_integer(rx(9 downto 6));
            row := to_integer(ry(7 downto 5));
            if (rx(5 downto 0) < BR_W) and (ry(4 downto 0) < BR_H) then
                idx := row * BR_COLS + col;
                if bricks(idx) = '1' then
                    brick_pix := true;
                end if;
            end if;
        end if;

        en <= '1';
        if ball_pix then
            color_idx <= COL_BALL;
        elsif pad_pix then
            color_idx <= COL_PAD;
        elsif brick_pix then
            color_idx <= ROW_COLORS(row);
        else
            en        <= '0';
            color_idx <= COL_BG;
        end if;

        if ball_pix and brick_pix then
            hit <= '1';
        else
            hit <= '0';
        end if;
        hit_idx <= idx;
    end process;
end architecture rtl;
