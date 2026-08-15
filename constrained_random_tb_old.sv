`timescale 1ns/1ps

module constrained_random_tb;

    // ============================================================
    // FIFO PARAMETERS
    // ============================================================

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter FIFO_DEPTH = (1 << ADDR_WIDTH);

    // ============================================================
    // DUT SIGNALS
    // ============================================================

    logic                  wr_clk;
    logic                  rd_clk;

    logic                  wr_rst_n;
    logic                  rd_rst_n;

    logic                  wr_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic                  full;

    logic                  rd_en;
    logic [DATA_WIDTH-1:0] rd_data;
    logic                  empty;

    // ============================================================
    // REFERENCE QUEUE
    // ============================================================

    logic [DATA_WIDTH-1:0] ref_queue [0:FIFO_DEPTH-1];

    integer ref_wr_ptr;
    integer ref_rd_ptr;
    integer ref_count;

    // ============================================================
    // TEST VARIABLES
    // ============================================================

    integer cycle;
    integer total_writes;
    integer total_reads;
    integer total_write_attempts;
    integer total_read_attempts;

    integer successful_writes;
    integer successful_reads;

    integer overflow_attempts;
    integer underflow_attempts;

    integer simultaneous_rw;

    integer errors;

    integer random_value;

    logic [DATA_WIDTH-1:0] expected_data;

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
    // 10 ns period
    // ============================================================

    initial begin
        wr_clk = 1'b0;

        forever begin
            #5 wr_clk = ~wr_clk;
        end
    end

    // ============================================================
    // READ CLOCK
    // 14 ns period
    // ============================================================

    initial begin
        rd_clk = 1'b0;

        forever begin
            #7 rd_clk = ~rd_clk;
        end
    end

    // ============================================================
    // RESET
    // ============================================================

    task reset_fifo;
    begin

        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;

        wr_en = 1'b0;
        rd_en = 1'b0;

        wr_data = '0;

        ref_wr_ptr = 0;
        ref_rd_ptr = 0;
        ref_count  = 0;

        total_writes        = 0;
        total_reads         = 0;
        total_write_attempts = 0;
        total_read_attempts  = 0;

        successful_writes = 0;
        successful_reads  = 0;

        overflow_attempts = 0;
        underflow_attempts = 0;

        simultaneous_rw = 0;

        errors = 0;

        #30;

        wr_rst_n = 1'b1;
        rd_rst_n = 1'b1;

        #30;

        $display("");
        $display("=================================================");
        $display("        CONSTRAINED RANDOM FIFO TEST");
        $display("=================================================");
        $display("[%0t] RESET RELEASED", $time);

        if (empty == 1'b1)
            $display("[%0t] PASS: FIFO EMPTY after reset", $time);
        else begin
            $display("[%0t] FAIL: FIFO NOT EMPTY after reset", $time);
            errors = errors + 1;
        end

        if (full == 1'b0)
            $display("[%0t] PASS: FIFO NOT FULL after reset", $time);
        else begin
            $display("[%0t] FAIL: FIFO FULL after reset", $time);
            errors = errors + 1;
        end

        $display("=================================================");
        $display("");

    end
    endtask

    // ============================================================
    // RANDOM WRITE/READ GENERATION
    // ============================================================

    task random_transaction;
        integer do_write;
        integer do_read;

        logic [DATA_WIDTH-1:0] random_data;

    begin

        // --------------------------------------------------------
        // Generate random write/read enable
        // --------------------------------------------------------

        do_write = $urandom_range(0,1);
        do_read  = $urandom_range(0,1);

        random_data = $urandom_range(0,255);

        // --------------------------------------------------------
        // Count simultaneous read/write attempts
        // --------------------------------------------------------

        if ((do_write == 1) && (do_read == 1)) begin
            simultaneous_rw = simultaneous_rw + 1;
        end

        // --------------------------------------------------------
        // WRITE SIDE
        // --------------------------------------------------------

        if (do_write == 1) begin

            total_write_attempts = total_write_attempts + 1;

            @(negedge wr_clk);

            wr_data = random_data;
            wr_en   = 1'b1;

            @(posedge wr_clk);

            #1;

            wr_en = 1'b0;

            // ----------------------------------------------------
            // If FIFO was not full, write should be accepted
            // ----------------------------------------------------

            if (full == 1'b0) begin

                if (ref_count < FIFO_DEPTH) begin

                    ref_queue[ref_wr_ptr] = random_data;

                    ref_wr_ptr = ref_wr_ptr + 1;

                    if (ref_wr_ptr == FIFO_DEPTH)
                        ref_wr_ptr = 0;

                    ref_count = ref_count + 1;

                    total_writes = total_writes + 1;

                    successful_writes = successful_writes + 1;

                    $display(
                        "[%0t] RANDOM WRITE = 0x%02h | REF_COUNT = %0d",
                        $time,
                        random_data,
                        ref_count
                    );

                end
                else begin

                    $display(
                        "[%0t] WARNING: Reference model already FULL",
                        $time
                    );

                end

            end
            else begin

                overflow_attempts = overflow_attempts + 1;

                $display(
                    "[%0t] WRITE BLOCKED: FIFO FULL | DATA = 0x%02h",
                    $time,
                    random_data
                );

            end

        end

        // --------------------------------------------------------
        // READ SIDE
        // --------------------------------------------------------

        if (do_read == 1) begin

            total_read_attempts = total_read_attempts + 1;

            @(negedge rd_clk);

            rd_en = 1'b1;

            @(posedge rd_clk);

            #1;

            rd_en = 1'b0;

            // ----------------------------------------------------
            // Allow registered read data to settle
            // ----------------------------------------------------

            #1;

            if (empty == 1'b0) begin

                if (ref_count > 0) begin

                    expected_data = ref_queue[ref_rd_ptr];

                    ref_rd_ptr = ref_rd_ptr + 1;

                    if (ref_rd_ptr == FIFO_DEPTH)
                        ref_rd_ptr = 0;

                    ref_count = ref_count - 1;

                    total_reads = total_reads + 1;

                    successful_reads = successful_reads + 1;

                    $display(
                        "[%0t] RANDOM READ  = 0x%02h | EXPECTED = 0x%02h | REF_COUNT = %0d",
                        $time,
                        rd_data,
                        expected_data,
                        ref_count
                    );

                    if (rd_data !== expected_data) begin

                        $display(
                            "             FAIL: DATA MISMATCH"
                        );

                        errors = errors + 1;

                    end
                    else begin

                        $display(
                            "             PASS: DATA MATCH"
                        );

                    end

                end
                else begin

                    $display(
                        "[%0t] WARNING: DUT NOT EMPTY but reference model EMPTY",
                        $time
                    );

                    errors = errors + 1;

                end

            end
            else begin

                underflow_attempts = underflow_attempts + 1;

                $display(
                    "[%0t] READ BLOCKED: FIFO EMPTY",
                    $time
                );

            end

        end

    end
    endtask

    // ============================================================
    // RANDOM STRESS TEST
    // ============================================================

    initial begin

        // --------------------------------------------------------
        // Reset
        // --------------------------------------------------------

        reset_fifo();

        // --------------------------------------------------------
        // RANDOM TEST
        // --------------------------------------------------------

        $display("");
        $display("TEST-1: RANDOM TRANSACTION TEST");
        $display("-----------------------------------------");

        for (cycle = 0; cycle < 100; cycle = cycle + 1) begin

            random_transaction();

            // Small random idle delay
            random_value = $urandom_range(0,2);

            if (random_value == 0)
                #3;
            else if (random_value == 1)
                #6;
            else
                #9;

        end

        // --------------------------------------------------------
        // Wait for asynchronous synchronization
        // --------------------------------------------------------

        #200;

        // --------------------------------------------------------
        // TEST SUMMARY
        // --------------------------------------------------------

        $display("");
        $display("=================================================");
        $display("           RANDOM TEST SUMMARY");
        $display("=================================================");

        $display("Total write attempts    = %0d",
                 total_write_attempts);

        $display("Successful writes       = %0d",
                 successful_writes);

        $display("Total read attempts     = %0d",
                 total_read_attempts);

        $display("Successful reads        = %0d",
                 successful_reads);

        $display("Overflow attempts       = %0d",
                 overflow_attempts);

        $display("Underflow attempts      = %0d",
                 underflow_attempts);

        $display("Simultaneous R/W        = %0d",
                 simultaneous_rw);

        $display("Reference count         = %0d",
                 ref_count);

        $display("Error count             = %0d",
                 errors);

        $display("=================================================");

        // --------------------------------------------------------
        // FINAL CHECK
        // --------------------------------------------------------

        if (errors == 0) begin

            $display("");
            $display("***********************************************");
            $display("       CONSTRAINED RANDOM TEST PASSED");
            $display("***********************************************");
            $display("");

        end
        else begin

            $display("");
            $display("***********************************************");
            $display("       CONSTRAINED RANDOM TEST FAILED");
            $display("       ERROR COUNT = %0d", errors);
            $display("***********************************************");
            $display("");

        end

        $finish;

    end

    // ============================================================
    // VCD DUMP
    // ============================================================

    initial begin

        $dumpfile("wave/constrained_random.vcd");

        $dumpvars(0, constrained_random_tb);

    end

endmodule
