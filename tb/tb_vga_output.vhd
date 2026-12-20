library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;

entity tb_vga_output is
end entity tb_vga_output;

architecture sim of tb_vga_output is
    constant T_CLK : time       := 25 ns;
    constant BLACK : color_ch_t := (others => '0');

    signal clk       : std_logic  := '0';
    signal rst_n     : std_logic  := '0';
    signal active_in : std_logic  := '0';
    signal hsync_in  : std_logic  := '0';
    signal vsync_in  : std_logic  := '0';
    signal r_in      : color_ch_t := (others => '0');
    signal g_in      : color_ch_t := (others => '0');
    signal b_in      : color_ch_t := (others => '0');

    signal vga_r, vga_g, vga_b  : color_ch_t;
    signal vga_hsync, vga_vsync : std_logic;
    signal vga_blank, vga_sync  : std_logic;

    signal n_hsync, n_vsync : std_logic;

    signal stop_flag : boolean := false;

begin
    dut : entity work.vga_output
        generic map (H_POL => '1', V_POL => '1')
        port map (
            clk       => clk,
            rst_n     => rst_n,
            active_in => active_in,
            hsync_in  => hsync_in,
            vsync_in  => vsync_in,
            r_in      => r_in,
            g_in      => g_in,
            b_in      => b_in,
            vga_r     => vga_r,
            vga_g     => vga_g,
            vga_b     => vga_b,
            vga_hsync => vga_hsync,
            vga_vsync => vga_vsync,
            vga_blank => vga_blank,
            vga_sync  => vga_sync
        );

    dut_neg : entity work.vga_output
        generic map (H_POL => '0', V_POL => '0')
        port map (
            clk       => clk,
            rst_n     => rst_n,
            active_in => active_in,
            hsync_in  => hsync_in,
            vsync_in  => vsync_in,
            r_in      => r_in,
            g_in      => g_in,
            b_in      => b_in,
            vga_r     => open,
            vga_g     => open,
            vga_b     => open,
            vga_hsync => n_hsync,
            vga_vsync => n_vsync,
            vga_blank => open,
            vga_sync  => open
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
        variable e_r, e_g, e_b : color_ch_t := (others => '0');
        variable e_a, e_h, e_v : std_logic  := '0';

        procedure check_outputs is
        begin
            assert (vga_r = e_r) and (vga_g = e_g) and (vga_b = e_b) severity error;
            assert vga_blank = e_a severity error;
            assert vga_hsync = e_h severity error;
            assert vga_vsync = e_v severity error;
            assert vga_sync = '0'  severity error;
        end procedure;

        procedure check_reset is
        begin
            assert (vga_r = BLACK) and (vga_g = BLACK) and (vga_b = BLACK) severity error;
            assert vga_blank = '0' severity error;
            assert (vga_hsync = '0') and (vga_vsync = '0') severity error;
            assert (n_hsync = '1') and (n_vsync = '1') severity error;
            assert vga_sync = '0' severity error;
        end procedure;

    begin
        r_in      <= (others => '1');
        active_in <= '1';
        hsync_in  <= '1';
        vsync_in  <= '1';
        wait for 4 * T_CLK + 3 ns;
        check_reset;

        wait until falling_edge(clk);
        rst_n <= '1';
        for i in 0 to 999 loop
            r_in <= std_logic_vector(to_unsigned((i * 37) mod 1024, 10));
            g_in <= std_logic_vector(to_unsigned((i * 101 + 5) mod 1024, 10));
            b_in <= std_logic_vector(to_unsigned(1023 - ((i * 13) mod 1024), 10));
            if ((i mod 7) < 5)        then active_in <= '1'; else active_in <= '0'; end if;
            if ((i mod 11) < 3)       then hsync_in  <= '1'; else hsync_in  <= '0'; end if;
            if (((i / 50) mod 2) = 1) then vsync_in  <= '1'; else vsync_in  <= '0'; end if;
            wait for 1 ns;

            if (i > 0) then
                check_outputs;
            end if;

            e_a := active_in;
            e_h := hsync_in;
            e_v := vsync_in;
            if (active_in = '1') then
                e_r := r_in;
                e_g := g_in;
                e_b := b_in;
            else
                e_r := BLACK;
                e_g := BLACK;
                e_b := BLACK;
            end if;

            wait until rising_edge(clk);
            wait for 1 ns;
            check_outputs;

            wait until falling_edge(clk);
        end loop;

        r_in      <= (others => '1');
        g_in      <= (others => '1');
        b_in      <= (others => '1');
        active_in <= '1';
        hsync_in  <= '1';
        vsync_in  <= '1';
        wait until rising_edge(clk);
        wait for T_CLK / 4;
        assert vga_r = r_in severity error;
        rst_n <= '0';
        wait for 1 ns;
        check_reset;

        stop_flag <= true;
        wait;
    end process stim;
end architecture sim;
