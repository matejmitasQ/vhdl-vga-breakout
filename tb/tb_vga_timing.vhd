library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;

entity tb_vga_timing is
end entity tb_vga_timing;

architecture sim of tb_vga_timing is
    constant T_CLK : time := 25 ns;

    constant EXP_H_ACTIVE : natural := 800;
    constant EXP_H_PULSE  : natural := 128;
    constant EXP_H_TOTAL  : natural := 1056;
    constant EXP_V_ACTIVE : natural := 600;
    constant EXP_V_PULSE  : natural := 4;
    constant EXP_V_TOTAL  : natural := 628;

    constant N_LINES  : natural := 20;
    constant N_FRAMES : natural := 2;

    signal clk        : std_logic := '0';
    signal rst_n      : std_logic := '0';
    signal x, y       : coord_t;
    signal active     : std_logic;
    signal hsync      : std_logic;
    signal vsync      : std_logic;
    signal frame_tick : std_logic;

    signal cyc       : natural := 0;
    signal h_done    : boolean := false;
    signal v_done    : boolean := false;
    signal a_done    : boolean := false;
    signal t_done    : boolean := false;
    signal stop_flag : boolean := false;

begin
    dut : entity work.vga_timing
        port map (
            clk        => clk,
            rst_n      => rst_n,
            x          => x,
            y          => y,
            active     => active,
            hsync      => hsync,
            vsync      => vsync,
            frame_tick => frame_tick
        );

    clk_gen : process
    begin
        wait for T_CLK / 2;
        clk <= not clk;
        if (stop_flag) then
            wait;
        end if;
    end process clk_gen;

    rst_n <= '0', '1' after 100 ns;

    cyc_cnt : process (clk)
    begin
        if rising_edge(clk) then
            cyc <= cyc + 1;
        end if;
    end process cyc_cnt;

    check_h : process
        variable t_start, t_end, t_next : natural;
    begin
        wait until rising_edge(hsync);
        t_start := cyc;
        for i in 1 to N_LINES loop
            wait until falling_edge(hsync);
            t_end := cyc;
            assert (t_end - t_start) = EXP_H_PULSE severity error;
            wait until rising_edge(hsync);
            t_next := cyc;
            assert (t_next - t_start) = EXP_H_TOTAL severity error;
            t_start := t_next;
        end loop;
        h_done <= true;
        wait;
    end process check_h;

    check_v : process
        variable t_start, t_end, t_next : natural;
    begin
        wait until rising_edge(vsync);
        t_start := cyc;
        for i in 1 to N_FRAMES loop
            wait until falling_edge(vsync);
            t_end := cyc;
            assert (t_end - t_start) = EXP_V_PULSE * EXP_H_TOTAL severity error;
            wait until rising_edge(vsync);
            t_next := cyc;
            assert (t_next - t_start) = EXP_V_TOTAL * EXP_H_TOTAL severity error;
            t_start := t_next;
        end loop;
        v_done <= true;
        wait;
    end process check_v;

    check_active : process (clk)
        variable run_len     : natural   := 0;
        variable line_cnt    : natural   := 0;
        variable frame_cnt   : natural   := 0;
        variable active_prev : std_logic := '0';
        variable vsync_prev  : std_logic := '0';
    begin
        if rising_edge(clk) then
            if (active = '1') then
                run_len := run_len + 1;
                assert (x < EXP_H_ACTIVE) and (y < EXP_V_ACTIVE) severity error;
            elsif (active_prev = '1') then
                assert run_len = EXP_H_ACTIVE severity error;
                run_len  := 0;
                line_cnt := line_cnt + 1;
            end if;

            if (vsync = '1') and (vsync_prev = '0') then
                assert line_cnt = EXP_V_ACTIVE severity error;
                line_cnt  := 0;
                frame_cnt := frame_cnt + 1;
                if (frame_cnt >= N_FRAMES) then
                    a_done <= true;
                end if;
            end if;

            active_prev := active;
            vsync_prev  := vsync;
        end if;
    end process check_active;

    check_tick : process (clk)
        variable last   : natural   := 0;
        variable pulses : natural   := 0;
        variable prev   : std_logic := '0';
    begin
        if rising_edge(clk) then
            if (frame_tick = '1') then
                assert (x = 0) and (y = EXP_V_ACTIVE) severity error;
                assert prev = '0' severity error;
                if (pulses > 0) then
                    assert (cyc - last) = EXP_V_TOTAL * EXP_H_TOTAL severity error;
                end if;
                last   := cyc;
                pulses := pulses + 1;
                if (pulses >= N_FRAMES) then
                    t_done <= true;
                end if;
            end if;
            prev := frame_tick;
        end if;
    end process check_tick;

    finish : process
    begin
        wait until h_done and v_done and a_done and t_done;
        stop_flag <= true;
        wait;
    end process finish;
end architecture sim;
