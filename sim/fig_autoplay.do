# +---------------------------------------------------------------------+
# | fig_autoplay.do - automaticky hrac (tb_game_autoplay)               |
# |     do sim/fig_autoplay.do                                          |
# | Palka sleduje micek, hra bezi dokud nezmizi vsech 60 cihel.         |
# | n_bricks klesa po schodech 60 -> 1, pak nova sada (60).             |
# | Chyba = cervene "** Error: Assertion violation" v konzoli.          |
# | Ve vlnach: frame = pocet odehranych snimku, clears = 1 -> uspech.   |
# +---------------------------------------------------------------------+
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }
vsim -t ps work.tb_game_autoplay
config wave -signalnamewidth 1

add wave -format analog-step -height 120 -min 0 -max 60  -radix unsigned -label n_bricks /tb_game_autoplay/n_bricks
add wave -format analog-step -height 80  -min 0 -max 800 -radix unsigned -label ball_x   /tb_game_autoplay/ball_x
add wave -format analog-step -height 80  -min 0 -max 600 -radix unsigned -label ball_y   /tb_game_autoplay/ball_y
add wave -format analog-step -height 60  -min 0 -max 680 -radix unsigned -label pad_x    /tb_game_autoplay/pad_x
add wave -radix unsigned -label frame  /tb_game_autoplay/frame
add wave -radix unsigned -label clears /tb_game_autoplay/clears

run -all
wave zoom full
