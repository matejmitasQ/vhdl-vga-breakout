# +---------------------------------------------------------------------+
# | sim_vga_timing.do - simulace generatoru casovani (vga_timing)       |
# |     do sim_vga_timing.do                                            |
# | Chyba = cervene "** Error: Assertion violation" v konzoli.        |
# +---------------------------------------------------------------------+

# prelozi vsechny soubory ve spravnem poradi (nezavisle na projektu)
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

# -t ps: perioda 25 ns / 2 = 12.5 ns by se pri rozliseni 1 ns zaokrouhlila
vsim -t ps work.tb_vga_timing

add wave -divider "Hodiny a reset"
add wave /tb_vga_timing/clk
add wave /tb_vga_timing/rst_n

add wave -divider "Citace uvnitr DUT"
add wave -radix unsigned /tb_vga_timing/dut/h_cnt
add wave -radix unsigned /tb_vga_timing/dut/v_cnt

add wave -divider "Vystupy"
add wave -radix unsigned /tb_vga_timing/x
add wave -radix unsigned /tb_vga_timing/y
add wave /tb_vga_timing/active
add wave /tb_vga_timing/hsync
add wave /tb_vga_timing/vsync
add wave /tb_vga_timing/frame_tick

run -all
wave zoom range 0 60us
