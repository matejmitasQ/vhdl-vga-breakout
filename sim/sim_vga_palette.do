# +---------------------------------------------------------------------+
# | sim_vga_palette.do - test palety barev                              |
# |     do sim_vga_palette.do                                           |
# | Chyba = cervene "** Error: Assertion violation" v konzoli.        |
# +---------------------------------------------------------------------+

# prelozi vsechny soubory ve spravnem poradi (nezavisle na projektu)
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

vsim -t ps work.tb_vga_palette_lut

add wave -radix unsigned /tb_vga_palette_lut/color_idx
add wave -radix unsigned /tb_vga_palette_lut/r
add wave -radix unsigned /tb_vga_palette_lut/g
add wave -radix unsigned /tb_vga_palette_lut/b
run -all
wave zoom full
