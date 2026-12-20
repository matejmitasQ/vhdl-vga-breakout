library ieee;
use ieee.std_logic_1164.all;
use work.vga_pkg.all;

entity vga_output is
    generic (
        H_POL : std_logic := '1';
        V_POL : std_logic := '1'
    );
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;
        active_in : in  std_logic;
        hsync_in  : in  std_logic;
        vsync_in  : in  std_logic;
        r_in      : in  color_ch_t;
        g_in      : in  color_ch_t;
        b_in      : in  color_ch_t;
        vga_r     : out color_ch_t;
        vga_g     : out color_ch_t;
        vga_b     : out color_ch_t;
        vga_hsync : out std_logic;
        vga_vsync : out std_logic;
        vga_blank : out std_logic;
        vga_sync  : out std_logic
    );
end entity vga_output;

architecture rtl of vga_output is
begin
    process (rst_n, clk)
    begin
        if (rst_n = '0') then
            vga_r     <= (others => '0');
            vga_g     <= (others => '0');
            vga_b     <= (others => '0');
            vga_hsync <= not H_POL;
            vga_vsync <= not V_POL;
            vga_blank <= '0';
        elsif rising_edge(clk) then
            vga_hsync <= hsync_in;
            vga_vsync <= vsync_in;
            vga_blank <= active_in;

            if (active_in = '1') then
                vga_r <= r_in;
                vga_g <= g_in;
                vga_b <= b_in;
            else
                vga_r <= (others => '0');
                vga_g <= (others => '0');
                vga_b <= (others => '0');
            end if;
        end if;
    end process;

    vga_sync <= '0';
end architecture rtl;
