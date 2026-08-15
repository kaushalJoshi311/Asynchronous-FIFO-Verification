class fifo_coverage extends uvm_component;

    `uvm_component_utils(fifo_coverage)

    virtual fifo_if vif;

    //========================================================
    // Coverage variables
    //========================================================

    bit write_event;
    bit read_event;

    bit full_event;
    bit empty_event;

    bit overflow_event;
    bit underflow_event;

    bit simultaneous_event;
    bit idle_event;

    //========================================================
    // COVERGROUP
    //========================================================

    covergroup fifo_cg;

        WRITE_CP:
        coverpoint write_event {

            bins write =
                {1};

        }

        READ_CP:
        coverpoint read_event {

            bins read =
                {1};

        }

        FULL_CP:
        coverpoint full_event {

            bins full =
                {1};

        }

        EMPTY_CP:
        coverpoint empty_event {

            bins empty =
                {1};

        }

        OVERFLOW_CP:
        coverpoint overflow_event {

            bins overflow =
                {1};

        }

        UNDERFLOW_CP:
        coverpoint underflow_event {

            bins underflow =
                {1};

        }

        SIMULTANEOUS_CP:
        coverpoint simultaneous_event {

            bins simultaneous =
                {1};

        }

        IDLE_CP:
        coverpoint idle_event {

            bins idle =
                {1};

        }

    endgroup

    //========================================================
    // CONSTRUCTOR
    //========================================================

    function new(
        string name = "fifo_coverage",
        uvm_component parent = null
    );

        super.new(name, parent);

        fifo_cg = new();

    endfunction

    //========================================================
    // BUILD
    //========================================================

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
                "Coverage: virtual interface not found"
            )

        end

    endfunction

    //========================================================
    // COVERAGE SAMPLING
    //========================================================

    task run_phase(uvm_phase phase);

        forever begin

            @(posedge vif.wr_clk or
              posedge vif.rd_clk);

            write_event =
                vif.wr_en && !vif.full;

            read_event =
                vif.rd_en && !vif.empty;

            full_event =
                vif.full;

            empty_event =
                vif.empty;

            overflow_event =
                vif.wr_en && vif.full;

            underflow_event =
                vif.rd_en && vif.empty;

            simultaneous_event =
                write_event && read_event;

            idle_event =
                !write_event && !read_event;

            fifo_cg.sample();

        end

    endtask

    //========================================================
    // REPORT
    //========================================================

    function void report_phase(uvm_phase phase);

        real coverage;

        super.report_phase(phase);

        coverage =
            fifo_cg.get_coverage();

        `uvm_info(
            "COVERAGE",
            "============================================",
            UVM_NONE
        )

        `uvm_info(
            "COVERAGE",
            $sformatf(
                "FIFO FUNCTIONAL COVERAGE = %.2f%%",
                coverage
            ),
            UVM_NONE
        )

        `uvm_info(
            "COVERAGE",
            "============================================",
            UVM_NONE
        )

    endfunction

endclassclass fifo_coverage extends uvm_component;

    `uvm_component_utils(fifo_coverage)

    virtual fifo_if vif;

    //========================================================
    // Coverage variables
    //========================================================

    bit write_event;
    bit read_event;

    bit full_event;
    bit empty_event;

    bit overflow_event;
    bit underflow_event;

    bit simultaneous_event;
    bit idle_event;

    //========================================================
    // COVERGROUP
    //========================================================

    covergroup fifo_cg;

        WRITE_CP:
        coverpoint write_event {

            bins write =
                {1};

        }

        READ_CP:
        coverpoint read_event {

            bins read =
                {1};

        }

        FULL_CP:
        coverpoint full_event {

            bins full =
                {1};

        }

        EMPTY_CP:
        coverpoint empty_event {

            bins empty =
                {1};

        }

        OVERFLOW_CP:
        coverpoint overflow_event {

            bins overflow =
                {1};

        }

        UNDERFLOW_CP:
        coverpoint underflow_event {

            bins underflow =
                {1};

        }

        SIMULTANEOUS_CP:
        coverpoint simultaneous_event {

            bins simultaneous =
                {1};

        }

        IDLE_CP:
        coverpoint idle_event {

            bins idle =
                {1};

        }

    endgroup

    //========================================================
    // CONSTRUCTOR
    //========================================================

    function new(
        string name = "fifo_coverage",
        uvm_component parent = null
    );

        super.new(name, parent);

        fifo_cg = new();

    endfunction

    //========================================================
    // BUILD
    //========================================================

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
                "Coverage: virtual interface not found"
            )

        end

    endfunction

    //========================================================
    // COVERAGE SAMPLING
    //========================================================

    task run_phase(uvm_phase phase);

        forever begin

            @(posedge vif.wr_clk or
              posedge vif.rd_clk);

            write_event =
                vif.wr_en && !vif.full;

            read_event =
                vif.rd_en && !vif.empty;

            full_event =
                vif.full;

            empty_event =
                vif.empty;

            overflow_event =
                vif.wr_en && vif.full;

            underflow_event =
                vif.rd_en && vif.empty;

            simultaneous_event =
                write_event && read_event;

            idle_event =
                !write_event && !read_event;

            fifo_cg.sample();

        end

    endtask

    //========================================================
    // REPORT
    //========================================================

    function void report_phase(uvm_phase phase);

        real coverage;

        super.report_phase(phase);

        coverage =
            fifo_cg.get_coverage();

        `uvm_info(
            "COVERAGE",
            "============================================",
            UVM_NONE
        )

        `uvm_info(
            "COVERAGE",
            $sformatf(
                "FIFO FUNCTIONAL COVERAGE = %.2f%%",
                coverage
            ),
            UVM_NONE
        )

        `uvm_info(
            "COVERAGE",
            "============================================",
            UVM_NONE
        )

    endfunction

endclass 
