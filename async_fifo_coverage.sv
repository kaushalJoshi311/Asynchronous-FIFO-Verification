`timescale 1ns/1ps

module async_fifo_coverage #(
    parameter DATA_WIDTH = 8
)(
    input logic wr_clk,
    input logic rd_clk,

    input logic wr_rst_n,
    input logic rd_rst_n,

    input logic wr_en,
    input logic full,

    input logic rd_en,
    input logic empty
);

    // ============================================================
    // COVERAGE COUNTERS
    // ============================================================

    integer reset_wr_count;
    integer reset_rd_count;

    integer write_accept_count;
    integer write_blocked_count;

    integer read_accept_count;
    integer read_blocked_count;

    integer empty_count;
    integer not_empty_count;

    integer full_count;
    integer not_full_count;

    // ============================================================
    // TRANSITION COVERAGE
    // ============================================================

    integer empty_to_not_empty;
    integer not_empty_to_empty;

    integer not_full_to_full;
    integer full_to_not_full;

    // Previous states
    logic previous_empty;
    logic previous_full;

    // ============================================================
    // INITIALIZATION
    // ============================================================

    initial begin

        reset_wr_count = 0;
        reset_rd_count = 0;

        write_accept_count = 0;
        write_blocked_count = 0;

        read_accept_count = 0;
        read_blocked_count = 0;

        empty_count = 0;
        not_empty_count = 0;

        full_count = 0;
        not_full_count = 0;

        empty_to_not_empty = 0;
        not_empty_to_empty = 0;

        not_full_to_full = 0;
        full_to_not_full = 0;

        previous_empty = 1'b1;
        previous_full  = 1'b0;

    end

    // ============================================================
    // WRITE-DOMAIN COVERAGE
    // ============================================================

    always @(posedge wr_clk) begin

        // --------------------------------------------------------
        // RESET COVERAGE
        // --------------------------------------------------------

        if (!wr_rst_n) begin

            reset_wr_count = reset_wr_count + 1;

        end

        // --------------------------------------------------------
        // WRITE COVERAGE
        // --------------------------------------------------------

        if (wr_rst_n) begin

            if (wr_en && !full) begin

                write_accept_count =
                    write_accept_count + 1;

            end

            if (wr_en && full) begin

                write_blocked_count =
                    write_blocked_count + 1;

            end

        end

        // --------------------------------------------------------
        // FULL / NOT FULL COVERAGE
        // --------------------------------------------------------

        if (full) begin

            full_count = full_count + 1;

        end
        else begin

            not_full_count = not_full_count + 1;

        end

        // --------------------------------------------------------
        // FULL TRANSITION COVERAGE
        // --------------------------------------------------------

        if (!previous_full && full) begin

            not_full_to_full =
                not_full_to_full + 1;

        end

        if (previous_full && !full) begin

            full_to_not_full =
                full_to_not_full + 1;

        end

        previous_full = full;

    end

    // ============================================================
    // READ-DOMAIN COVERAGE
    // ============================================================

    always @(posedge rd_clk) begin

        // --------------------------------------------------------
        // RESET COVERAGE
        // --------------------------------------------------------

        if (!rd_rst_n) begin

            reset_rd_count = reset_rd_count + 1;

        end

        // --------------------------------------------------------
        // READ COVERAGE
        // --------------------------------------------------------

        if (rd_rst_n) begin

            if (rd_en && !empty) begin

                read_accept_count =
                    read_accept_count + 1;

            end

            if (rd_en && empty) begin

                read_blocked_count =
                    read_blocked_count + 1;

            end

        end

        // --------------------------------------------------------
        // EMPTY / NOT EMPTY COVERAGE
        // --------------------------------------------------------

        if (empty) begin

            empty_count = empty_count + 1;

        end
        else begin

            not_empty_count =
                not_empty_count + 1;

        end

        // --------------------------------------------------------
        // EMPTY TRANSITION COVERAGE
        // --------------------------------------------------------

        if (previous_empty && !empty) begin

            empty_to_not_empty =
                empty_to_not_empty + 1;

        end

        if (!previous_empty && empty) begin

            not_empty_to_empty =
                not_empty_to_empty + 1;

        end

        previous_empty = empty;

    end

    // ============================================================
    // COVERAGE REPORT
    // ============================================================

    task print_coverage;

        integer total_bins;
        integer hit_bins;
        integer coverage_percent;

        begin

            $display("");
            $display("================================================");
            $display("       ASYNC FIFO FUNCTIONAL COVERAGE");
            $display("================================================");

            // ----------------------------------------------------
            // RESET
            // ----------------------------------------------------

            $display("");
            $display("RESET COVERAGE");

            if (reset_wr_count > 0)
                $display("  Write reset              : HIT");
            else
                $display("  Write reset              : MISS");

            if (reset_rd_count > 0)
                $display("  Read reset               : HIT");
            else
                $display("  Read reset               : MISS");

            // ----------------------------------------------------
            // WRITE
            // ----------------------------------------------------

            $display("");
            $display("WRITE COVERAGE");

            if (write_accept_count > 0)
                $display("  Write accepted           : HIT");
            else
                $display("  Write accepted           : MISS");

            if (write_blocked_count > 0)
                $display("  Write blocked/full       : HIT");
            else
                $display("  Write blocked/full       : MISS");

            // ----------------------------------------------------
            // READ
            // ----------------------------------------------------

            $display("");
            $display("READ COVERAGE");

            if (read_accept_count > 0)
                $display("  Read accepted            : HIT");
            else
                $display("  Read accepted            : MISS");

            if (read_blocked_count > 0)
                $display("  Read blocked/empty       : HIT");
            else
                $display("  Read blocked/empty       : MISS");

            // ----------------------------------------------------
            // FIFO STATE
            // ----------------------------------------------------

            $display("");
            $display("FIFO STATE COVERAGE");

            if (empty_count > 0)
                $display("  EMPTY                    : HIT");
            else
                $display("  EMPTY                    : MISS");

            if (not_empty_count > 0)
                $display("  NOT EMPTY                : HIT");
            else
                $display("  NOT EMPTY                : MISS");

            if (full_count > 0)
                $display("  FULL                     : HIT");
            else
                $display("  FULL                     : MISS");

            if (not_full_count > 0)
                $display("  NOT FULL                 : HIT");
            else
                $display("  NOT FULL                 : MISS");

            // ----------------------------------------------------
            // TRANSITIONS
            // ----------------------------------------------------

            $display("");
            $display("FIFO TRANSITION COVERAGE");

            if (empty_to_not_empty > 0)
                $display("  EMPTY -> NOT EMPTY       : HIT");
            else
                $display("  EMPTY -> NOT EMPTY       : MISS");

            if (not_empty_to_empty > 0)
                $display("  NOT EMPTY -> EMPTY       : HIT");
            else
                $display("  NOT EMPTY -> EMPTY       : MISS");

            if (not_full_to_full > 0)
                $display("  NOT FULL -> FULL         : HIT");
            else
                $display("  NOT FULL -> FULL         : MISS");

            if (full_to_not_full > 0)
                $display("  FULL -> NOT FULL         : HIT");
            else
                $display("  FULL -> NOT FULL         : MISS");

            // ----------------------------------------------------
            // CALCULATE COVERAGE
            // ----------------------------------------------------

            total_bins = 16;
            hit_bins   = 0;

            if (reset_wr_count > 0)
                hit_bins = hit_bins + 1;

            if (reset_rd_count > 0)
                hit_bins = hit_bins + 1;

            if (write_accept_count > 0)
                hit_bins = hit_bins + 1;

            if (write_blocked_count > 0)
                hit_bins = hit_bins + 1;

            if (read_accept_count > 0)
                hit_bins = hit_bins + 1;

            if (read_blocked_count > 0)
                hit_bins = hit_bins + 1;

            if (empty_count > 0)
                hit_bins = hit_bins + 1;

            if (not_empty_count > 0)
                hit_bins = hit_bins + 1;

            if (full_count > 0)
                hit_bins = hit_bins + 1;

            if (not_full_count > 0)
                hit_bins = hit_bins + 1;

            if (empty_to_not_empty > 0)
                hit_bins = hit_bins + 1;

            if (not_empty_to_empty > 0)
                hit_bins = hit_bins + 1;

            if (not_full_to_full > 0)
                hit_bins = hit_bins + 1;

            if (full_to_not_full > 0)
                hit_bins = hit_bins + 1;

            // Four state/reset items are counted separately above,
            // therefore total_bins is corrected to the actual
            // number of bins.

            total_bins = 14;

            coverage_percent =
                (hit_bins * 100) / total_bins;

            // ----------------------------------------------------
            // SUMMARY
            // ----------------------------------------------------

            $display("");
            $display("------------------------------------------------");
            $display("Coverage bins hit = %0d / %0d",
                     hit_bins,
                     total_bins);

            $display("Functional Coverage = %0d%%",
                     coverage_percent);
            $display("------------------------------------------------");

            if (coverage_percent == 100) begin

                $display("COVERAGE STATUS : 100%% ACHIEVED");

            end
            else begin

                $display("COVERAGE STATUS : ADDITIONAL TESTS REQUIRED");

            end

            $display("================================================");
            $display("");

        end

    endtask

endmodule
