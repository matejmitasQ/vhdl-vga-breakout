# +---------------------------------------------------------------------+
# | sim_vga_reset_sync.do - test synchronizace resetu                   |
# |     do sim_vga_reset_sync.do                                        |
# | Chyba = cervene "** Error: Assertion violation" v konzoli.        |
# +---------------------------------------------------------------------+

# prelozi vsechny soubory ve spravnem poradi (nezavisle na projektu)
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

vsim -t ps work.tb_vga_reset_sync

add wave /tb_vga_reset_sync/clk
add wave /tb_vga_reset_sync/arst_n
add wave /tb_vga_reset_sync/dut/sync_ff
add wave /tb_vga_reset_sync/rst_n_out
run -all
wave zoom full
