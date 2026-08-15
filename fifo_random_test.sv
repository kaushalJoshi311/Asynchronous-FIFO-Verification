class fifo_random_test extends uvm_test;

    `uvm_component_utils(fifo_random_test)

    fifo_env env;


    function new(
        string name = "fifo_random_test",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    //========================================================
    // BUILD
    //========================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        env =
            fifo_env::type_id::create(
                "env",
                this
            );

    endfunction


    //========================================================
    // RUN
    //========================================================

    task run_phase(uvm_phase phase);

        fifo_transaction tr;

        phase.raise_objection(this);

        `uvm_info(
            "TEST",
            "============================================",
            UVM_NONE
        )

        `uvm_info(
            "TEST",
            "      UVM CONSTRAINED RANDOM FIFO TEST",
            UVM_NONE
        )

        `uvm_info(
            "TEST",
            "============================================",
            UVM_NONE
        )

        repeat (100) begin

            tr =
                fifo_transaction::type_id::create(
                    "tr"
                );

            assert(
                tr.randomize() with {

                    operation inside {0,1,2};

                    data inside {
                        [8'h00:8'hFF]
                    };

                }
            )
            else begin

                `uvm_error(
                    "RANDOMIZE",
                    "Randomization failed"
                )

            end

            if (tr.operation == 1) begin

                env.wr_agent.seqr.start_item(tr);

                env.wr_agent.seqr.finish_item(tr);

            end
            else if (tr.operation == 2) begin

                env.rd_agent.seqr.start_item(tr);

                env.rd_agent.seqr.finish_item(tr);

            end
            else begin

                #10ns;

                `uvm_info(
                    "TEST",
                    "IDLE operation",
                    UVM_LOW
                )

            end

        end

        #500ns;

        phase.drop_objection(this);

    endtask


    //========================================================
    // REPORT
    //========================================================

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        if (env.scoreboard.errors == 0) begin

            `uvm_info(
                "FINAL",
                "****************************************",
                UVM_NONE
            )

            `uvm_info(
                "FINAL",
                "       UVM TEST PASSED",
                UVM_NONE
            )

            `uvm_info(
                "FINAL",
                "****************************************",
                UVM_NONE
            )

        end
        else begin

            `uvm_error(
                "FINAL",
                $sformatf(
                    "UVM TEST FAILED - ERRORS = %0d",
                    env.scoreboard.errors
                )
            )

        end

    endfunction

endclass
