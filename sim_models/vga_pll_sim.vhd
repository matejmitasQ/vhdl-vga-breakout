library ieee;
use ieee.std_logic_1164.all;

entity vga_pll is
    generic (
        T_OUT     : time := 25 ns;
        LOCK_TIME : time := 1 us
    );
    port (
        areset : in  std_logic := '0';
        inclk0 : in  std_logic := '0';
        c0     : out std_logic;
        c1     : out std_logic;
        locked : out std_logic
    );
end entity vga_pll;

architecture sim of vga_pll is
    signal clk_int : std_logic := '0';
begin
    clk_int <= not clk_int after T_OUT / 2;

    c0 <= clk_int;
    c1 <= transport clk_int after (T_OUT * 300) / 360;

    lock_proc : process
    begin
        locked <= '0';
        if (areset /= '0') then
            wait until areset = '0';
        end if;
        wait for LOCK_TIME;
        locked <= '1';
        wait until areset = '1';
    end process lock_proc;
end architecture sim;
