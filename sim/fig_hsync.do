# +---------------------------------------------------------------------+
# | fig_hsync.do - obrazek do zpravy: detail jednoho radku              |
# |     do sim/fig_hsync.do                                             |
# | Ukazuje konec viditelne casti, sync pulz (128 taktu = 3,2 us)       |
# | a periodu radku (1056 taktu = 26,4 us).                             |
# +---------------------------------------------------------------------+
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }
vsim -t ps work.tb_vga_timing
config wave -signalnamewidth 1

add wave -radix unsigned -label h_cnt /tb_vga_timing/dut/h_cnt
add wave -label active /tb_vga_timing/active
add wave -label hsync  /tb_vga_timing/hsync

run 60 us
wave zoom range 18us 50us

# kurzory: nabeh hsync, sestup hsync, nabeh v dalsim radku
# (pokud by tyto prikazy hlasily chybu, kurzory pridej rucne - obrazek je hotovy i bez nich)
wave cursor add -time 21112500ps
wave cursor add -time 24312500ps
wave cursor add -time 47512500ps
