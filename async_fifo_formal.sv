`timescale 1ns/1ps

module async_fifo_formal #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
);

    // ============================================================
    // CLOCKS
    // ============================================================

    reg wr_clk;
    reg rd_clk;

    // ============================================================
    // RESET
    // ============================================================

    reg wr_rst_n;
    reg rd_rst_n;

    // ============================================================
    // FIFO INPUTS
    // ============================================================

    reg wr_en;
    reg rd_en;

    reg [DATA_WIDTH-1:0] wr_data;

    // ============================================================
    // FIFO OUTPUTS
    // ============================================================

    wire [DATA_WIDTH-1:0] rd_data;

    wire full;
    wire empty;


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
        .empty     (empty)
    );


    // ============================================================
    // FORMAL CLOCK GENERATION
    //
    // Two independent clocks.
    // ============================================================

    always #1 wr_clk = ~wr_clk;

    always #2 rd_clk = ~rd_clk;


    // ============================================================
    // INITIAL VALUES
    // ============================================================

    initial begin

        wr_clk   = 1'b0;
        rd_clk   = 1'b0;

        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;

    end


    // ============================================================
    // FORMAL INPUTS
    // ============================================================

    always @(*) begin

        wr_en   = $anyseq;
        rd_en   = $anyseq;
        wr_data = $anyseq;

    end


    // ============================================================
    // RESET ASSUMPTIONS
    //
    // Keep reset active initially.
    // ============================================================

    initial begin

        assume(wr_rst_n == 1'b0);
        assume(rd_rst_n == 1'b0);

    end


    // ============================================================
    // RELEASE RESET
    //
    // After initial reset period, reset can become active-high.
    // ============================================================

    reg [3:0] reset_count;

    initial begin
        reset_count = 4'd0;
    end

    always @(posedge wr_clk) begin

        if (reset_count != 4'd10)
            reset_count <= reset_count + 1'b1;

    end

    always @(*) begin

        if (reset_count >= 4'd4) begin

            assume(wr_rst_n == 1'b1);
            assume(rd_rst_n == 1'b1);

        end

    end


    // ============================================================
    // PROPERTY 1
    //
    // FIFO must start EMPTY after reset.
    // ============================================================

    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            assert(empty == 1'b1);

        end

    end


    // ============================================================
    // PROPERTY 2
    //
    // FIFO must start NOT FULL after reset.
    // ============================================================

    always @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            assert(full == 1'b0);

        end

    end


    // ============================================================
    // PROPERTY 3
    //
    // Write pointer reset.
    // ============================================================

    always @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            assert(dut.wr_ptr_bin == '0);

        end

    end


    // ============================================================
    // PROPERTY 4
    //
    // Read pointer reset.
    // ============================================================

    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            assert(dut.rd_ptr_bin == '0);

        end

    end


    // ============================================================
    // PROPERTY 5
    //
    // Write pointer must not advance if FIFO is FULL.
    // ============================================================

    always @(posedge wr_clk) begin

        if (wr_rst_n && full && wr_en) begin

            assert(
                dut.wr_ptr_bin_next ==
                dut.wr_ptr_bin
            );

        end

    end


    // ============================================================
    // PROPERTY 6
    //
    // Read pointer must not advance if FIFO is EMPTY.
    // ============================================================

    always @(posedge rd_clk) begin

        if (rd_rst_n && empty && rd_en) begin

            assert(
                dut.rd_ptr_bin_next ==
                dut.rd_ptr_bin
            );

        end

    end


    // ============================================================
    // PROPERTY 7
    //
    // Valid write advances pointer by exactly one.
    // ============================================================

    always @(posedge wr_clk) begin

        if (wr_rst_n) begin

            if (wr_en && !full) begin

                assert(
                    dut.wr_ptr_bin_next ==
                    dut.wr_ptr_bin + 1'b1
                );

            end

        end

    end


    // ============================================================
    // PROPERTY 8
    //
    // Valid read advances pointer by exactly one.
    // ============================================================

    always @(posedge rd_clk) begin

        if (rd_rst_n) begin

            if (rd_en && !empty) begin

                assert(
                    dut.rd_ptr_bin_next ==
                    dut.rd_ptr_bin + 1'b1
                );

            end

        end

    end


    // ============================================================
    // PROPERTY 9
    //
    // Binary to Gray conversion for WRITE pointer.
    // ============================================================

    always @(*) begin

        assert(
            dut.wr_ptr_gray ==
            (
                dut.wr_ptr_bin ^
                (dut.wr_ptr_bin >> 1)
            )
        );

    end


    // ============================================================
    // PROPERTY 10
    //
    // Binary to Gray conversion for READ pointer.
    // ============================================================

    always @(*) begin

        assert(
            dut.rd_ptr_gray ==
            (
                dut.rd_ptr_bin ^
                (dut.rd_ptr_bin >> 1)
            )
        );

    end


    // ============================================================
    // PROPERTY 11
    //
    // Next WRITE Gray pointer conversion.
    // ============================================================

    always @(*) begin

        assert(
            dut.wr_ptr_gray_next ==
            (
                dut.wr_ptr_bin_next ^
                (dut.wr_ptr_bin_next >> 1)
            )
        );

    end


    // ============================================================
    // PROPERTY 12
    //
    // Next READ Gray pointer conversion.
    // ============================================================

    always @(*) begin

        assert(
            dut.rd_ptr_gray_next ==
            (
                dut.rd_ptr_bin_next ^
                (dut.rd_ptr_bin_next >> 1)
            )
        );

    end


    // ============================================================
    // PROPERTY 13
    //
    // EMPTY_NEXT equation.
    // ============================================================

    always @(*) begin

        assert(
            dut.empty_next ==
            (
                dut.rd_ptr_gray_next ==
                dut.wr_ptr_gray_sync2
            )
        );

    end


    // ============================================================
    // PROPERTY 14
    //
    // FULL_NEXT equation.
    // ============================================================

    always @(*) begin

        assert(
            dut.full_next ==
            (
                dut.wr_ptr_gray_next ==
                {
                    ~dut.rd_ptr_gray_sync2[ADDR_WIDTH:
                                             ADDR_WIDTH-1],

                    dut.rd_ptr_gray_sync2[ADDR_WIDTH-2:0]
                }
            )
        );

    end


    // ============================================================
    // PROPERTY 15
    //
    // If no valid read occurs, rd_data remains stable.
    // ============================================================

    reg [DATA_WIDTH-1:0] previous_rd_data;

    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            previous_rd_data <= '0;

        end
        else begin

            if (!(rd_en && !empty)) begin

                assert(
                    rd_data == previous_rd_data
                );

            end

            previous_rd_data <= rd_data;

        end

    end


    // ============================================================
    // COVER 1
    //
    // Reach a valid WRITE.
    // ============================================================

    always @(posedge wr_clk) begin

        if (wr_rst_n && wr_en && !full) begin

            cover(1'b1);

        end

    end


    // ============================================================
    // COVER 2
    //
    // Reach a valid READ.
    // ============================================================

    always @(posedge rd_clk) begin

        if (rd_rst_n && rd_en && !empty) begin

            cover(1'b1);

        end

    end


    // ============================================================
    // COVER 3
    //
    // Reach FULL.
    // ============================================================

    always @(posedge wr_clk) begin

        if (wr_rst_n) begin

            cover(full);

        end

    end


    // ============================================================
    // COVER 4
    //
    // Reach EMPTY.
    // ============================================================

    always @(posedge rd_clk) begin

        if (rd_rst_n) begin

            cover(empty);

        end

    end

endmodule
