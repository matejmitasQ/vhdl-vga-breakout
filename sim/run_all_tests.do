# +---------------------------------------------------------------------+
# | run_all_tests.do - spusti VSECHNY samokontrolni testbenche za sebou |
# |     do run_all_tests.do                                             |
# |                                                                     |
# | Bez vln (rychlejsi). Testy nic nevypisuji: chyba = cervene         |
# | "** Error: Assertion violation", souhrn "Errors: N" po kazdem testu.|
# | tb_vga_toplevel tu neni (pomaly) - spoust sim_vga_toplevel.do.     |
# | Nejdele trva tb_vga_timing (cca 50 ms simulace).                    |
# +---------------------------------------------------------------------+

if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

set testy {
    tb_vga_reset_sync
    tb_vga_palette_lut
    tb_vga_output
    tb_vga_stripe_gen
    tb_game_draw
    tb_game_logic
    tb_vga_timing
    tb_game_autoplay
}

foreach tb $testy {
    echo "================ $tb ================"
    vsim -t ps -quiet work.$tb
    run -all
    quit -sim
}
echo "run_all_tests.do: hotovo - po kazdem testu ma byt Errors: 0"
