# ============================================================
# Async FIFO - Sky130 Power Analysis
# ============================================================

read_liberty /home/kaushal272/.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/async_fifo_sky130.v

link_design async_fifo

read_sdc sta/async_fifo.sdc

read_vcd -scope async_fifo power/async_fifo_gate.vcd

report_power -digits 4 > power/power_report.txt

puts "=========================================="
puts "Async FIFO Power Analysis Completed"
puts "=========================================="
