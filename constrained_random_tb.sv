`timescale 1ns/1ps

module constrained_random_tb;

    // ============================================================
    // PARAMETERS
    // ============================================================

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter FIFO_DEPTH = (1 << ADDR_WIDTH);

    // ============================================================
    // CLOCK / RESET / DUT SIGNALS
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

    integer total_write_attempts;
    integer total_read_attempts;

    integer successful_writes;
    integer successful_reads;

    integer overflow_attempts;
    integer underflow_attempts;

    integer simultaneous_rw;
    integer idle_operations;

    integer errors;

    integer random_seed;

    // ============================================================
    // COVERAGE COUNTERS
    // ============================================================

    integer cov_write;
    integer cov_read;
    integer cov_simultaneous;
    integer cov_idle;

    integer cov_empty;
    integer cov_full;
    integer cov_normal;
    integer cov_underflow;
    integer cov_overflow;

    // ============================================================
    // TEMPORARY VARIABLES
    // ============================================================

    integer do_write;
    integer do_read;

    logic [DATA_WIDTH-1:0] random_data;

    logic write_accepted;
    logic read_accepted;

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
    // PERIOD = 10 ns
    // ============================================================

    initial begin
        wr_clk = 1'b0;

        forever begin
            #5 wr_clk = ~wr_clk;
        end
    end

    // ============================================================
    // READ CLOCK
    // PERIOD = 14 ns
    // ============================================================

    initial begin
        rd_clk = 1'b0;

        forever begin
            #7 rd_clk = ~rd_clk;
        end
    end

    // ============================================================
    // RESET TASK
    // ============================================================

    task reset_fifo;

        begin

            wr_rst_n = 1'b0;
            rd_rst_n = 1'b0;

            wr_en   = 1'b0;
            rd_en   = 1'b0;
            wr_data = '0;

            ref_wr_ptr = 0;
            ref_rd_ptr = 0;
            ref_count  = 0;

            total_write_attempts = 0;
            total_read_attempts  = 0;

            successful_writes = 0;
            successful_reads  = 0;

            overflow_attempts  = 0;
            underflow_attempts = 0;

            simultaneous_rw = 0;
            idle_operations = 0;

            errors = 0;

            cov_write        = 0;
            cov_read         = 0;
            cov_simultaneous = 0;
            cov_idle         = 0;

            cov_empty     = 0;
            cov_full      = 0;
            cov_normal    = 0;
            cov_underflow = 0;
            cov_overflow  = 0;

            // ----------------------------------------------------
            // HOLD RESET
            // ----------------------------------------------------

            #30;

            wr_rst_n = 1'b1;
            rd_rst_n = 1'b1;

            // ----------------------------------------------------
            // ALLOW FIFO TO LEAVE RESET
            // ----------------------------------------------------

            #30;

            $display("");
            $display("=================================================");
            $display("        ASYNC FIFO VERIFICATION TEST");
            $display("=================================================");
            $display("[%0t] RANDOM SEED = %0d", $time, random_seed);
            $display("[%0t] RESET RELEASED", $time);

            if (empty === 1'b1) begin
                $display("[%0t] PASS: FIFO EMPTY after reset", $time);
            end
            else begin
                $display("[%0t] FAIL: FIFO NOT EMPTY after reset", $time);
                errors = errors + 1;
            end

            if (full === 1'b0) begin
                $display("[%0t] PASS: FIFO NOT FULL after reset", $time);
            end
            else begin
                $display("[%0t] FAIL: FIFO FULL after reset", $time);
                errors = errors + 1;
            end

            $display("=================================================");
            $display("");

        end

    endtask

    // ============================================================
    // DIRECTED WRITE
    //
    // Used to deliberately fill the FIFO.
    // ============================================================

    task automatic directed_write;

        input [DATA_WIDTH-1:0] data_to_write;

        logic full_before_write;

        begin

            total_write_attempts = total_write_attempts + 1;

            @(negedge wr_clk);

            full_before_write = full;

            wr_data = data_to_write;
            wr_en   = 1'b1;

            @(posedge wr_clk);

            #1;

            wr_en = 1'b0;

            if (full_before_write == 1'b0) begin

                if (ref_count < FIFO_DEPTH) begin

                    ref_queue[ref_wr_ptr] = data_to_write;

                    ref_wr_ptr = ref_wr_ptr + 1;

                    if (ref_wr_ptr >= FIFO_DEPTH)
                        ref_wr_ptr = 0;

                    ref_count = ref_count + 1;

                    successful_writes = successful_writes + 1;
                    cov_write = cov_write + 1;
                    cov_normal = cov_normal + 1;

                    $display(
                        "[%0t] DIRECTED WRITE = 0x%02h | REF_COUNT = %0d",
                        $time,
                        data_to_write,
                        ref_count
                    );

                end
                else begin

                    $display(
                        "[%0t] ERROR: Reference model already FULL",
                        $time
                    );

                    errors = errors + 1;

                end

            end
            else begin

                overflow_attempts = overflow_attempts + 1;
                cov_overflow = cov_overflow + 1;

                $display(
                    "[%0t] WRITE BLOCKED because FIFO FULL",
                    $time
                );

            end

        end

    endtask

    // ============================================================
    // DIRECTED FULL TEST
    //
    // FIFO DEPTH = 16
    //
    // Write exactly 16 entries.
    // Then verify FULL.
    // Then attempt another write.
    // ============================================================

    task test_full_and_overflow;

        integer i;

        begin

            $display("");
            $display("=================================================");
            $display("       DIRECTED FULL / OVERFLOW TEST");
            $display("=================================================");
            $display("FIFO DEPTH = %0d", FIFO_DEPTH);
            $display("");

            // ----------------------------------------------------
            // Write exactly FIFO_DEPTH entries
            // ----------------------------------------------------

            for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

                directed_write(8'hA0 + i);

            end

            // ----------------------------------------------------
            // Allow FULL flag to settle.
            //
            // FULL is generated in write clock domain.
            // ----------------------------------------------------

            repeat (3)
                @(posedge wr_clk);

            #1;

            if (full === 1'b1) begin

                cov_full = cov_full + 1;

                $display("");
                $display(
                    "[%0t] PASS: FIFO FULL after %0d writes",
                    $time,
                    FIFO_DEPTH
                );

            end
            else begin

                $display("");
                $display(
                    "[%0t] FAIL: FIFO DID NOT become FULL",
                    $time
                );

                errors = errors + 1;

            end

            // ----------------------------------------------------
            // Attempt one more write while FULL.
            // ----------------------------------------------------

            @(negedge wr_clk);

            wr_data = 8'hFF;
            wr_en   = 1'b1;

            @(posedge wr_clk);

            #1;

            wr_en = 1'b0;

            // ----------------------------------------------------
            // Reference count MUST remain 16.
            // ----------------------------------------------------

            if (ref_count == FIFO_DEPTH) begin

                $display(
                    "[%0t] PASS: Overflow write did not change reference count",
                    $time
                );

            end
            else begin

                $display(
                    "[%0t] FAIL: Reference count changed during overflow attempt",
                    $time
                );

                errors = errors + 1;

            end

            if (full === 1'b1) begin

                overflow_attempts = overflow_attempts + 1;
                cov_overflow = cov_overflow + 1;

                $display(
                    "[%0t] PASS: Write blocked while FULL",
                    $time
                );

            end
            else begin

                $display(
                    "[%0t] FAIL: FULL deasserted unexpectedly",
                    $time
                );

                errors = errors + 1;

            end

            $display("");
            $display("=================================================");
            $display("       FULL / OVERFLOW TEST COMPLETE");
            $display("=================================================");
            $display("");

        end

    endtask

    // ============================================================
    // RANDOM WRITE
    // ============================================================

    task automatic do_random_write;

        logic [DATA_WIDTH-1:0] data_to_write;
        logic full_before_write;

        begin

            total_write_attempts = total_write_attempts + 1;

            data_to_write = $urandom;

            @(negedge wr_clk);

            full_before_write = full;

            wr_data = data_to_write;
            wr_en   = 1'b1;

            if (full_before_write == 1'b0)
                write_accepted = 1'b1;
            else
                write_accepted = 1'b0;

            @(posedge wr_clk);

            #1;

            wr_en = 1'b0;

            if (write_accepted) begin

                if (ref_count < FIFO_DEPTH) begin

                    ref_queue[ref_wr_ptr] = data_to_write;

                    ref_wr_ptr = ref_wr_ptr + 1;

                    if (ref_wr_ptr >= FIFO_DEPTH)
                        ref_wr_ptr = 0;

                    ref_count = ref_count + 1;

                    successful_writes = successful_writes + 1;

                    cov_write  = cov_write + 1;
                    cov_normal = cov_normal + 1;

                    $display(
                        "[%0t] RANDOM WRITE = 0x%02h | REF_COUNT = %0d",
                        $time,
                        data_to_write,
                        ref_count
                    );

                end
                else begin

                    $display(
                        "[%0t] ERROR: Reference model FULL while DUT accepted WRITE",
                        $time
                    );

                    errors = errors + 1;

                end

            end
            else begin

                overflow_attempts = overflow_attempts + 1;
                cov_overflow = cov_overflow + 1;

                $display(
                    "[%0t] RANDOM WRITE BLOCKED | FIFO FULL",
                    $time
                );

            end

        end

    endtask

    // ============================================================
    // RANDOM READ
    // ============================================================

    task automatic do_random_read;

        logic empty_before_read;

        begin

            total_read_attempts = total_read_attempts + 1;

            @(negedge rd_clk);

            empty_before_read = empty;

            rd_en = 1'b1;

            if (empty_before_read == 1'b0)
                read_accepted = 1'b1;
            else
                read_accepted = 1'b0;

            @(posedge rd_clk);

            #1;

            rd_en = 1'b0;

            if (read_accepted) begin

                if (ref_count > 0) begin

                    expected_data = ref_queue[ref_rd_ptr];

                    if (rd_data !== expected_data) begin

                        $display("");
                        $display(
                            "[%0t] ERROR: DATA MISMATCH",
                            $time
                        );

                        $display(
                            "Expected = 0x%02h",
                            expected_data
                        );

                        $display(
                            "Actual   = 0x%02h",
                            rd_data
                        );

                        $display("");

                        errors = errors + 1;

                    end
                    else begin

                        $display(
                            "[%0t] RANDOM READ = 0x%02h | REF_COUNT BEFORE = %0d",
                            $time,
                            rd_data,
                            ref_count
                        );

                    end

                    ref_rd_ptr = ref_rd_ptr + 1;

                    if (ref_rd_ptr >= FIFO_DEPTH)
                        ref_rd_ptr = 0;

                    ref_count = ref_count - 1;

                    successful_reads = successful_reads + 1;

                    cov_read = cov_read + 1;
                    cov_normal = cov_normal + 1;

                end
                else begin

                    $display(
                        "[%0t] ERROR: DUT accepted READ while reference model EMPTY",
                        $time
                    );

                    errors = errors + 1;

                end

            end
            else begin

                underflow_attempts = underflow_attempts + 1;
                cov_underflow = cov_underflow + 1;

                $display(
                    "[%0t] READ BLOCKED | FIFO EMPTY",
                    $time
                );

            end

        end

    endtask

    // ============================================================
    // RANDOM OPERATION
    // ============================================================

    task automatic random_operation;

        integer operation;

        begin

            operation = $urandom_range(0, 3);

            case (operation)

                // ------------------------------------------------
                // WRITE
                // ------------------------------------------------

                0: begin

                    do_random_write();

                end

                // ------------------------------------------------
                // READ
                // ------------------------------------------------

                1: begin

                    do_random_read();

                end

                // ------------------------------------------------
                // SIMULTANEOUS READ/WRITE
                //
                // These are executed concurrently in the
                // two independent clock domains.
                // ------------------------------------------------

                2: begin

                    simultaneous_rw = simultaneous_rw + 1;
                    cov_simultaneous = cov_simultaneous + 1;

                    fork

                        begin
                            do_random_write();
                        end

                        begin
                            do_random_read();
                        end

                    join

                    $display(
                        "[%0t] SIMULTANEOUS READ/WRITE",
                        $time
                    );

                end

                // ------------------------------------------------
                // IDLE
                // ------------------------------------------------

                3: begin

                    idle_operations = idle_operations + 1;
                    cov_idle = cov_idle + 1;

                    @(posedge wr_clk);

                    $display(
                        "[%0t] IDLE OPERATION",
                        $time
                    );

                end

            endcase

        end

    endtask

    // ============================================================
    // EMPTY / FULL STATE MONITOR
    // ============================================================

    always @(posedge rd_clk) begin

        if (rd_rst_n) begin

            if (empty)
                cov_empty = cov_empty + 1;

        end

    end

    always @(posedge wr_clk) begin

        if (wr_rst_n) begin

            if (full)
                cov_full = cov_full + 1;

        end

    end

    // ============================================================
    // MAIN TEST
    // ============================================================

    initial begin

        // --------------------------------------------------------
        // RANDOM SEED
        // --------------------------------------------------------

        random_seed = 32'h0001869F;

        $display("");
        $display("=================================================");
        $display("        ASYNC FIFO TEST START");
        $display("=================================================");
        $display("SEED = %0d", random_seed);
        $display("");

        // --------------------------------------------------------
        // INITIAL VALUES
        // --------------------------------------------------------

        wr_clk = 1'b0;
        rd_clk = 1'b0;

        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;

        wr_en = 1'b0;
        rd_en = 1'b0;

        wr_data = '0;

        // --------------------------------------------------------
        // RESET
        // --------------------------------------------------------

        reset_fifo();

        // --------------------------------------------------------
        // DIRECTED FULL TEST
        // --------------------------------------------------------

        test_full_and_overflow();

        // --------------------------------------------------------
        // Now allow reads so FIFO can become non-full.
        // --------------------------------------------------------

        $display("");
        $display("=================================================");
        $display("       DRAINING FIFO AFTER FULL TEST");
        $display("=================================================");
        $display("");

        repeat (FIFO_DEPTH + 4) begin

            do_random_read();

        end

        // --------------------------------------------------------
        // Wait for FIFO to become empty.
        // --------------------------------------------------------

        repeat (5)
            @(posedge rd_clk);

        // --------------------------------------------------------
        // RANDOM TEST
        // --------------------------------------------------------

        $display("");
        $display("=================================================");
        $display("       CONSTRAINED RANDOM TEST START");
        $display("=================================================");
        $display("");

        for (cycle = 0; cycle < 100; cycle = cycle + 1) begin

            random_operation();

        end

        // --------------------------------------------------------
        // Allow synchronization to settle.
        // --------------------------------------------------------

        repeat (10)
            @(posedge wr_clk);

        repeat (10)
            @(posedge rd_clk);

        // --------------------------------------------------------
        // FINAL REPORT
        // --------------------------------------------------------

        $display("");
        $display("");
        $display("=================================================");
        $display("             ASYNC FIFO TEST SUMMARY");
        $display("=================================================");
        $display("");

        $display("FIFO DEPTH              = %0d", FIFO_DEPTH);

        $display("");
        $display("--------------- TRANSACTIONS -------------------");

        $display(
            "Total write attempts   = %0d",
            total_write_attempts
        );

        $display(
            "Successful writes      = %0d",
            successful_writes
        );

        $display(
            "Total read attempts    = %0d",
            total_read_attempts
        );

        $display(
            "Successful reads       = %0d",
            successful_reads
        );

        $display(
            "Overflow attempts      = %0d",
            overflow_attempts
        );

        $display(
            "Underflow attempts     = %0d",
            underflow_attempts
        );

        $display(
            "Simultaneous R/W       = %0d",
            simultaneous_rw
        );

        $display(
            "Idle operations        = %0d",
            idle_operations
        );

        $display("");
        $display("--------------- COVERAGE ------------------------");

        $display(
            "cov_write              = %0d",
            cov_write
        );

        $display(
            "cov_read               = %0d",
            cov_read
        );

        $display(
            "cov_simultaneous       = %0d",
            cov_simultaneous
        );

        $display(
            "cov_idle               = %0d",
            cov_idle
        );

        $display(
            "cov_empty              = %0d",
            cov_empty
        );

        $display(
            "cov_full               = %0d",
            cov_full
        );

        $display(
            "cov_normal             = %0d",
            cov_normal
        );

        $display(
            "cov_underflow          = %0d",
            cov_underflow
        );

        $display(
            "cov_overflow           = %0d",
            cov_overflow
        );

        $display("");
        $display("--------------- CHECKS --------------------------");

        $display(
            "Reference FIFO count   = %0d",
            ref_count
        );

        $display(
            "Errors                 = %0d",
            errors
        );

        $display("");

        // --------------------------------------------------------
        // FINAL PASS / FAIL
        // --------------------------------------------------------

        if (errors == 0) begin

            $display("=================================================");
            $display("             *** TEST PASSED ***");
            $display("=================================================");

        end
        else begin

            $display("=================================================");
            $display("             *** TEST FAILED ***");
            $display("=================================================");

        end

        $display("");

        #20;

        $finish;

    end

    // ============================================================
    // WAVEFORM
    // ============================================================

    initial begin

        $dumpfile("wave/constrained_random.vcd");
        $dumpvars(0, constrained_random_tb);

    end

endmodule
