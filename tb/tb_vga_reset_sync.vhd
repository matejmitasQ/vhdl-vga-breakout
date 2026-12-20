library ieee;
use ieee.std_logic_1164.all;

entity tb_vga_reset_sync is
end entity tb_vga_reset_sync;

architecture sim of tb_vga_reset_sync is
    constant T_CLK : time := 25 ns;

    signal clk       : std_logic := '0';
    signal arst_n    : std_logic := '0';
    signal rst_n_out : std_logic;
    signal stop_flag : boolean   := false;

begin
    dut : entity work.vga_reset_sync
        port map (
            clk       => clk,
            arst_n    => arst_n,
            rst_n_out => rst_n_out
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
        procedure step is
        begin
            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

        procedure release is
        begin
            wait until falling_edge(clk);
            arst_n <= '1';
            step;
            assert rst_n_out = '0' severity error;
            step;
            assert rst_n_out = '1' severity error;
            for i in 1 to 10 loop
                step;
                assert rst_n_out = '1' severity error;
            end loop;
        end procedure;

    begin
        wait for 5 * T_CLK;
        assert rst_n_out = '0' severity error;
        release;

        wait until rising_edge(clk);
        wait for T_CLK / 4;
        arst_n <= '0';
        wait for 1 ns;
        assert rst_n_out = '0' severity error;
        for i in 1 to 5 loop
            step;
            assert rst_n_out = '0' severity error;
        end loop;
        release;

        wait until rising_edge(clk);
        wait for 3 ns;
        arst_n <= '0';
        wait for 2 ns;
        assert rst_n_out = '0' severity error;
        arst_n <= '1';
        step;
        assert rst_n_out = '0' severity error;
        step;
        assert rst_n_out = '1' severity error;

        stop_flag <= true;
        wait;
    end process stim;
end architecture sim;
