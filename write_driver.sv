class write_driver extends uvm_driver #(fifo_transaction);

    `uvm_component_utils(write_driver)

    virtual fifo_if vif;

    function new(
        string name = "write_driver",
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
                "Write driver: virtual interface not found"
            )

        end

    endfunction


    task run_phase(uvm_phase phase);

        fifo_transaction tr;

        forever begin

            seq_item_port.get_next_item(tr);

            // Default values
            vif.wr_en   <= 1'b0;
            vif.wr_data <= tr.data;

            // WRITE
            if (tr.operation == 1) begin

                @(posedge vif.wr_clk);

                if (!vif.full) begin

                    vif.wr_en <= 1'b1;

                    `uvm_info(
                        "WRITE_DRIVER",
                        $sformatf(
                            "WRITE DATA = 0x%02h",
                            tr.data
                        ),
                        UVM_MEDIUM
                    )

                end
                else begin

                    `uvm_info(
                        "WRITE_DRIVER",
                        $sformatf(
                            "WRITE BLOCKED - FIFO FULL, DATA = 0x%02h",
                            tr.data
                        ),
                        UVM_MEDIUM
                    )

                end

                @(posedge vif.wr_clk);

                vif.wr_en <= 1'b0;

            end

            seq_item_port.item_done();

        end

    endtask

endclass
