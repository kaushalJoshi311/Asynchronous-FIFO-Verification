module async_fifo_sva #(
    parameter DATA_WIDTH = 8
)(
    input logic wr_clk,
    input logic wr_rst_n,
    input logic wr_en,
    input logic full,

    input logic rd_clk,
    input logic rd_rst_n,
    input logic rd_en,
    input logic empty
);

    // ------------------------------------------------------------
    // Write-domain checks
    // ------------------------------------------------------------

    always @(posedge wr_clk) begin

        // During reset FIFO must not be FULL
        if (!wr_rst_n) begin
            assert (!full)
                else $error("[%0t] ASSERTION FAILED: FULL during reset",
                            $time);
        end

        // If FIFO is FULL, a write must not be accepted
        if (wr_rst_n && full && wr_en) begin
            $error("[%0t] ASSERTION FAILED: WRITE attempted while FULL",
                   $time);
        end
    end


    // ------------------------------------------------------------
    // Read-domain checks
    // ------------------------------------------------------------

    always @(posedge rd_clk) begin

        // During reset FIFO must be EMPTY
        if (!rd_rst_n) begin
            assert (empty)
                else $error("[%0t] ASSERTION FAILED: EMPTY during reset",
                            $time);
        end

        // If FIFO is EMPTY, a read must not be accepted
        if (rd_rst_n && empty && rd_en) begin
            $error("[%0t] ASSERTION FAILED: READ attempted while EMPTY",
                   $time);
        end
    end

endmodule
