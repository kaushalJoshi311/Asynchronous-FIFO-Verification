`timescale 1ns/1ps

module async_fifo_tb;

    // ============================================================
    // PARAMETERS
    // ============================================================

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter FIFO_DEPTH = (1 << ADDR_WIDTH);

    // ============================================================
    // DUT SIGNALS
    // ============================================================

    logic wr_clk;
    logic wr_rst_n;
    logic wr_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic full;

    logic rd_clk;
    logic rd_rst_n;
    logic rd_en;
    logic [DATA_WIDTH-1:0] rd_data;
    logic empty;

    // ============================================================
    // DUT
    // ============================================================

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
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

    // ============================================================
    // CLOCK GENERATION
    // ============================================================

    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    // ============================================================
    // COVERAGE COUNTERS
    // ============================================================

    integer cov_write;
    integer cov_read;

    integer cov_empty;
    integer cov_full;

    integer cov_underflow;
    integer cov_overflow;

    integer cov_partial;
    integer cov_full_to_read;
    integer cov_empty_to_write;

    integer cov_data_zero;
    integer cov_data_ff;
    integer cov_data_a5;
    integer cov_data_55;

    integer cov_order_test;

    integer total_coverage_points;
    integer covered_points;
    integer coverage_percent;

    // ============================================================
    // ERROR COUNT
    // ============================================================

    integer errors;

    // ============================================================
    // COVERAGE SAMPLING TASK
    // ============================================================

    task sample_coverage;

        begin

            // ----------------------------------------------------
            // FIFO STATE COVERAGE
            // ----------------------------------------------------

            if (empty)
                cov_empty = cov_empty + 1;

            if (full)
                cov_full = cov_full + 1;

            // ----------------------------------------------------
            // DATA VALUE COVERAGE
            // ----------------------------------------------------

            if (wr_data == 8'h00)
                cov_data_zero = cov_data_zero + 1;

            if (wr_data == 8'hFF)
                cov_data_ff = cov_data_ff + 1;

            if (wr_data == 8'hA5)
                cov_data_a5 = cov_data_a5 + 1;

            if (wr_data == 8'h55)
                cov_data_55 = cov_data_55 + 1;

        end

    endtask

    // ============================================================
    // WRITE TASK
    // ============================================================

    task write_fifo(input logic [DATA_WIDTH-1:0] data);

        begin

            @(negedge wr_clk);

            wr_data = data;
            wr_en   = 1;

            @(posedge wr_clk);

            #1;

            if (!full) begin

                cov_write = cov_write + 1;

                if (data == 8'h00)
                    cov_data_zero = cov_data_zero + 1;

                if (data == 8'hFF)
                    cov_data_ff = cov_data_ff + 1;

                if (data == 8'hA5)
                    cov_data_a5 = cov_data_a5 + 1;

                if (data == 8'h55)
                    cov_data_55 = cov_data_55 + 1;

                $display("[%0t] WRITE = 0x%02h",
                         $time, data);

            end
            else begin

                cov_overflow = cov_overflow + 1;

                $display("[%0t] WRITE BLOCKED: FIFO FULL",
                         $time);

            end

            wr_en = 0;

        end

    endtask

    // ============================================================
    // READ TASK
    // ============================================================

    task read_fifo;

        begin

            @(negedge rd_clk);

            rd_en = 1;

            @(posedge rd_clk);

            #1;

            if (!empty) begin

                cov_read = cov_read + 1;

                $display("[%0t] READ = 0x%02h",
                         $time, rd_data);

            end
            else begin

                cov_underflow = cov_underflow + 1;

                $display("[%0t] READ BLOCKED: FIFO EMPTY",
                         $time);

            end

            rd_en = 0;

        end

    endtask

    // ============================================================
    // RESET TASK
    // ============================================================

    task reset_fifo;

        begin

            wr_rst_n = 0;
            rd_rst_n = 0;

            wr_en = 0;
            rd_en = 0;

            wr_data = 0;

            #30;

            wr_rst_n = 1;
            rd_rst_n = 1;

            #50;

            $display("[%0t] Reset released", $time);

            if (empty) begin
                $display("[%0t] PASS: FIFO EMPTY after reset",
                         $time);
            end
            else begin
                $display("[%0t] FAIL: FIFO NOT EMPTY after reset",
                         $time);
                errors = errors + 1;
            end

            if (!full) begin
                $display("[%0t] PASS: FIFO NOT FULL after reset",
                         $time);
            end
            else begin
                $display("[%0t] FAIL: FIFO FULL after reset",
                         $time);
                errors = errors + 1;
            end

        end

    endtask

    // ============================================================
    // INITIAL TEST
    // ============================================================

    initial begin

        // --------------------------------------------------------
        // INITIAL VALUES
        // --------------------------------------------------------

        wr_clk = 0;
        rd_clk = 0;

        wr_rst_n = 0;
        rd_rst_n = 0;

        wr_en = 0;
        rd_en = 0;

        wr_data = 0;

        errors = 0;

        cov_write = 0;
        cov_read = 0;

        cov_empty = 0;
        cov_full = 0;

        cov_underflow = 0;
        cov_overflow = 0;

        cov_partial = 0;
        cov_full_to_read = 0;
        cov_empty_to_write = 0;

        cov_data_zero = 0;
        cov_data_ff = 0;
        cov_data_a5 = 0;
        cov_data_55 = 0;

        cov_order_test = 0;

        // --------------------------------------------------------
        // VCD
        // --------------------------------------------------------

        $dumpfile("wave/async_fifo.vcd");

        $dumpvars(0, async_fifo_tb);

        // --------------------------------------------------------
        // HEADER
        // --------------------------------------------------------

        $display("");
        $display("==============================================");
        $display(" ASYNC FIFO FUNCTIONAL COVERAGE TEST");
        $display("==============================================");
        $display("");

        // --------------------------------------------------------
        // RESET
        // --------------------------------------------------------

        $display("TEST-1: RESET");

        reset_fifo;

        // --------------------------------------------------------
        // COVER EMPTY CONDITION
        // --------------------------------------------------------

        $display("");
        $display("TEST-2: EMPTY COVERAGE");

        if (empty) begin

            cov_empty = cov_empty + 1;

            $display("[%0t] COVER: EMPTY condition hit",
                     $time);

        end

        // --------------------------------------------------------
        // UNDERFLOW
        // --------------------------------------------------------

        $display("");
        $display("TEST-3: UNDERFLOW COVERAGE");

        @(negedge rd_clk);

        rd_en = 1;

        @(posedge rd_clk);

        #1;

        if (empty) begin

            cov_underflow = cov_underflow + 1;

            $display("[%0t] COVER: READ WHILE EMPTY",
                     $time);

        end

        rd_en = 0;

        // --------------------------------------------------------
        // DATA VALUE COVERAGE
        // --------------------------------------------------------

        $display("");
        $display("TEST-4: DATA VALUE COVERAGE");

        write_fifo(8'h00);
        write_fifo(8'hFF);
        write_fifo(8'hA5);
        write_fifo(8'h55);

        #100;

        // --------------------------------------------------------
        // PARTIAL FIFO
        // --------------------------------------------------------

        $display("");
        $display("TEST-5: PARTIAL FIFO COVERAGE");

        write_fifo(8'h11);
        write_fifo(8'h22);
        write_fifo(8'h33);

        #80;

        if (!empty && !full) begin

            cov_partial = cov_partial + 1;

            $display("[%0t] COVER: PARTIALLY FILLED FIFO",
                     $time);

        end

        // --------------------------------------------------------
        // READ SOME DATA
        // --------------------------------------------------------

        $display("");
        $display("TEST-6: READ COVERAGE");

        repeat (3)
            read_fifo;

        #100;

        // --------------------------------------------------------
        // FILL FIFO
        // --------------------------------------------------------

        $display("");
        $display("TEST-7: FULL FIFO COVERAGE");

        while (!full) begin

            write_fifo(8'hF0);

            #1;

        end

        #100;

        if (full) begin

            cov_full = cov_full + 1;

            $display("[%0t] COVER: FULL condition hit",
                     $time);

        end

        // --------------------------------------------------------
        // OVERFLOW
        // --------------------------------------------------------

        $display("");
        $display("TEST-8: OVERFLOW COVERAGE");

        @(negedge wr_clk);

        wr_data = 8'hEE;
        wr_en = 1;

        @(posedge wr_clk);

        #1;

        if (full) begin

            cov_overflow = cov_overflow + 1;

            $display("[%0t] COVER: WRITE WHILE FULL",
                     $time);

        end

        wr_en = 0;

        // --------------------------------------------------------
        // READ UNTIL EMPTY
        // --------------------------------------------------------

        $display("");
        $display("TEST-9: DRAIN FIFO");

        while (!empty) begin

            read_fifo;

            #1;

        end

        #100;

        if (empty) begin

            cov_empty = cov_empty + 1;

            $display("[%0t] COVER: FIFO RETURNED TO EMPTY",
                     $time);

        end

        // --------------------------------------------------------
        // ORDER TEST
        // --------------------------------------------------------

        $display("");
        $display("TEST-10: FIFO ORDER COVERAGE");

        write_fifo(8'hA1);
        write_fifo(8'hB2);
        write_fifo(8'hC3);
        write_fifo(8'hD4);

        #100;

        read_fifo;

        if (rd_data == 8'hA1)
            cov_order_test = cov_order_test + 1;

        read_fifo;

        if (rd_data == 8'hB2)
            cov_order_test = cov_order_test + 1;

        read_fifo;

        if (rd_data == 8'hC3)
            cov_order_test = cov_order_test + 1;

        read_fifo;

        if (rd_data == 8'hD4)
            cov_order_test = cov_order_test + 1;

        #100;

        // --------------------------------------------------------
        // COVERAGE REPORT
        // --------------------------------------------------------

        $display("");
        $display("==============================================");
        $display("       FUNCTIONAL COVERAGE REPORT");
        $display("==============================================");

        $display("");
        $display("Transaction Coverage");
        $display("----------------------------------------------");

        $display("Writes                    = %0d", cov_write);
        $display("Reads                     = %0d", cov_read);

        $display("");
        $display("FIFO State Coverage");
        $display("----------------------------------------------");

        $display("EMPTY                     = %0d", cov_empty);
        $display("FULL                      = %0d", cov_full);
        $display("PARTIAL                   = %0d", cov_partial);

        $display("");
        $display("Error Condition Coverage");
        $display("----------------------------------------------");

        $display("UNDERFLOW                 = %0d",
                 cov_underflow);

        $display("OVERFLOW                  = %0d",
                 cov_overflow);

        $display("");
        $display("Data Value Coverage");
        $display("----------------------------------------------");

        $display("0x00                      = %0d",
                 cov_data_zero);

        $display("0xFF                      = %0d",
                 cov_data_ff);

        $display("0xA5                      = %0d",
                 cov_data_a5);

        $display("0x55                      = %0d",
                 cov_data_55);

        $display("");
        $display("FIFO ORDER Coverage");
        $display("----------------------------------------------");

        $display("Correct ordered reads     = %0d / 4",
                 cov_order_test);

        // --------------------------------------------------------
        // CALCULATE COVERAGE
        // --------------------------------------------------------

        total_coverage_points = 12;

        covered_points = 0;

        if (cov_write > 0)
            covered_points = covered_points + 1;

        if (cov_read > 0)
            covered_points = covered_points + 1;

        if (cov_empty > 0)
            covered_points = covered_points + 1;

        if (cov_full > 0)
            covered_points = covered_points + 1;

        if (cov_partial > 0)
            covered_points = covered_points + 1;

        if (cov_underflow > 0)
            covered_points = covered_points + 1;

        if (cov_overflow > 0)
            covered_points = covered_points + 1;

        if (cov_data_zero > 0)
            covered_points = covered_points + 1;

        if (cov_data_ff > 0)
            covered_points = covered_points + 1;

        if (cov_data_a5 > 0)
            covered_points = covered_points + 1;

        if (cov_data_55 > 0)
            covered_points = covered_points + 1;

        if (cov_order_test == 4)
            covered_points = covered_points + 1;

        coverage_percent =
            (covered_points * 100) / total_coverage_points;

        $display("");
        $display("----------------------------------------------");
        $display("Coverage points covered = %0d / %0d",
                 covered_points,
                 total_coverage_points);

        $display("FUNCTIONAL COVERAGE     = %0d%%",
                 coverage_percent);

        $display("----------------------------------------------");

        // --------------------------------------------------------
        // FINAL RESULT
        // --------------------------------------------------------

        if (errors == 0)
            $display("VERIFICATION RESULT     = PASS");
        else
            $display("VERIFICATION RESULT     = FAIL");

        $display("ERROR COUNT             = %0d",
                 errors);

        $display("==============================================");
        $display("");

        #20;

        $finish;

    end

endmodule
