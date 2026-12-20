# +---------------------------------------------------------------------+
# | fig_vga_clk.do - obrazek do zpravy: posun VGA_CLK o -60 stupnu      |
# |     do sim/fig_vga_clk.do                                           |
# | Detail okamziku, kdy na radku 64 zacina prvni cervena cihla         |
# | (bod x = 16): vga_r se zmeni na hrane pix_clk, ADV7123 data          |
# | prevezme az nabeznou hranou vga_clk o 20,8 ns pozdeji.              |
# | Kurzory: hrana vga_clk / zmena dat / dalsi hrana vga_clk.           |
# +---------------------------------------------------------------------+
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }
vsim -t ps work.tb_vga_clk
config wave -signalnamewidth 1

add wave -label pix_clk /tb_vga_clk/dut/pix_clk
add wave -label vga_clk /tb_vga_clk/vga_clk
add wave -radix hexadecimal -label vga_r /tb_vga_clk/vga_r
add wave -label vga_blank /tb_vga_clk/vga_blank

run 1693us
wave zoom range 1691.23us 1691.36us

# kurzory (kdyby hlasily chybu, pridej je rucne - obrazek uz je hotovy)
wave cursor add -time 1691283.333ns
wave cursor add -time 1691287.5ns
wave cursor add -time 1691308.333ns
