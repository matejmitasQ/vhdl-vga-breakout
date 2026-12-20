# +---------------------------------------------------------------------+
# | sim_vga_output.do - test vystupnich registru                        |
# |     do sim_vga_output.do                                            |
# | Chyba = cervene "** Error: Assertion violation" v konzoli.        |
# +---------------------------------------------------------------------+

# prelozi vsechny soubory ve spravnem poradi (nezavisle na projektu)
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

vsim -t ps work.tb_vga_output

add wave -divider "Vstupy"
add wave /tb_vga_output/clk
add wave /tb_vga_output/rst_n
add wave /tb_vga_output/active_in
add wave /tb_vga_output/hsync_in
add wave /tb_vga_output/vsync_in
add wave -radix unsigned /tb_vga_output/r_in
add wave -divider "Vystupy"
add wave /tb_vga_output/vga_blank
add wave /tb_vga_output/vga_hsync
add wave /tb_vga_output/vga_vsync
add wave -radix unsigned /tb_vga_output/vga_r
add wave /tb_vga_output/n_hsync
run -all
wave zoom full
