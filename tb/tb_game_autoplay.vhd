library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;
use work.game_pkg.all;

entity tb_game_autoplay is
end entity tb_game_autoplay;

architecture sim of tb_game_autoplay is
    constant T_CLK      : time    := 25 ns;
    constant MAX_FRAMES : natural := 40000;

    signal clk         : std_logic   := '0';
    signal rst_n       : std_logic   := '0';
    signal frame_tick  : std_logic   := '0';
    signal btn_left_n  : std_logic   := '1';
    signal btn_right_n : std_logic   := '1';
    signal x, y        : coord_t     := (others => '0');
    signal hit         : std_logic;
    signal hit_idx     : brick_idx_t;
    signal pad_x       : pos_t;
    signal ball_x      : pos_t;
    signal ball_y      : pos_t;
    signal bricks      : bricks_t;
    signal en          : std_logic;
    signal color_idx   : color_idx_t;

    signal n_bricks  : natural := BR_COUNT;
    signal frame     : natural := 0;
    signal clears    : natural := 0;
    signal stop_flag : boolean := false;

    function popcount (v : bricks_t) return natural is
        variable n : natural := 0;
    begin
        for i in v'range loop
            if (v(i) = '1') then
                n := n + 1;
            end if;
        end loop;
        return n;
    end function;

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

    clk_gen : process
    begin
        wait for T_CLK / 2;
        clk <= not clk;
        if (stop_flag) then
            wait;
        end if;
    end process clk_gen;

    n_bricks <= popcount(bricks);

    stim : process
        variable lfsr       : std_logic_vector(15 downto 0) := "1010110011100001";
        variable off        : integer := 0;
        variable target     : integer;
        variable bx, by     : natural;
        variable prev_y     : integer := 0;
        variable going_down : boolean := false;
        variable was_down   : boolean := false;
        variable n_prev     : natural := BR_COUNT;
        variable n_now      : natural;
        variable n_frames   : natural := 0;
        variable n_clears   : natural := 0;
    begin
        rst_n <= '0';
        wait for 3 * T_CLK;
        wait until falling_edge(clk);
        rst_n <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        prev_y := ball_y;

        while (n_clears < 1) and (n_frames < MAX_FRAMES) loop
            going_down := ball_y > prev_y;
            if going_down and not was_down then
                lfsr := lfsr(14 downto 0) & (lfsr(15) xor lfsr(13) xor lfsr(12) xor lfsr(10));
                off  := (to_integer(unsigned(lfsr(6 downto 0))) mod 97) - 48;
            end if;
            was_down := going_down;
            prev_y   := ball_y;

            target := ball_x + BALL_SIZE/2 + off - PAD_W/2;
            if (pad_x + 3 < target) then
                btn_left_n  <= '1';
                btn_right_n <= '0';
            elsif (pad_x > target + 3) then
                btn_left_n  <= '0';
                btn_right_n <= '1';
            else
                btn_left_n  <= '1';
                btn_right_n <= '1';
            end if;

            bx := ball_x;
            by := ball_y;
            for i in 0 to BALL_SIZE-1 loop
                for j in 0 to BALL_SIZE-1 loop
                    x <= to_unsigned(bx + j, COORD_W);
                    y <= to_unsigned(by + i, COORD_W);
                    wait until rising_edge(clk);
                end loop;
            end loop;

            frame_tick <= '1';
            wait until rising_edge(clk);
            frame_tick <= '0';
            wait for 1 ns;
            n_frames := n_frames + 1;
            frame    <= n_frames;

            assert ball_y + BALL_SIZE <= PAD_Y + PAD_H severity error;

            n_now := popcount(bricks);
            if (n_prev = 1) and (n_now = BR_COUNT) then
                n_clears := n_clears + 1;
            else
                assert (n_now = n_prev) or (n_now + 1 = n_prev) severity error;
            end if;
            n_prev := n_now;
            clears <= n_clears;
        end loop;

        assert n_clears >= 1 severity error;
        stop_flag <= true;
        wait;
    end process stim;
end architecture sim;
