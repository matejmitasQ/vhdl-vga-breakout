# +---------------------------------------------------------------------+
# | sim_game_logic.do - test pravidel hry                               |
# |     do sim_game_logic.do                                            |
# | Chyba = cervene "** Error: Assertion violation" v konzoli.        |
# +---------------------------------------------------------------------+

# prelozi vsechny soubory ve spravnem poradi (nezavisle na projektu)
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

vsim -t ps work.tb_game_logic

add wave -divider "Rizeni"
add wave /tb_game_logic/clk
add wave /tb_game_logic/rst_n
add wave /tb_game_logic/frame_tick
add wave /tb_game_logic/btn_left_n
add wave /tb_game_logic/btn_right_n
add wave /tb_game_logic/hit
add wave /tb_game_logic/hit_idx
add wave -divider "Stav hry"
add wave /tb_game_logic/pad_x
add wave /tb_game_logic/ball_x
add wave /tb_game_logic/ball_y
add wave /tb_game_logic/dut/ball_left
add wave /tb_game_logic/dut/ball_up
add wave /tb_game_logic/dut/hit_pend
add wave -radix hexadecimal /tb_game_logic/bricks
run -all
wave zoom full
