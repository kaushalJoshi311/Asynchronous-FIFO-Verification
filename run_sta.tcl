# ============================================================
# Async FIFO - OpenSTA Timing Analysis
# ============================================================

# Sky130 timing library
read_liberty /home/kaushal272/.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# Sky130 gate-level netlist
read_verilog synthesis/async_fifo_sky130.v

# Link design
link_design async_fifo

# Read timing constraints
read_sdc sta/async_fifo.sdc

# Show clocks
report_clock_properties

# Setup timing
report_checks -path_delay max -fields {slew cap input_pin} -digits 3

# Hold timing
report_checks -path_delay min -fields {slew cap input_pin} -digits 3

exit
