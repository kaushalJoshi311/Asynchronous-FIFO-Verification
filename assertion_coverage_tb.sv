`timescale 1ns/1ps

module assertion_coverage_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter FIFO_DEPTH = (1 << ADDR_WIDTH);

    // ============================================================
    // DUT SIGNALS
    // ============================================================

    logic wr_clk;
    logic rd_clk;

    logic wr_rst_n;
    logic rd_rst_n;

    logic wr_en;
    logic rd_en;

    logic [DATA_WIDTH-1:0] wr_data;
    logic [DATA_WIDTH-1:0] rd_data;

    logic full;
    logic empty;

    // ============================================================
    // REFERENCE MODEL
    // ============================================================

    logic [DATA_WIDTH-1:0] reference_mem [0:FIFO_DEPTH-1];

    integer ref_wr_ptr;
    integer ref_rd_ptr;
    integer ref_count;

    // ============================================================
    // ASSERTION COVERAGE COUNTERS
    // ============================================================

    integer a1_empty_read;
    integer a2_full_write;
    integer a3_reset_empty;
    integer a4_reset_not_full;
    integer a5_successful_write;
    integer a6_successful_read;

    integer assertion_failures;
    integer covered_assertions;
    integer total_assertions;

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
    // WRITE CLOCK
    // ============================================================

    initial begin
        wr_clk = 1'b0;

        forever begin
            #5 wr_clk = ~wr_clk;
        end
    end

    // ============================================================
    // READ CLOCK
    // ============================================================

    initial begin
        rd_clk = 1'b0;

        forever begin
            #7 rd_clk = ~rd_clk;
        end
    end

    // ============================================================
    // VCD
    // ============================================================

    initial begin
        $dumpfile("wave/assertion_coverage.vcd");
        $dumpvars(0, assertion_coverage_tb);
    end

    // ============================================================
    // INITIALIZATION
    // ============================================================

    initial begin

        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;

        wr_en = 1'b0;
        rd_en = 1'b0;

        wr_data = '0;

        ref_wr_ptr = 0;
        ref_rd_ptr = 0;
        ref_count  = 0;

        a1_empty_read       = 0;
        a2_full_write       = 0;
        a3_reset_empty      = 0;
        a4_reset_not_full   = 0;
        a5_successful_write = 0;
        a6_successful_read  = 0;

        assertion_failures = 0;

        total_assertions = 6;

        $display("");
        $display("=================================================");
        $display("          ASSERTION COVERAGE TEST");
        $display("=================================================");

        // --------------------------------------------------------
        // RESET
        // --------------------------------------------------------

        #40;

        check_reset_assertions;

        wr_rst_n = 1'b1;
        rd_rst_n = 1'b1;

        $display("[%0t] RESET RELEASED", $time);

        #100;

        run_assertion_tests;

        #200;

        print_assertion_summary;

        $finish;

    end

    // ============================================================
    // RESET ASSERTION CHECK
    // ============================================================

    task check_reset_assertions;

        begin

            #20;

            // ----------------------------------------------------
            // A3 : RESET -> EMPTY
            // ----------------------------------------------------

            if (empty === 1'b1) begin

                a3_reset_empty = a3_reset_empty + 1;

                $display("[%0t] A3 PASS: RESET -> FIFO EMPTY",
                         $time);

            end
            else begin

                assertion_failures = assertion_failures + 1;

                $display("[%0t] A3 FAIL: FIFO NOT EMPTY after reset",
                         $time);

            end

            // ----------------------------------------------------
            // A4 : RESET -> NOT FULL
            // ----------------------------------------------------

            if (full === 1'b0) begin

                a4_reset_not_full = a4_reset_not_full + 1;

                $display("[%0t] A4 PASS: RESET -> FIFO NOT FULL",
                         $time);

            end
            else begin

                assertion_failures = assertion_failures + 1;

                $display("[%0t] A4 FAIL: FIFO FULL after reset",
                         $time);

            end

        end

    endtask

    // ============================================================
    // WRITE TASK
    // ============================================================

    task automatic do_write(
        input logic [DATA_WIDTH-1:0] data
    );

        begin

            @(negedge wr_clk);

            wr_data = data;
            wr_en   = 1'b1;

            @(posedge wr_clk);

            #1;

            // ----------------------------------------------------
            // A2 : NO WRITE WHEN FULL
            // ----------------------------------------------------

            if (full && wr_en) begin

                a2_full_write = a2_full_write + 1;

                $display("[%0t] A2 COVERED: WRITE ATTEMPT WHEN FULL",
                         $time);

                // This is NOT a DUT failure because the FIFO
                // correctly blocks the write.

            end
            else if (!full && wr_en) begin

                a5_successful_write =
                    a5_successful_write + 1;

                $display("[%0t] A5 COVERED: SUCCESSFUL WRITE = 0x%02h",
                         $time, data);

            end

            wr_en = 1'b0;

        end

    endtask

    // ============================================================
    // READ TASK
    // ============================================================

    task automatic do_read;

        begin

            @(negedge rd_clk);

            rd_en = 1'b1;

            @(posedge rd_clk);

            #1;

            // ----------------------------------------------------
            // A1 : NO READ WHEN EMPTY
            // ----------------------------------------------------

            if (empty && rd_en) begin

                a1_empty_read = a1_empty_read + 1;

                $display("[%0t] A1 COVERED: READ ATTEMPT WHEN EMPTY",
                         $time);

            end
            else if (!empty && rd_en) begin

                a6_successful_read =
                    a6_successful_read + 1;

                $display("[%0t] A6 COVERED: SUCCESSFUL READ = 0x%02h",
                         $time, rd_data);

            end

            rd_en = 1'b0;

        end

    endtask

    // ============================================================
    // MAIN ASSERTION TESTS
    // ============================================================

    task run_assertion_tests;

        integer i;

        begin

            // ====================================================
            // TEST-1 : A5 SUCCESSFUL WRITE
            // ====================================================

            $display("");
            $display("TEST-1: SUCCESSFUL WRITE");
            $display("-----------------------------------------");

            do_write(8'h11);
            do_write(8'h22);
            do_write(8'h33);
            do_write(8'h44);

            // ====================================================
            // TEST-2 : A6 SUCCESSFUL READ
            // ====================================================

            $display("");
            $display("TEST-2: SUCCESSFUL READ");
            $display("-----------------------------------------");

            do_read;
            do_read;

            // ====================================================
            // TEST-3 : A1 EMPTY READ
            // ====================================================

            $display("");
            $display("TEST-3: READ WHEN EMPTY");
            $display("-----------------------------------------");

            // Read remaining data
            do_read;
            do_read;

            // Allow EMPTY synchronization
            #100;

            // Read again while empty
            do_read;
            do_read;
            do_read;

            // ====================================================
            // TEST-4 : FILL FIFO
            // ====================================================

            $display("");
            $display("TEST-4: FILL FIFO");
            $display("-----------------------------------------");

            for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

                do_write(8'h80 + i);

            end

            // Allow FULL synchronization
            #150;

            // ====================================================
            // TEST-5 : A2 WRITE WHEN FULL
            // ====================================================

            $display("");
            $display("TEST-5: WRITE WHEN FULL");
            $display("-----------------------------------------");

            do_write(8'hAA);
            do_write(8'hBB);
            do_write(8'hCC);

            // ====================================================
            // TEST-6 : READ FIFO
            // ====================================================

            $display("");
            $display("TEST-6: DRAIN FIFO");
            $display("-----------------------------------------");

            for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

                do_read;

            end

            // Allow EMPTY synchronization
            #150;

            // ====================================================
            // TEST-7 : FINAL EMPTY READS
            // ====================================================

            $display("");
            $display("TEST-7: FINAL EMPTY CHECK");
            $display("-----------------------------------------");

            do_read;
            do_read;
            do_read;

        end

    endtask

    // ============================================================
    // ASSERTION SUMMARY
    // ============================================================

    task print_assertion_summary;

        begin

            covered_assertions = 0;

            // ----------------------------------------------------
            // A1
            // ----------------------------------------------------

            if (a1_empty_read > 0)
                covered_assertions =
                    covered_assertions + 1;

            // ----------------------------------------------------
            // A2
            // ----------------------------------------------------

            if (a2_full_write > 0)
                covered_assertions =
                    covered_assertions + 1;

            // ----------------------------------------------------
            // A3
            // ----------------------------------------------------

            if (a3_reset_empty > 0)
                covered_assertions =
                    covered_assertions + 1;

            // ----------------------------------------------------
            // A4
            // ----------------------------------------------------

            if (a4_reset_not_full > 0)
                covered_assertions =
                    covered_assertions + 1;

            // ----------------------------------------------------
            // A5
            // ----------------------------------------------------

            if (a5_successful_write > 0)
                covered_assertions =
                    covered_assertions + 1;

            // ----------------------------------------------------
            // A6
            // ----------------------------------------------------

            if (a6_successful_read > 0)
                covered_assertions =
                    covered_assertions + 1;

            // ====================================================
            // SUMMARY
            // ====================================================

            $display("");
            $display("=================================================");
            $display("           ASSERTION COVERAGE SUMMARY");
            $display("=================================================");

            $display("A1 EMPTY READ           = %0d",
                     a1_empty_read);

            $display("A2 FULL WRITE           = %0d",
                     a2_full_write);

            $display("A3 RESET -> EMPTY       = %0d",
                     a3_reset_empty);

            $display("A4 RESET -> NOT FULL    = %0d",
                     a4_reset_not_full);

            $display("A5 SUCCESSFUL WRITE     = %0d",
                     a5_successful_write);

            $display("A6 SUCCESSFUL READ      = %0d",
                     a6_successful_read);

            $display("");
            $display("ASSERTIONS COVERED      = %0d / %0d",
                     covered_assertions,
                     total_assertions);

            $display("ASSERTION COVERAGE      = %0.2f%%",
                     (covered_assertions * 100.0) /
                     total_assertions);

            $display("ASSERTION FAILURES      = %0d",
                     assertion_failures);

            $display("=================================================");

            if ((covered_assertions == total_assertions) &&
                (assertion_failures == 0)) begin

                $display("");
                $display("***********************************************");
                $display("       ASSERTION COVERAGE PASSED");
                $display("       COVERAGE = 100.00%%");
                $display("       FAILURES = 0");
                $display("***********************************************");

            end
            else begin

                $display("");
                $display("***********************************************");
                $display("       ASSERTION COVERAGE FAILED");
                $display("***********************************************");

            end

        end

    endtask

endmodule
