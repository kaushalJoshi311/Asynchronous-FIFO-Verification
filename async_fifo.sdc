# ==========================================
# Async FIFO STA Constraints
# ==========================================

# Write clock: 10 ns period = 100 MHz
create_clock -name wr_clk -period 10.0 [get_ports wr_clk]

# Read clock: 10 ns period = 100 MHz
create_clock -name rd_clk -period 10.0 [get_ports rd_clk]

# Write and read clock domains are asynchronous
set_clock_groups -asynchronous \
    -group [get_clocks wr_clk] \
    -group [get_clocks rd_clk]

# ------------------------------------------
# Write-domain input delays
# ------------------------------------------

set_input_delay 2.0 -clock wr_clk [get_ports wr_en]
set_input_delay 2.0 -clock wr_clk [get_ports wr_data]

# ------------------------------------------
# Read-domain input delays
# ------------------------------------------

set_input_delay 2.0 -clock rd_clk [get_ports rd_en]

# ------------------------------------------
# Output delays
# ------------------------------------------

set_output_delay 2.0 -clock wr_clk [get_ports full]
set_output_delay 2.0 -clock rd_clk [get_ports rd_data]
set_output_delay 2.0 -clock rd_clk [get_ports empty]

# ------------------------------------------
# Reset signals are asynchronous
# Don't use them as normal data timing paths
# ------------------------------------------

set_false_path -from [get_ports wr_rst_n]
set_false_path -from [get_ports rd_rst_n]
