`timescale 1ns/1ps

module power_gate_tb;

    logic        wr_clk;
    logic        wr_rst_n;
    logic        wr_en;
    logic [7:0]  wr_data;
    wire         full;

    logic        rd_clk;
    logic        rd_rst_n;
    logic        rd_en;
    wire [7:0]  rd_data;
    wire         empty;

    // =========================================================
    // Gate-level Sky130 Async FIFO
    // =========================================================
    async_fifo dut (
        .wr_clk   (wr_clk),
        .wr_rst_n (wr_rst_n),
        .wr_en    (wr_en),
        .wr_data  (wr_data),
        .full     (full),

        .rd_clk   (rd_clk),
        .rd_rst_n (rd_rst_n),
        .rd_en    (rd_en),
        .rd_data  (rd_data),
        .empty    (empty)
    );

    // =========================================================
    // Write clock: 100 MHz
    // =========================================================
    initial begin
        wr_clk = 1'b0;
        forever #5 wr_clk = ~wr_clk;
    end

    // =========================================================
    // Read clock: 100 MHz
    // =========================================================
    initial begin
        rd_clk = 1'b0;
        forever #5 rd_clk = ~rd_clk;
    end

    // =========================================================
    // VCD generation
    // =========================================================
    initial begin
        $dumpfile("power/async_fifo_gate.vcd");
        $dumpvars(0, power_gate_tb);
    end

    // =========================================================
    // Stimulus
    // =========================================================
    initial begin

        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;

        wr_en   = 1'b0;
        rd_en   = 1'b0;
        wr_data = 8'h00;

        // Reset
        #30;

        wr_rst_n = 1'b1;
        rd_rst_n = 1'b1;

        // -----------------------------------------------------
        // Write data into FIFO
        // -----------------------------------------------------
        repeat (20) begin
            @(posedge wr_clk);

            if (!full) begin
                wr_en   <= 1'b1;
                wr_data <= $urandom_range(0,255);
            end
            else begin
                wr_en <= 1'b0;
            end
        end

        @(posedge wr_clk);
        wr_en <= 1'b0;

        // -----------------------------------------------------
        // Allow FIFO to settle
        // -----------------------------------------------------
        #30;

        // -----------------------------------------------------
        // Read data from FIFO
        // -----------------------------------------------------
        repeat (20) begin
            @(posedge rd_clk);

            if (!empty)
                rd_en <= 1'b1;
            else
                rd_en <= 1'b0;
        end

        @(posedge rd_clk);
        rd_en <= 1'b0;

        // -----------------------------------------------------
        // Additional mixed activity
        // -----------------------------------------------------
        repeat (40) begin

            @(posedge wr_clk);

            if (!full) begin
                wr_en   <= $urandom_range(0,1);
                wr_data <= $urandom_range(0,255);
            end

            @(posedge rd_clk);

            if (!empty)
                rd_en <= $urandom_range(0,1);
            else
                rd_en <= 1'b0;

        end

        #100;

        $display("==========================================");
        $display("Gate-level power simulation completed");
        $display("==========================================");

        $finish;
    end

endmodule
