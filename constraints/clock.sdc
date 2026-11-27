create_clock -name core_clk -period 10.000 [get_ports clk]
set_clock_uncertainty 0.200 [get_clocks core_clk]
set_input_delay 1.000 -clock core_clk [all_inputs]
set_output_delay 1.000 -clock core_clk [all_outputs]
