# +---------------------------------------------------------------------+
# | compile.do - prelozi vsechny VHDL soubory ve SPRAVNEM PORADI        |
# |     do sim/compile.do      (spousti ho i sim_vga_*.do skripty)       |
# |                                                                     |
# | Poradi je dulezite: nejdriv balicky (vga_pkg, game_pkg), pak bloky, |
# | ktere nic dalsiho nepouzivaji, a top-level az na konci. Pri spatnem |
# | poradi hlasi ModelSim "Unknown identifier color_idx_t" nebo         |
# | "work.vga_timing not found", i kdyz je kod v poradku.               |
# +---------------------------------------------------------------------+

# koren projektu: spousti se bud z vhdl_VGA, nebo z vhdl_VGA/sim
# ([info script] v ModelSimu u vnorenych do skriptu vraci nespolehlive cesty)
if {[file exists rtl/vga_pkg.vhd]} {
    set R [pwd]
} elseif {[file exists ../rtl/vga_pkg.vhd]} {
    set R [file normalize ..]
} else {
    error "compile.do: nejdriv cd do slozky projektu, napr. cd C:/Users/matys/Desktop/vhdl_VGA"
}

# knihovna work je vzdy v koreni projektu (stejna jako v ModelSim projektu)
if {![file exists $R/work]} { vlib $R/work }
vmap work $R/work

set soubory {
    rtl/vga_pkg.vhd
    rtl/game_pkg.vhd
    rtl/vga_reset_sync.vhd
    rtl/vga_timing.vhd
    rtl/vga_stripe_gen.vhd
    rtl/vga_palette_lut.vhd
    rtl/vga_output.vhd
    rtl/game_draw.vhd
    rtl/game_logic.vhd
    rtl/game_toplevel.vhd
    sim_models/vga_pll_sim.vhd
    rtl/vga_toplevel.vhd
    tb/tb_vga_timing.vhd
    tb/tb_vga_stripe_gen.vhd
    tb/tb_vga_toplevel.vhd
    tb/tb_vga_clk.vhd
    tb/tb_game_autoplay.vhd
    tb/tb_vga_reset_sync.vhd
    tb/tb_vga_palette_lut.vhd
    tb/tb_vga_output.vhd
    tb/tb_game_draw.vhd
    tb/tb_game_logic.vhd
}

foreach f $soubory {
    vcom -2002 -work work [file join $R $f]
}
echo "compile.do: vsech [llength $soubory] souboru prelozeno"
