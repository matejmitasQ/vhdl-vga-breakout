# +---------------------------------------------------------------------+
# | sim_vga_toplevel.do - simulace celeho systemu (vga_toplevel)        |
# |     do sim_vga_toplevel.do                                          |
# |                                                                     |
# | Simuluje se cca 35 ms (2 snimky), trva to desitky sekund.           |
# | Vysledek: sim/frame.ppm = jeden cely snimek.                        |
# | Ocekavany obraz: hra Breakout - 5 rad cihel, micek uprostred         |
# | a palka dole, v pozadi barevne pruhy po 16 px.                      |
# |                                                                     |
# | Na konci se objevi "Failure: Assertion violation" - to je ZAMERNE.|
# +---------------------------------------------------------------------+

# prelozi vsechny soubory ve spravnem poradi (nezavisle na projektu)
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

# po zamernem "Failure" na konci simulace pokracuj ve skriptu (zoom)
onbreak {resume}

vsim -t ps work.tb_vga_toplevel

add wave -divider "Vstupy"
add wave /tb_vga_toplevel/clk
add wave /tb_vga_toplevel/reset_n
add wave /tb_vga_toplevel/start_color
add wave /tb_vga_toplevel/stripe_size
add wave /tb_vga_toplevel/btn_left_n
add wave /tb_vga_toplevel/btn_right_n

add wave -divider "Hodiny a reset uvnitr"
add wave /tb_vga_toplevel/dut/pix_clk
add wave /tb_vga_toplevel/dut/pll_locked
add wave /tb_vga_toplevel/dut/rst_n

add wave -divider "Casovani (vga_timing)"
add wave -radix unsigned /tb_vga_toplevel/dut/x
add wave -radix unsigned /tb_vga_toplevel/dut/y
add wave /tb_vga_toplevel/dut/active

add wave -divider "Hra"
add wave /tb_vga_toplevel/dut/frame_tick
add wave -radix unsigned /tb_vga_toplevel/dut/u_game/pad_x
add wave -radix unsigned /tb_vga_toplevel/dut/u_game/ball_x
add wave -radix unsigned /tb_vga_toplevel/dut/u_game/ball_y
add wave /tb_vga_toplevel/dut/u_game/hit

add wave -divider "Vyber barvy"
add wave -radix unsigned /tb_vga_toplevel/dut/stripe_idx
add wave /tb_vga_toplevel/dut/game_en
add wave -radix unsigned /tb_vga_toplevel/dut/game_idx
add wave -radix unsigned /tb_vga_toplevel/dut/pix_idx

add wave -divider "Vystupy na piny"
add wave /tb_vga_toplevel/vga_clk
add wave /tb_vga_toplevel/vga_hsync
add wave /tb_vga_toplevel/vga_vsync
add wave /tb_vga_toplevel/vga_blank
add wave -radix hexadecimal /tb_vga_toplevel/vga_r
add wave -radix hexadecimal /tb_vga_toplevel/vga_g
add wave -radix hexadecimal /tb_vga_toplevel/vga_b

run -all
wave zoom range 0 100us
