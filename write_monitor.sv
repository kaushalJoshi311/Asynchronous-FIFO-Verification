class write_monitor extends uvm_monitor;

    `uvm_component_utils(write_monitor)

    virtual fifo_if vif;

    uvm_analysis_port #(fifo_transaction) analysis_port;


    function new(
        string name = "write_monitor",
        uvm_component parent = null
    );

        super.new(name, parent);

        analysis_port =
            new("analysis_port", this);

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
                "Write monitor: virtual interface not found"
            )

        end

    endfunction


    task run_phase(uvm_phase phase);

        fifo_transaction tr;

        forever begin

            @(posedge vif.wr_clk);

            if (vif.wr_en && !vif.full) begin

                tr = fifo_transaction::type_id::create("tr");

                tr.operation = 1;
                tr.data      = vif.wr_data;

                analysis_port.write(tr);

                `uvm_info(
                    "WRITE_MONITOR",
                    $sformatf(
                        "Successful WRITE = 0x%02h",
                        vif.wr_data
                    ),
                    UVM_MEDIUM
                )

            end

        end

    endtask

endclass
