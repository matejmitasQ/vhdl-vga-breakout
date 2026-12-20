library ieee;
use ieee.std_logic_1164.all;
use work.vga_pkg.all;

entity vga_palette_lut is
    port (
        color_idx : in  color_idx_t;
        r         : out color_ch_t;
        g         : out color_ch_t;
        b         : out color_ch_t
    );
end entity vga_palette_lut;

architecture rtl of vga_palette_lut is
    constant C_ZERO : color_ch_t := "0000000000";
    constant C_HALF : color_ch_t := "0111111111";
    constant C_SILV : color_ch_t := "1100000000";
    constant C_FULL : color_ch_t := "1111111111";

begin
    process (color_idx)
    begin
        case color_idx is
            when "0000" => r <= C_ZERO; g <= C_ZERO; b <= C_ZERO;
            when "0001" => r <= C_FULL; g <= C_ZERO; b <= C_ZERO;
            when "0010" => r <= C_ZERO; g <= C_FULL; b <= C_ZERO;
            when "0011" => r <= C_FULL; g <= C_FULL; b <= C_ZERO;
            when "0100" => r <= C_ZERO; g <= C_ZERO; b <= C_FULL;
            when "0101" => r <= C_FULL; g <= C_ZERO; b <= C_FULL;
            when "0110" => r <= C_ZERO; g <= C_FULL; b <= C_FULL;
            when "0111" => r <= C_FULL; g <= C_FULL; b <= C_FULL;
            when "1000" => r <= C_HALF; g <= C_ZERO; b <= C_ZERO;
            when "1001" => r <= C_ZERO; g <= C_HALF; b <= C_ZERO;
            when "1010" => r <= C_ZERO; g <= C_ZERO; b <= C_HALF;
            when "1011" => r <= C_FULL; g <= C_HALF; b <= C_ZERO;
            when "1100" => r <= C_ZERO; g <= C_HALF; b <= C_HALF;
            when "1101" => r <= C_FULL; g <= C_ZERO; b <= C_HALF;
            when "1110" => r <= C_HALF; g <= C_HALF; b <= C_HALF;
            when others => r <= C_SILV; g <= C_SILV; b <= C_SILV;
        end case;
    end process;
end architecture rtl;
