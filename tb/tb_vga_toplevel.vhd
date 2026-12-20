library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb_vga_toplevel is
end entity tb_vga_toplevel;

architecture sim of tb_vga_toplevel is
    constant T_CLK50     : time    := 20 ns;
    constant H_ACT       : natural := 800;
    constant V_ACT       : natural := 600;
    constant EXP_H_TOTAL : natural := 1056;

    signal clk         : std_logic                    := '0';
    signal reset_n     : std_logic                    := '0';
    signal start_color : std_logic_vector(3 downto 0) := "0000";
    signal stripe_size : std_logic_vector(1 downto 0) := "10";
    signal vga_clk     : std_logic;
    signal vga_vsync   : std_logic;
    signal vga_hsync   : std_logic;
    signal vga_r       : std_logic_vector(9 downto 0);
    signal vga_g       : std_logic_vector(9 downto 0);
    signal vga_b       : std_logic_vector(9 downto 0);
    signal vga_sync    : std_logic;
    signal vga_blank   : std_logic;
    signal btn_left_n  : std_logic                    := '1';
    signal btn_right_n : std_logic                    := '1';

    signal capture_done : boolean := false;

begin
    dut : entity work.vga_toplevel
        port map (
            clk         => clk,
            reset_n     => reset_n,
            start_color => start_color,
            stripe_size => stripe_size,
            vga_clk     => vga_clk,
            vga_vsync   => vga_vsync,
            vga_hsync   => vga_hsync,
            vga_r       => vga_r,
            vga_g       => vga_g,
            vga_b       => vga_b,
            vga_sync    => vga_sync,
            vga_blank   => vga_blank,
            btn_left_n  => btn_left_n,
            btn_right_n => btn_right_n
        );

    clk     <= not clk after T_CLK50 / 2;
    reset_n <= '0', '1' after 200 ns;

    check_h : process
        variable n : natural;
    begin
        wait until rising_edge(vga_hsync);
        for i in 1 to 10 loop
            n := 0;
            loop
                wait until rising_edge(vga_clk) or rising_edge(vga_hsync);
                exit when vga_hsync'event;
                n := n + 1;
            end loop;
            assert n = EXP_H_TOTAL severity error;
        end loop;
        wait;
    end process check_h;

    capture : process
        file     ppm    : text open write_mode is "frame.ppm";
        variable l      : line;
        variable px_cnt : natural := 0;
    begin
        wait until rising_edge(vga_vsync);
        wait until falling_edge(vga_vsync);

        write(l, string'("P3"));
        writeline(ppm, l);
        write(l, integer'image(H_ACT) & " " & integer'image(V_ACT));
        writeline(ppm, l);
        write(l, string'("255"));
        writeline(ppm, l);

        while (px_cnt < H_ACT * V_ACT) loop
            wait until rising_edge(vga_clk);
            if (vga_blank = '1') then
                if (px_cnt = 0) then
                    assert (vga_r = "0000000000") and (vga_g = "0000000000") and
                           (vga_b = "0000000000") severity error;
                end if;

                write(l, to_integer(unsigned(vga_r(9 downto 2))));
                write(l, ' ');
                write(l, to_integer(unsigned(vga_g(9 downto 2))));
                write(l, ' ');
                write(l, to_integer(unsigned(vga_b(9 downto 2))));
                write(l, ' ');
                px_cnt := px_cnt + 1;

                if (px_cnt mod H_ACT = 0) then
                    writeline(ppm, l);
                end if;
            end if;
        end loop;

        file_close(ppm);
        capture_done <= true;
        wait;
    end process capture;

    finish : process
    begin
        wait until capture_done;
        assert false severity failure;
        wait;
    end process finish;
end architecture sim;
