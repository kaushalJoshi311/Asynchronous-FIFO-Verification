class read_monitor extends uvm_monitor;

    `uvm_component_utils(read_monitor)

    virtual fifo_if vif;

    uvm_analysis_port #(fifo_transaction) analysis_port;


    function new(
        string name = "read_monitor",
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
                "Read monitor: virtual interface not found"
            )

        end

    endfunction


    task run_phase(uvm_phase phase);

        fifo_transaction tr;

        forever begin

            @(posedge vif.rd_clk);

            if (vif.rd_en && !vif.empty) begin

                tr = fifo_transaction::type_id::create("tr");

                tr.operation = 2;
                tr.data      = vif.rd_data;

                analysis_port.write(tr);

                `uvm_info(
                    "READ_MONITOR",
                    $sformatf(
                        "Successful READ = 0x%02h",
                        vif.rd_data
                    ),
                    UVM_MEDIUM
                )

            end

        end

    endtask

endclass
