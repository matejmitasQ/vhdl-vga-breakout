library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;

entity vga_toplevel is
    generic (
        PIX_FREQ : INTEGER               := 40000000;
        H_PIXELS : UNSIGNED(11 DOWNTO 0) := TO_UNSIGNED(800, 12);
        H_FP     : UNSIGNED(9 DOWNTO 0)  := TO_UNSIGNED(40, 10);
        H_PULSE  : UNSIGNED(9 DOWNTO 0)  := TO_UNSIGNED(128, 10);
        H_BP     : UNSIGNED(11 DOWNTO 0) := TO_UNSIGNED(88, 12);
        H_POL    : STD_LOGIC             := '1';
        V_PIXELS : UNSIGNED(11 DOWNTO 0) := TO_UNSIGNED(600, 12);
        V_FP     : UNSIGNED(5 DOWNTO 0)  := TO_UNSIGNED(1, 6);
        V_PULSE  : UNSIGNED(5 DOWNTO 0)  := TO_UNSIGNED(4, 6);
        V_BP     : UNSIGNED(11 DOWNTO 0) := TO_UNSIGNED(23, 12);
        V_POL    : STD_LOGIC             := '1'
    );
    port (
        clk                  : in  std_logic;
        reset_n              : in  std_logic;
        start_color          : in  std_logic_vector(3 downto 0);
        stripe_size          : in  std_logic_vector(1 downto 0);
        vga_clk              : out std_logic;
        vga_vsync, vga_hsync : out std_logic;
        vga_r, vga_g, vga_b  : out std_logic_vector(9 downto 0);
        vga_sync             : out std_logic;
        vga_blank            : out std_logic;
        btn_left_n           : in  std_logic;
        btn_right_n          : in  std_logic
    );
end;

architecture rtl of vga_toplevel is
    component vga_pll is
        port (
            areset : in  std_logic := '0';
            inclk0 : in  std_logic := '0';
            c0     : out std_logic;
            c1     : out std_logic;
            locked : out std_logic
        );
    end component;

    signal pix_clk    : std_logic;
    signal pll_areset : std_logic;
    signal pll_locked : std_logic;
    signal arst_n     : std_logic;
    signal rst_n      : std_logic;

    signal x, y         : coord_t;
    signal active       : std_logic;
    signal hsync, vsync : std_logic;
    signal frame_tick   : std_logic;

    signal stripe_idx : color_idx_t;
    signal game_en    : std_logic;
    signal game_idx   : color_idx_t;
    signal pix_idx    : color_idx_t;
    signal pix_r      : color_ch_t;
    signal pix_g      : color_ch_t;
    signal pix_b      : color_ch_t;

begin
    pll_areset <= not reset_n;

    u_pll : vga_pll
        port map (
            areset => pll_areset,
            inclk0 => clk,
            c0     => pix_clk,
            c1     => vga_clk,
            locked => pll_locked
        );

    arst_n <= reset_n and pll_locked;

    u_reset : entity work.vga_reset_sync
        port map (
            clk       => pix_clk,
            arst_n    => arst_n,
            rst_n_out => rst_n
        );

    u_timing : entity work.vga_timing
        generic map (
            H_PIXELS => H_PIXELS,
            H_FP     => H_FP,
            H_PULSE  => H_PULSE,
            H_BP     => H_BP,
            H_POL    => H_POL,
            V_PIXELS => V_PIXELS,
            V_FP     => V_FP,
            V_PULSE  => V_PULSE,
            V_BP     => V_BP,
            V_POL    => V_POL
        )
        port map (
            clk        => pix_clk,
            rst_n      => rst_n,
            x          => x,
            y          => y,
            active     => active,
            hsync      => hsync,
            vsync      => vsync,
            frame_tick => frame_tick
        );

    u_stripes : entity work.vga_stripe_gen
        port map (
            x           => x,
            start_color => start_color,
            stripe_size => stripe_size,
            color_idx   => stripe_idx
        );

    u_game : entity work.game_toplevel
        port map (
            clk         => pix_clk,
            rst_n       => rst_n,
            btn_left_n  => btn_left_n,
            btn_right_n => btn_right_n,
            frame_tick  => frame_tick,
            x           => x,
            y           => y,
            en          => game_en,
            color_idx   => game_idx
        );

    pix_idx <= game_idx when (game_en = '1') else "0000";

    u_palette : entity work.vga_palette_lut
        port map (
            color_idx => pix_idx,
            r         => pix_r,
            g         => pix_g,
            b         => pix_b
        );

    u_output : entity work.vga_output
        generic map (H_POL => H_POL, V_POL => V_POL)
        port map (
            clk       => pix_clk,
            rst_n     => rst_n,
            active_in => active,
            hsync_in  => hsync,
            vsync_in  => vsync,
            r_in      => pix_r,
            g_in      => pix_g,
            b_in      => pix_b,
            vga_r     => vga_r,
            vga_g     => vga_g,
            vga_b     => vga_b,
            vga_hsync => vga_hsync,
            vga_vsync => vga_vsync,
            vga_blank => vga_blank,
            vga_sync  => vga_sync
        );
end architecture rtl;
