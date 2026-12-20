library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_pkg.all;

entity tb_vga_stripe_gen is
end entity tb_vga_stripe_gen;

architecture sim of tb_vga_stripe_gen is
    signal x           : coord_t                      := (others => '0');
    signal start_color : std_logic_vector(3 downto 0) := "0000";
    signal stripe_size : std_logic_vector(1 downto 0) := "00";
    signal color_idx   : color_idx_t;
begin
    dut : entity work.vga_stripe_gen
        port map (
            x           => x,
            start_color => start_color,
            stripe_size => stripe_size,
            color_idx   => color_idx
        );

    stim : process
        variable width : natural;
    begin
        for ss in 0 to 3 loop
            width := 4 * 2**ss;
            for sc in 0 to 15 loop
                for px in 0 to 799 loop
                    stripe_size <= std_logic_vector(to_unsigned(ss, 2));
                    start_color <= std_logic_vector(to_unsigned(sc, 4));
                    x           <= to_unsigned(px, COORD_W);
                    wait for 1 ns;
                    assert to_integer(unsigned(color_idx)) = (sc + px / width) mod 16
                        severity error;
                end loop;
            end loop;
        end loop;
        wait;
    end process stim;
end architecture sim;
