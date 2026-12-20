# +---------------------------------------------------------------------+
# | sim_game_draw.do - test kresleni hry                                |
# |     do sim_game_draw.do                                             |
# | Chyba = cervene "** Error: Assertion violation" v konzoli.        |
# +---------------------------------------------------------------------+

# prelozi vsechny soubory ve spravnem poradi (nezavisle na projektu)
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

vsim -t ps work.tb_game_draw

add wave -divider "Bod"
add wave -radix unsigned /tb_game_draw/x
add wave -radix unsigned /tb_game_draw/y
add wave -divider "Stav hry"
add wave /tb_game_draw/pad_x
add wave /tb_game_draw/ball_x
add wave /tb_game_draw/ball_y
add wave -radix hexadecimal /tb_game_draw/bricks
add wave -divider "Vystupy"
add wave /tb_game_draw/en
add wave -radix unsigned /tb_game_draw/color_idx
add wave /tb_game_draw/hit
add wave /tb_game_draw/hit_idx
run -all
wave zoom full
