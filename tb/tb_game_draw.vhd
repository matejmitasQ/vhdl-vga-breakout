library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;
use work.game_pkg.all;

entity tb_game_draw is
end entity tb_game_draw;

architecture sim of tb_game_draw is
    signal x, y      : coord_t  := (others => '0');
    signal pad_x     : pos_t    := 0;
    signal ball_x    : pos_t    := 0;
    signal ball_y    : pos_t    := 0;
    signal bricks    : bricks_t := (others => '1');
    signal en        : std_logic;
    signal color_idx : color_idx_t;
    signal hit       : std_logic;
    signal hit_idx   : brick_idx_t;

    type mask_t is array (0 to 11) of std_logic_vector(0 to 11);
    constant MASK : mask_t := (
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

    constant ALL_BR : bricks_t := (others => '1');
    constant NO_BR  : bricks_t := (others => '0');

    function every_third_dead return bricks_t is
        variable b : bricks_t;
    begin
        for i in 0 to BR_COUNT-1 loop
            if (i mod 3 = 0) then
                b(i) := '0';
            else
                b(i) := '1';
            end if;
        end loop;
        return b;
    end function;

    constant PATTERN : bricks_t := every_third_dead;

begin
    dut : entity work.game_draw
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

    stim : process
        variable n_ball, n_pad, n_brick, n_hit : natural := 0;

        procedure setup (p, bx, by : natural; br : bricks_t) is
        begin
            pad_x  <= p;
            ball_x <= bx;
            ball_y <= by;
            bricks <= br;
            wait for 1 ns;
        end procedure;

        procedure check_pixel (xi, yi : natural) is
            variable e_ball, e_pad, e_brick : boolean;
            variable e_col, e_row, e_idx    : natural;
            variable e_en                   : std_logic;
            variable e_color                : color_idx_t;
        begin
            e_ball := false;
            if (xi >= ball_x) and (xi < ball_x + BALL_SIZE) and
               (yi >= ball_y) and (yi < ball_y + BALL_SIZE) then
                e_ball := (MASK(yi - ball_y)(xi - ball_x) = '1');
            end if;

            e_pad := (xi >= pad_x) and (xi < pad_x + PAD_W) and
                     (yi >= PAD_Y) and (yi < PAD_Y + PAD_H);

            e_brick := false;
            e_row   := 0;
            e_idx   := 0;
            if (xi >= BR_X0) and (yi >= BR_Y0) then
                e_col := (xi - BR_X0) / 64;
                e_row := (yi - BR_Y0) / 32;
                if (e_col < BR_COLS) and (e_row < BR_ROWS) and
                   ((xi - BR_X0) mod 64 < BR_W) and ((yi - BR_Y0) mod 32 < BR_H) then
                    e_idx   := e_row * BR_COLS + e_col;
                    e_brick := (bricks(e_idx) = '1');
                end if;
            end if;

            if e_ball then
                e_en := '1';  e_color := COL_BALL;          n_ball  := n_ball + 1;
            elsif e_pad then
                e_en := '1';  e_color := COL_PAD;           n_pad   := n_pad + 1;
            elsif e_brick then
                e_en := '1';  e_color := ROW_COLORS(e_row); n_brick := n_brick + 1;
            else
                e_en := '0';  e_color := COL_BG;
            end if;

            assert en = e_en severity error;
            assert color_idx = e_color severity error;

            if e_ball and e_brick then
                n_hit := n_hit + 1;
                assert (hit = '1') and (hit_idx = e_idx) severity error;
            else
                assert hit = '0' severity error;
            end if;
        end procedure;

        procedure scan (x0, x1, y0, y1 : natural) is
        begin
            n_ball  := 0;
            n_pad   := 0;
            n_brick := 0;
            n_hit   := 0;
            for yi in y0 to y1 loop
                for xi in x0 to x1 loop
                    x <= to_unsigned(xi, COORD_W);
                    y <= to_unsigned(yi, COORD_W);
                    wait for 1 ns;
                    check_pixel(xi, yi);
                end loop;
            end loop;
        end procedure;

        procedure expect_counts (e_ball, e_pad, e_brick, e_hit : natural) is
        begin
            assert n_ball  = e_ball  severity error;
            assert n_pad   = e_pad   severity error;
            assert n_brick = e_brick severity error;
            assert n_hit   = e_hit   severity error;
        end procedure;

    begin
        setup(340, 394, 400, ALL_BR);
        scan(0, 799, 0, 599);
        expect_counts(112, 1440, 86400, 0);

        setup(340, 380, 140, PATTERN);
        scan(0, 799, 56, 231);
        expect_counts(112, 0, 40 * 1440 - 112, 112);

        setup(340, 518, 140, PATTERN);
        scan(500, 560, 120, 159);
        expect_counts(112, 0, 1368 - 68, 68);

        setup(340, 230, 135, PATTERN);
        scan(200, 280, 120, 159);
        expect_counts(112, 0, 312, 0);

        setup(0, 0, 566, ALL_BR);
        scan(0, 140, 556, 599);
        expect_counts(112, 1384, 0, 0);

        setup(680, 788, 588, NO_BR);
        scan(660, 799, 560, 599);
        expect_counts(112, 1440, 0, 0);

        setup(340, 394, 400, NO_BR);
        scan(0, 799, 56, 231);
        expect_counts(0, 0, 0, 0);

        wait;
    end process stim;
end architecture sim;
