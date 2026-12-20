library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;

entity vga_stripe_gen is
    port (
        x           : in  coord_t;
        start_color : in  std_logic_vector(3 downto 0);
        stripe_size : in  std_logic_vector(1 downto 0);
        color_idx   : out color_idx_t
    );
end entity vga_stripe_gen;

architecture rtl of vga_stripe_gen is
begin
    process (x, start_color, stripe_size)
        variable stripe_num : unsigned(3 downto 0);
    begin
        case stripe_size is
            when "00"   => stripe_num := x(5 downto 2);
            when "01"   => stripe_num := x(6 downto 3);
            when "10"   => stripe_num := x(7 downto 4);
            when others => stripe_num := x(8 downto 5);
        end case;

        color_idx <= std_logic_vector(unsigned(start_color) + stripe_num);
    end process;
end architecture rtl;
