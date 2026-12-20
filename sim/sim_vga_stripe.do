# +---------------------------------------------------------------------+
# | sim_vga_stripe.do - test generatoru pruhu (vga_stripe_gen)          |
# |     do sim_vga_stripe.do                                            |
# +---------------------------------------------------------------------+

# prelozi vsechny soubory ve spravnem poradi (nezavisle na projektu)
if {[file exists sim/compile.do]} { do sim/compile.do } else { do compile.do }

vsim -t ps work.tb_vga_stripe_gen
add wave -r /*
run -all
wave zoom full
