`ifndef FIFO_TRANSACTION_SV
`define FIFO_TRANSACTION_SV

class fifo_transaction extends uvm_sequence_item;

    // ------------------------------------------------------------
    // Transaction fields
    // ------------------------------------------------------------

    rand bit                 wr_en;
    rand bit [7:0]           wr_data;

    rand bit                 rd_en;

    bit                      full;
    bit                      empty;

    bit [7:0]                rd_data;

    // ------------------------------------------------------------
    // Constraints
    // ------------------------------------------------------------

    constraint c_valid_write {
        wr_en dist {
            1 := 70,
            0 := 30
        };
    }

    constraint c_valid_read {
        rd_en dist {
            1 := 70,
            0 := 30
        };
    }

    // ------------------------------------------------------------
    // UVM factory registration
    // ------------------------------------------------------------

    `uvm_object_utils(fifo_transaction)

    // ------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------

    function new(string name = "fifo_transaction");
        super.new(name);
    endfunction

    // ------------------------------------------------------------
    // Convert transaction to readable string
    // ------------------------------------------------------------

    function string convert2string();

        return $sformatf(
            "wr_en=%0b wr_data=0x%02h rd_en=%0b rd_data=0x%02h full=%0b empty=%0b",
            wr_en,
            wr_data,
            rd_en,
            rd_data,
            full,
            empty
        );

    endfunction

endclass

`endif
