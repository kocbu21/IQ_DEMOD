#------------------------------------------------------------
# System clock : 125 MHz on K17
#------------------------------------------------------------
set_property IOSTANDARD LVCMOS33 [get_ports i_sysclk]
set_property PACKAGE_PIN K17     [get_ports i_sysclk]
create_clock -period 8.000 -name sysclk -waveform {0.000 4.000} [get_ports i_sysclk]

#------------------------------------------------------------
# Reset switch (SW0)
#------------------------------------------------------------
set_property IOSTANDARD LVCMOS33 [get_ports i_rst_n_sw]
set_property PACKAGE_PIN G15     [get_ports i_rst_n_sw]

#------------------------------------------------------------
# Method select switches (SW1 , SW2)
#   i_method_sw == 2'b00 -> PFT
#   i_method_sw == 2'b01 -> EWRT
#   i_method_sw == 2'b10 -> CFFT
#   i_method_sw == 2'b11 -> HTM
#------------------------------------------------------------
set_property IOSTANDARD LVCMOS33 [get_ports {i_method_sw[0]}]
set_property PACKAGE_PIN P15     [get_ports {i_method_sw[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_method_sw[1]}]
set_property PACKAGE_PIN W13     [get_ports {i_method_sw[1]}]

#------------------------------------------------------------
# Status LEDs
#------------------------------------------------------------
set_property IOSTANDARD LVCMOS33 [get_ports {o_led[0]}]
set_property PACKAGE_PIN M14     [get_ports {o_led[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_led[1]}]
set_property PACKAGE_PIN M15     [get_ports {o_led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_led[2]}]
set_property PACKAGE_PIN G14     [get_ports {o_led[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_led[3]}]
set_property PACKAGE_PIN D18     [get_ports {o_led[3]}]

#------------------------------------------------------------
# Generated clock : 125 MHz / 7812 = 16002.56 Hz   
#------------------------------------------------------------
create_generated_clock -name clk_16k \
    -source [get_pins -hierarchical -filter {NAME =~ */bufg_clk16k/I}] \
    -divide_by 7812 \
    [get_pins -hierarchical -filter {NAME =~ */bufg_clk16k/O}]
set_false_path -from [get_ports i_rst_n_sw]
set_false_path -from [get_ports {i_method_sw[*]}]
set_false_path -to   [get_ports {o_led[*]}]

#------------------------------------------------------------
# Bitstream secenekleri
#------------------------------------------------------------
set_property BITSTREAM.GENERAL.COMPRESS     TRUE       [current_design]
set_property CFGBVS                         VCCO       [current_design]
set_property CONFIG_VOLTAGE                 3.3        [current_design]
