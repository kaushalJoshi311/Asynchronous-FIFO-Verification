class fifo_random_sequence extends uvm_sequence #(fifo_transaction);

    `uvm_object_utils(fifo_random_sequence)


    function new(
        string name = "fifo_random_sequence"
    );

        super.new(name);

    endfunction


    task body();

        fifo_transaction tr;

        repeat (200) begin

            tr = fifo_transaction::type_id::create(
                "tr"
            );

            start_item(tr);

            assert(
                tr.randomize() with {

                    operation inside {0,1,2};

                    data inside {[8'h00:8'hFF]};

                }
            )
            else begin

                `uvm_error(
                    "RANDOMIZE",
                    "Transaction randomization failed"
                )

            end

            finish_item(tr);

        end

    endtask

endclass
