`timescale 1ns/1ps

module uvm_top;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // ============================================================
    // FIFO INTERFACE
    // ============================================================

    fifo_if fifo_vif();

    // ============================================================
    // DUT
    // ============================================================

    async_fifo #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(4)
    ) dut (
        .wr_clk   (fifo_vif.wr_clk),
        .wr_rst_n (fifo_vif.wr_rst_n),
        .wr_en    (fifo_vif.wr_en),
        .wr_data  (fifo_vif.wr_data),
        .full     (fifo_vif.full),

        .rd_clk   (fifo_vif.rd_clk),
        .rd_rst_n (fifo_vif.rd_rst_n),
        .rd_en    (fifo_vif.rd_en),
        .rd_data  (fifo_vif.rd_data),
        .empty    (fifo_vif.empty)
    );

    // ============================================================
    // WRITE CLOCK
    // 100 MHz -> 10 ns period
    // ============================================================

    initial begin
        fifo_vif.wr_clk = 1'b0;

        forever begin
            #5 fifo_vif.wr_clk = ~fifo_vif.wr_clk;
        end
    end

    // ============================================================
    // READ CLOCK
    // ~71.4 MHz -> 14 ns period
    // ============================================================

    initial begin
        fifo_vif.rd_clk = 1'b0;

        forever begin
            #7 fifo_vif.rd_clk = ~fifo_vif.rd_clk;
        end
    end

    // ============================================================
    // RESET
    // ============================================================

    initial begin

        fifo_vif.wr_rst_n = 1'b0;
        fifo_vif.rd_rst_n = 1'b0;

        fifo_vif.wr_en   = 1'b0;
        fifo_vif.rd_en   = 1'b0;
        fifo_vif.wr_data = '0;

        #60;

        fifo_vif.wr_rst_n = 1'b1;
        fifo_vif.rd_rst_n = 1'b1;

        `uvm_info(
            "TOP",
            "RESET RELEASED",
            UVM_LOW
        )

    end

    // ============================================================
    // PASS VIRTUAL INTERFACE TO UVM
    // ============================================================

    initial begin

        uvm_config_db#(virtual fifo_if)::set(
            null,
            "*",
            "vif",
            fifo_vif
        );

    end

    // ============================================================
    // START UVM
    // ============================================================

    initial begin

        run_test("fifo_random_test");

    end

    // ============================================================
    // WAVEFORM
    // ============================================================

    initial begin

        $dumpfile("wave/uvm_fifo.vcd");
        $dumpvars(0, uvm_top);

    end

endmodule
