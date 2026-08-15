module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    // ============================================================
    // WRITE CLOCK DOMAIN
    // ============================================================

    input  logic                  wr_clk,
    input  logic                  wr_rst_n,
    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,
    output logic                  full,

    // ============================================================
    // READ CLOCK DOMAIN
    // ============================================================

    input  logic                  rd_clk,
    input  logic                  rd_rst_n,
    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,
    output logic                  empty
);

    // ============================================================
    // FIFO PARAMETERS
    // ============================================================

    localparam FIFO_DEPTH = (1 << ADDR_WIDTH);


    // ============================================================
    // FIFO MEMORY
    // ============================================================

    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];


    // ============================================================
    // BINARY POINTERS
    // ============================================================

    logic [ADDR_WIDTH:0] wr_ptr_bin;
    logic [ADDR_WIDTH:0] rd_ptr_bin;


    // ============================================================
    // GRAY POINTERS
    // ============================================================

    logic [ADDR_WIDTH:0] wr_ptr_gray;
    logic [ADDR_WIDTH:0] rd_ptr_gray;


    // ============================================================
    // SYNCHRONIZED READ POINTER
    // WRITE CLOCK DOMAIN
    // ============================================================

    logic [ADDR_WIDTH:0] rd_ptr_gray_sync1;
    logic [ADDR_WIDTH:0] rd_ptr_gray_sync2;


    // ============================================================
    // SYNCHRONIZED WRITE POINTER
    // READ CLOCK DOMAIN
    // ============================================================

    logic [ADDR_WIDTH:0] wr_ptr_gray_sync1;
    logic [ADDR_WIDTH:0] wr_ptr_gray_sync2;


    // ============================================================
    // NEXT-STATE SIGNALS
    // ============================================================

    logic [ADDR_WIDTH:0] wr_ptr_bin_next;
    logic [ADDR_WIDTH:0] rd_ptr_bin_next;

    logic [ADDR_WIDTH:0] wr_ptr_gray_next;
    logic [ADDR_WIDTH:0] rd_ptr_gray_next;

    logic full_next;
    logic empty_next;


    // ============================================================
    // WRITE BINARY → GRAY
    // ============================================================

    always_comb begin

        wr_ptr_gray_next =
            wr_ptr_bin_next ^
            (wr_ptr_bin_next >> 1);

    end


    // ============================================================
    // READ BINARY → GRAY
    // ============================================================

    always_comb begin

        rd_ptr_gray_next =
            rd_ptr_bin_next ^
            (rd_ptr_bin_next >> 1);

    end


    // ============================================================
    // WRITE POINTER NEXT STATE
    // ============================================================

    always_comb begin

        wr_ptr_bin_next = wr_ptr_bin;

        if (wr_en && !full)
            wr_ptr_bin_next =
                wr_ptr_bin + 1'b1;

    end


    // ============================================================
    // WRITE POINTER REGISTER
    // ============================================================

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin

        if (!wr_rst_n) begin

            wr_ptr_bin  <= '0;
            wr_ptr_gray <= '0;

        end
        else begin

            wr_ptr_bin  <= wr_ptr_bin_next;
            wr_ptr_gray <= wr_ptr_gray_next;

        end

    end


    // ============================================================
    // WRITE MEMORY
    // ============================================================

    always_ff @(posedge wr_clk) begin

        if (wr_en && !full)
            mem[wr_ptr_bin[ADDR_WIDTH-1:0]] <= wr_data;

    end


    // ============================================================
    // READ POINTER NEXT STATE
    // ============================================================

    always_comb begin

        rd_ptr_bin_next = rd_ptr_bin;

        if (rd_en && !empty)
            rd_ptr_bin_next =
                rd_ptr_bin + 1'b1;

    end


    // ============================================================
    // READ POINTER REGISTER
    // ============================================================

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin

        if (!rd_rst_n) begin

            rd_ptr_bin  <= '0;
            rd_ptr_gray <= '0;

        end
        else begin

            rd_ptr_bin  <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;

        end

    end


    // ============================================================
    // READ MEMORY
    // ============================================================

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin

        if (!rd_rst_n)

            rd_data <= '0;

        else if (rd_en && !empty)

            rd_data <=
                mem[rd_ptr_bin[ADDR_WIDTH-1:0]];

    end


    // ============================================================
    // READ POINTER → WRITE CLOCK DOMAIN
    // 2-FLIP-FLOP SYNCHRONIZER
    // ============================================================

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin

        if (!wr_rst_n) begin

            rd_ptr_gray_sync1 <= '0;
            rd_ptr_gray_sync2 <= '0;

        end
        else begin

            rd_ptr_gray_sync1 <= rd_ptr_gray;
            rd_ptr_gray_sync2 <= rd_ptr_gray_sync1;

        end

    end


    // ============================================================
    // WRITE POINTER → READ CLOCK DOMAIN
    // 2-FLIP-FLOP SYNCHRONIZER
    // ============================================================

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin

        if (!rd_rst_n) begin

            wr_ptr_gray_sync1 <= '0;
            wr_ptr_gray_sync2 <= '0;

        end
        else begin

            wr_ptr_gray_sync1 <= wr_ptr_gray;
            wr_ptr_gray_sync2 <= wr_ptr_gray_sync1;

        end

    end


    // ============================================================
    // EMPTY DETECTION
    // ============================================================

    always_comb begin

        empty_next =
            (rd_ptr_gray_next ==
             wr_ptr_gray_sync2);

    end


    // ============================================================
    // EMPTY REGISTER
    // ============================================================

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin

        if (!rd_rst_n)

            empty <= 1'b1;

        else

            empty <= empty_next;

    end


    // ============================================================
    // FULL DETECTION
    // ============================================================

    always_comb begin

        full_next =
            (wr_ptr_gray_next ==
             {
                 ~rd_ptr_gray_sync2[ADDR_WIDTH:
                                     ADDR_WIDTH-1],

                 rd_ptr_gray_sync2[ADDR_WIDTH-2:0]
             });

    end


    // ============================================================
    // FULL REGISTER
    // ============================================================

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin

        if (!wr_rst_n)

            full <= 1'b0;

        else

            full <= full_next;

    end


    // ============================================================
    // FORMAL VISIBILITY
    // ============================================================

`ifdef FORMAL

    wire [ADDR_WIDTH:0] f_wr_ptr_bin =
        wr_ptr_bin;

    wire [ADDR_WIDTH:0] f_rd_ptr_bin =
        rd_ptr_bin;

    wire [ADDR_WIDTH:0] f_wr_ptr_gray =
        wr_ptr_gray;

    wire [ADDR_WIDTH:0] f_rd_ptr_gray =
        rd_ptr_gray;

    wire [ADDR_WIDTH:0] f_wr_ptr_bin_next =
        wr_ptr_bin_next;

    wire [ADDR_WIDTH:0] f_rd_ptr_bin_next =
        rd_ptr_bin_next;

    wire [ADDR_WIDTH:0] f_wr_ptr_gray_next =
        wr_ptr_gray_next;

    wire [ADDR_WIDTH:0] f_rd_ptr_gray_next =
        rd_ptr_gray_next;

    wire [ADDR_WIDTH:0] f_rd_ptr_gray_sync2 =
        rd_ptr_gray_sync2;

    wire [ADDR_WIDTH:0] f_wr_ptr_gray_sync2 =
        wr_ptr_gray_sync2;

    wire f_empty_next =
        empty_next;

    wire f_full_next =
        full_next;

`endif

endmodule
