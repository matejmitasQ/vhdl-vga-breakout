# +---------------------------------------------------------------------+
# | fig_game.do - obrazek do zpravy: pohyb micku a palky                |
# |     do sim/fig_game.do                                              |
# | Analogove prubehy z prvni casti tb_game_logic (test T2): micek      |
# | leti vpravo nahoru, odrazi se od prave a horni steny, propadne      |
# | pod palku a hra zacne znovu.                                        |
# +---------------------------------------------------------------------+
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }
vsim -t ps work.tb_game_logic
config wave -signalnamewidth 1

add wave -format analog-step -height 110 -min 0 -max 800 -radix unsigned -label ball_x /tb_game_logic/ball_x
add wave -format analog-step -height 110 -min 0 -max 600 -radix unsigned -label ball_y /tb_game_logic/ball_y
add wave -format analog-step -height 60  -min 0 -max 680 -radix unsigned -label pad_x  /tb_game_logic/pad_x

run -all
wave zoom range 0us 34us
