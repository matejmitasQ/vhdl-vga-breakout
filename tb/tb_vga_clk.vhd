library ieee;
use ieee.std_logic_1164.all;

entity tb_vga_clk is
end entity tb_vga_clk;

architecture sim of tb_vga_clk is
    signal clk       : std_logic := '0';
    signal reset_n   : std_logic := '0';
    signal vga_clk   : std_logic;
    signal vga_hsync : std_logic;
    signal vga_vsync : std_logic;
    signal vga_sync  : std_logic;
    signal vga_blank : std_logic;
    signal vga_r     : std_logic_vector(9 downto 0);
    signal vga_g     : std_logic_vector(9 downto 0);
    signal vga_b     : std_logic_vector(9 downto 0);
begin
    dut : entity work.vga_toplevel
        port map (
            clk         => clk,
            reset_n     => reset_n,
            start_color => "0000",
            stripe_size => "10",
            vga_clk     => vga_clk,
            vga_vsync   => vga_vsync,
            vga_hsync   => vga_hsync,
            vga_r       => vga_r,
            vga_g       => vga_g,
            vga_b       => vga_b,
            vga_sync    => vga_sync,
            vga_blank   => vga_blank,
            btn_left_n  => '1',
            btn_right_n => '1'
        );

    clk     <= not clk after 10 ns;
    reset_n <= '0', '1' after 200 ns;
end architecture sim;
