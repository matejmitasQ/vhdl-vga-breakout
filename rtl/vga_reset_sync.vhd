library ieee;
use ieee.std_logic_1164.all;

entity vga_reset_sync is
    port (
        clk       : in  std_logic;
        arst_n    : in  std_logic;
        rst_n_out : out std_logic
    );
end entity vga_reset_sync;

architecture rtl of vga_reset_sync is
    signal sync_ff : std_logic_vector(1 downto 0);
begin
    process (arst_n, clk)
    begin
        if (arst_n = '0') then
            sync_ff <= (others => '0');
        elsif rising_edge(clk) then
            sync_ff <= sync_ff(0) & '1';
        end if;
    end process;

    rst_n_out <= sync_ff(1);
end architecture rtl;
