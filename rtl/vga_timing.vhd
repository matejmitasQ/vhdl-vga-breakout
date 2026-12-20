library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;

entity vga_timing is
    generic (
        H_PIXELS : unsigned(11 downto 0) := to_unsigned(800, 12);
        H_FP     : unsigned(9 downto 0)  := to_unsigned(40, 10);
        H_PULSE  : unsigned(9 downto 0)  := to_unsigned(128, 10);
        H_BP     : unsigned(11 downto 0) := to_unsigned(88, 12);
        H_POL    : std_logic             := '1';
        V_PIXELS : unsigned(11 downto 0) := to_unsigned(600, 12);
        V_FP     : unsigned(5 downto 0)  := to_unsigned(1, 6);
        V_PULSE  : unsigned(5 downto 0)  := to_unsigned(4, 6);
        V_BP     : unsigned(11 downto 0) := to_unsigned(23, 12);
        V_POL    : std_logic             := '1'
    );
    port (
        clk        : in  std_logic;
        rst_n      : in  std_logic;
        x          : out coord_t;
        y          : out coord_t;
        active     : out std_logic;
        hsync      : out std_logic;
        vsync      : out std_logic;
        frame_tick : out std_logic
    );
end entity vga_timing;

architecture rtl of vga_timing is
    constant H_SYNC_START : coord_t := H_PIXELS + resize(H_FP, COORD_W);
    constant H_SYNC_END   : coord_t := H_SYNC_START + resize(H_PULSE, COORD_W);
    constant H_TOTAL      : coord_t := H_SYNC_END + H_BP;

    constant V_SYNC_START : coord_t := V_PIXELS + resize(V_FP, COORD_W);
    constant V_SYNC_END   : coord_t := V_SYNC_START + resize(V_PULSE, COORD_W);
    constant V_TOTAL      : coord_t := V_SYNC_END + V_BP;

    signal h_cnt : coord_t;
    signal v_cnt : coord_t;

begin
    counters : process (rst_n, clk)
    begin
        if (rst_n = '0') then
            h_cnt <= (others => '0');
            v_cnt <= (others => '0');
        elsif rising_edge(clk) then
            if (h_cnt = H_TOTAL - 1) then
                h_cnt <= (others => '0');
                if (v_cnt = V_TOTAL - 1) then
                    v_cnt <= (others => '0');
                else
                    v_cnt <= v_cnt + 1;
                end if;
            else
                h_cnt <= h_cnt + 1;
            end if;
        end if;
    end process counters;

    outputs : process (rst_n, clk)
    begin
        if (rst_n = '0') then
            x          <= (others => '0');
            y          <= (others => '0');
            active     <= '0';
            hsync      <= not H_POL;
            vsync      <= not V_POL;
            frame_tick <= '0';
        elsif rising_edge(clk) then
            x <= h_cnt;
            y <= v_cnt;

            if (h_cnt < H_PIXELS) and (v_cnt < V_PIXELS) then
                active <= '1';
            else
                active <= '0';
            end if;

            if (h_cnt >= H_SYNC_START) and (h_cnt < H_SYNC_END) then
                hsync <= H_POL;
            else
                hsync <= not H_POL;
            end if;

            if (h_cnt = 0) and (v_cnt = V_PIXELS) then
                frame_tick <= '1';
            else
                frame_tick <= '0';
            end if;

            if (v_cnt >= V_SYNC_START) and (v_cnt < V_SYNC_END) then
                vsync <= V_POL;
            else
                vsync <= not V_POL;
            end if;
        end if;
    end process outputs;
end architecture rtl;
