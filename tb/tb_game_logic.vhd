library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.game_pkg.all;

entity tb_game_logic is
end entity tb_game_logic;

architecture sim of tb_game_logic is
    constant T_CLK : time := 25 ns;

    constant START_PAD : natural := 340;
    constant START_BX  : natural := 394;
    constant START_BY  : natural := 400;
    constant MAX_PAD   : natural := 680;
    constant MAX_BX    : natural := 788;

    constant ALL_BR : bricks_t := (others => '1');
    constant NO_BR  : bricks_t := (others => '0');

    signal clk         : std_logic   := '0';
    signal rst_n       : std_logic   := '0';
    signal frame_tick  : std_logic   := '0';
    signal btn_left_n  : std_logic   := '1';
    signal btn_right_n : std_logic   := '1';
    signal hit         : std_logic   := '0';
    signal hit_idx     : brick_idx_t := 0;
    signal pad_x       : pos_t;
    signal ball_x      : pos_t;
    signal ball_y      : pos_t;
    signal bricks      : bricks_t;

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
    dut : entity work.game_logic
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

    clk_gen : process
    begin
        wait for T_CLK / 2;
        clk <= not clk;
        if (stop_flag) then
            wait;
        end if;
    end process clk_gen;

    stim : process
        variable frame   : natural := 0;
        variable exp_pad : natural;

        procedure do_reset is
        begin
            btn_left_n  <= '1';
            btn_right_n <= '1';
            hit         <= '0';
            rst_n       <= '0';
            wait for 3 * T_CLK;
            wait until falling_edge(clk);
            rst_n <= '1';
            frame := 0;
        end procedure;

        procedure tick is
        begin
            for i in 1 to 4 loop
                wait until rising_edge(clk);
            end loop;
            frame_tick <= '1';
            wait until rising_edge(clk);
            frame_tick <= '0';
            wait for 1 ns;
            frame := frame + 1;
        end procedure;

        procedure tick_until (n : natural) is
        begin
            while (frame < n) loop
                tick;
            end loop;
        end procedure;

        procedure inject_hit (k : natural) is
        begin
            wait until rising_edge(clk);
            hit     <= '1';
            hit_idx <= k;
            wait until rising_edge(clk);
            hit <= '0';
        end procedure;

        procedure expect_ball (bx, by : natural) is
        begin
            assert (ball_x = bx) and (ball_y = by) severity error;
        end procedure;

        procedure expect_pad (p : natural) is
        begin
            assert pad_x = p severity error;
        end procedure;

    begin
        do_reset;
        wait for 1 ns;
        expect_pad(START_PAD);
        expect_ball(START_BX, START_BY);
        assert bricks = ALL_BR severity error;

        tick;            expect_ball(398, 396);
        tick_until(98);  expect_ball(786, 8);
        tick;            expect_ball(788, 4);
        tick;            expect_ball(784, 0);
        tick;            expect_ball(780, 0);
        tick;            expect_ball(776, 4);
        tick_until(251); expect_ball(180, 600);
        tick;            expect_ball(START_BX, START_BY);
        expect_pad(START_PAD);

        do_reset;
        btn_right_n <= '0';
        tick_until(10);
        expect_ball(434, 360);
        inject_hit(5);
        inject_hit(7);
        tick;
        expect_ball(438, 364);
        assert bricks(5) = '0' severity error;
        assert bricks(7) = '1' severity error;
        assert popcount(bricks) = 59 severity error;
        tick_until(45);
        btn_right_n <= '1';
        expect_pad(610);
        tick_until(60);
        expect_ball(634, 560);
        expect_pad(610);
        tick;
        expect_ball(630, 556);
        tick_until(218);
        expect_ball(2, 68);
        tick;
        expect_ball(0, 72);
        tick;
        expect_ball(4, 76);
        assert bricks(5) = '0' severity error;

        do_reset;
        btn_right_n <= '0';
        tick_until(10);
        inject_hit(5);
        tick_until(38);
        btn_right_n <= '1';
        expect_pad(568);
        tick_until(60);
        expect_ball(634, 560);
        tick;
        expect_ball(638, 556);

        do_reset;
        exp_pad := START_PAD;
        btn_left_n <= '0';
        for i in 1 to 60 loop
            tick;
            if (exp_pad <= 6) then
                exp_pad := 0;
            else
                exp_pad := exp_pad - 6;
            end if;
            expect_pad(exp_pad);
        end loop;
        expect_pad(0);

        btn_left_n  <= '1';
        btn_right_n <= '0';
        for i in 1 to 120 loop
            tick;
            if (exp_pad + 6 >= MAX_PAD) then
                exp_pad := MAX_PAD;
            else
                exp_pad := exp_pad + 6;
            end if;
            expect_pad(exp_pad);
        end loop;
        expect_pad(MAX_PAD);

        btn_left_n <= '0';
        for i in 1 to 5 loop
            tick;
            expect_pad(MAX_PAD);
        end loop;
        btn_left_n  <= '1';
        btn_right_n <= '1';
        for i in 1 to 5 loop
            tick;
            expect_pad(MAX_PAD);
        end loop;

        do_reset;
        for i in 0 to BR_COUNT-1 loop
            inject_hit(i);
            tick;
            if (i < BR_COUNT-1) then
                assert (bricks(i) = '0') and (popcount(bricks) = BR_COUNT-1-i) severity error;
            end if;
        end loop;
        assert bricks = ALL_BR severity error;
        expect_ball(634, 400);

        stop_flag <= true;
        wait;
    end process stim;

    monitor : process (clk)
        variable ft_d       : std_logic := '0';
        variable p_pad      : integer   := 0;
        variable p_bx, p_by : integer   := 0;
        variable p_br       : bricks_t  := (others => '1');
        variable dx, dy, dp : integer;
        variable restart    : boolean;
    begin
        if rising_edge(clk) then
            if (rst_n = '1') and (ft_d = '1') then
                assert ball_x <= MAX_BX severity error;
                assert pad_x <= MAX_PAD severity error;

                dp := pad_x - p_pad;
                assert (dp = 0) or (abs(dp) = 6) or (pad_x = 0) or (pad_x = MAX_PAD)
                    severity error;

                restart := (ball_x = START_BX) and (ball_y = START_BY) and (bricks = ALL_BR);
                if not restart then
                    dx := ball_x - p_bx;
                    dy := ball_y - p_by;
                    assert (abs(dx) = 4) or ((abs(dx) < 4) and ((ball_x = 0) or (ball_x = MAX_BX)))
                        severity error;
                    assert (abs(dy) = 4) or ((abs(dy) < 4) and (ball_y = 0))
                        severity error;
                    assert (bricks = ALL_BR) or ((bricks and (not p_br)) = NO_BR)
                        severity error;
                    assert popcount(p_br and (not bricks)) <= 1
                        severity error;
                end if;
            end if;

            if (rst_n = '0') or (ft_d = '1') then
                p_pad := pad_x;
                p_bx  := ball_x;
                p_by  := ball_y;
                p_br  := bricks;
            end if;

            ft_d := frame_tick;
        end if;
    end process monitor;
end architecture sim;
