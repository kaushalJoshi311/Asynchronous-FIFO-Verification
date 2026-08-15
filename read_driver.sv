class read_driver extends uvm_driver #(fifo_transaction);

    `uvm_component_utils(read_driver)

    virtual fifo_if vif;

    function new(
        string name = "read_driver",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual fifo_if)::get(
                this,
                "",
                "vif",
                vif
            )) begin

            `uvm_fatal(
                "NOVIF",
                "Read driver: virtual interface not found"
            )

        end

    endfunction


    task run_phase(uvm_phase phase);

        fifo_transaction tr;

        forever begin

            seq_item_port.get_next_item(tr);

            vif.rd_en <= 1'b0;

            if (tr.operation == 2) begin

                @(posedge vif.rd_clk);

                if (!vif.empty) begin

                    vif.rd_en <= 1'b1;

                    `uvm_info(
                        "READ_DRIVER",
                        "READ REQUEST",
                        UVM_MEDIUM
                    )

                end
                else begin

                    `uvm_info(
                        "READ_DRIVER",
                        "READ BLOCKED - FIFO EMPTY",
                        UVM_MEDIUM
                    )

                end

                @(posedge vif.rd_clk);

                vif.rd_en <= 1'b0;

            end

            seq_item_port.item_done();

        end

    endtask

endclass
