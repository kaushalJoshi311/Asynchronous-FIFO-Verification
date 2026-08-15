class fifo_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(fifo_scoreboard)

    //========================================================
    // Analysis FIFOs
    //========================================================

    uvm_tlm_analysis_fifo #(fifo_transaction) write_fifo;
    uvm_tlm_analysis_fifo #(fifo_transaction) read_fifo;

    //========================================================
    // Reference FIFO
    //========================================================

    bit [7:0] reference_queue[$];

    //========================================================
    // Statistics
    //========================================================

    int total_writes;
    int total_reads;

    int successful_writes;
    int successful_reads;

    int errors;

    //========================================================
    // Constructor
    //========================================================

    function new(
        string name = "fifo_scoreboard",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction

    //========================================================
    // BUILD
    //========================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        write_fifo =
            new("write_fifo", this);

        read_fifo =
            new("read_fifo", this);

    endfunction

    //========================================================
    // RUN
    //========================================================

    task run_phase(uvm_phase phase);

        fork

            process_writes();

            process_reads();

        join

    endtask

    //========================================================
    // WRITE PROCESSING
    //========================================================

    task process_writes();

        fifo_transaction tr;

        forever begin

            write_fifo.get(tr);

            total_writes++;

            reference_queue.push_back(tr.data);

            successful_writes++;

            `uvm_info(
                "SCOREBOARD",
                $sformatf(
                    "WRITE accepted DATA=0x%02h REF_SIZE=%0d",
                    tr.data,
                    reference_queue.size()
                ),
                UVM_MEDIUM
            )

        end

    endtask

    //========================================================
    // READ PROCESSING
    //========================================================

    task process_reads();

        fifo_transaction tr;

        bit [7:0] expected;

        forever begin

            read_fifo.get(tr);

            total_reads++;

            if (reference_queue.size() == 0) begin

                `uvm_error(
                    "SCOREBOARD",
                    $sformatf(
                        "READ received but reference FIFO EMPTY, DUT_DATA=0x%02h",
                        tr.data
                    )
                )

                errors++;

            end
            else begin

                expected =
                    reference_queue.pop_front();

                if (tr.data !== expected) begin

                    `uvm_error(
                        "SCOREBOARD",
                        $sformatf(
                            "DATA MISMATCH: DUT=0x%02h EXPECTED=0x%02h",
                            tr.data,
                            expected
                        )
                    )

                    errors++;

                end
                else begin

                    successful_reads++;

                    `uvm_info(
                        "SCOREBOARD",
                        $sformatf(
                            "DATA MATCH: DUT=0x%02h EXPECTED=0x%02h",
                            tr.data,
                            expected
                        ),
                        UVM_MEDIUM
                    )

                end

            end

        end

    endtask

    //========================================================
    // REPORT
    //========================================================

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info(
            "SCOREBOARD",
            "============================================",
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf(
                "TOTAL WRITES       = %0d",
                total_writes
            ),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf(
                "TOTAL READS        = %0d",
                total_reads
            ),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf(
                "SUCCESSFUL WRITES  = %0d",
                successful_writes
            ),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf(
                "SUCCESSFUL READS   = %0d",
                successful_reads
            ),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf(
                "REFERENCE SIZE     = %0d",
                reference_queue.size()
            ),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf(
                "ERRORS             = %0d",
                errors
            ),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            "============================================",
            UVM_NONE
        )

    endfunction

endclass
