library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.game_pkg.all;

entity game_logic is
    port (
        clk         : in  std_logic;
        rst_n       : in  std_logic;
        frame_tick  : in  std_logic;
        btn_left_n  : in  std_logic;
        btn_right_n : in  std_logic;
        hit         : in  std_logic;
        hit_idx     : in  brick_idx_t;
        pad_x       : out pos_t;
        ball_x      : out pos_t;
        ball_y      : out pos_t;
        bricks      : out bricks_t
    );
end entity game_logic;

architecture rtl of game_logic is
    constant PAD_X_START  : pos_t    := (SCR_W - PAD_W) / 2;
    constant BALL_X_START : pos_t    := (SCR_W - BALL_SIZE) / 2;
    constant BALL_Y_START : pos_t    := 400;
    constant ALL_BRICKS   : bricks_t := (others => '1');
    constant NO_BRICKS    : bricks_t := (others => '0');

    signal left_sh  : std_logic_vector(1 downto 0);
    signal right_sh : std_logic_vector(1 downto 0);

    signal pad_x_r   : pos_t;
    signal ball_x_r  : pos_t;
    signal ball_y_r  : pos_t;
    signal ball_left : std_logic;
    signal ball_up   : std_logic;
    signal bricks_r  : bricks_t;

    signal hit_pend  : std_logic;
    signal hit_idx_r : brick_idx_t;

begin
    process (clk, rst_n)
        variable go_left, go_right : std_logic;
        variable v_left, v_up      : std_logic;
        variable nbx, nby          : pos_t;
        variable new_bricks        : bricks_t;
    begin
        if (rst_n = '0') then
            left_sh   <= "00";
            right_sh  <= "00";
            pad_x_r   <= PAD_X_START;
            ball_x_r  <= BALL_X_START;
            ball_y_r  <= BALL_Y_START;
            ball_left <= '0';
            ball_up   <= '1';
            bricks_r  <= ALL_BRICKS;
            hit_pend  <= '0';
            hit_idx_r <= 0;

        elsif rising_edge(clk) then
            left_sh  <= left_sh(0)  & (not btn_left_n);
            right_sh <= right_sh(0) & (not btn_right_n);

            if (frame_tick = '1') then
                go_left  := left_sh(1);
                go_right := right_sh(1);
                hit_pend <= '0';

                if (go_left = '1') and (go_right = '0') then
                    if (pad_x_r <= PAD_SPEED) then
                        pad_x_r <= 0;
                    else
                        pad_x_r <= pad_x_r - PAD_SPEED;
                    end if;
                elsif (go_right = '1') and (go_left = '0') then
                    if (pad_x_r + PAD_SPEED >= SCR_W - PAD_W) then
                        pad_x_r <= SCR_W - PAD_W;
                    else
                        pad_x_r <= pad_x_r + PAD_SPEED;
                    end if;
                end if;

                v_left     := ball_left;
                v_up       := ball_up;
                new_bricks := bricks_r;

                if (hit_pend = '1') then
                    new_bricks(hit_idx_r) := '0';
                    v_up                  := not v_up;
                end if;

                if (v_up = '0') and
                   (ball_y_r + BALL_SIZE >= PAD_Y) and
                   (ball_y_r + BALL_SIZE <= PAD_Y + PAD_H) and
                   (ball_x_r + BALL_SIZE > pad_x_r) and
                   (ball_x_r < pad_x_r + PAD_W) then
                    v_up := '1';
                    if (ball_x_r + BALL_SIZE/2 < pad_x_r + PAD_W/2) then
                        v_left := '1';
                    else
                        v_left := '0';
                    end if;
                end if;

                if (v_left = '1') then
                    if (ball_x_r < BALL_SPEED) then
                        nbx    := 0;
                        v_left := '0';
                    else
                        nbx := ball_x_r - BALL_SPEED;
                    end if;
                else
                    if (ball_x_r + BALL_SPEED > SCR_W - BALL_SIZE) then
                        nbx    := SCR_W - BALL_SIZE;
                        v_left := '1';
                    else
                        nbx := ball_x_r + BALL_SPEED;
                    end if;
                end if;

                if (v_up = '1') then
                    if (ball_y_r < TOP_WALL + BALL_SPEED) then
                        nby  := TOP_WALL;
                        v_up := '0';
                    else
                        nby := ball_y_r - BALL_SPEED;
                    end if;
                else
                    nby := ball_y_r + BALL_SPEED;
                end if;

                if (new_bricks = NO_BRICKS) then
                    new_bricks := ALL_BRICKS;
                end if;

                if (ball_y_r >= SCR_H) then
                    ball_x_r  <= BALL_X_START;
                    ball_y_r  <= BALL_Y_START;
                    ball_left <= '0';
                    ball_up   <= '1';
                    bricks_r  <= ALL_BRICKS;
                else
                    ball_x_r  <= nbx;
                    ball_y_r  <= nby;
                    ball_left <= v_left;
                    ball_up   <= v_up;
                    bricks_r  <= new_bricks;
                end if;

            elsif (hit = '1') and (hit_pend = '0') then
                hit_pend  <= '1';
                hit_idx_r <= hit_idx;
            end if;
        end if;
    end process;

    pad_x  <= pad_x_r;
    ball_x <= ball_x_r;
    ball_y <= ball_y_r;
    bricks <= bricks_r;
end architecture rtl;
