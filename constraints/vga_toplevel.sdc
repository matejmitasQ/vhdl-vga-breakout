# vga_toplevel.sdc - casova omezeni pro Quartus (TimeQuest)
# Vstupni hodiny z krystalu 50 MHz
create_clock -name clk_50 -period 20.000 [get_ports {clk}]
# Hodiny z PLL (40 MHz) si Quartus odvodi sam
derive_pll_clocks
derive_clock_uncertainty
# Prepinace, tlacitka a reset meni clovek - asynchronni vuci hodinam
set_false_path -from [get_ports {reset_n start_color[*] stripe_size[*] btn_left_n btn_right_n}]
