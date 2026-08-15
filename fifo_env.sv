class fifo_env extends uvm_env;

    `uvm_component_utils(fifo_env)

    //========================================================
    // AGENTS
    //========================================================

    write_agent wr_agent;
    read_agent  rd_agent;

    //========================================================
    // SCOREBOARD
    //========================================================

    fifo_scoreboard scoreboard;

    //========================================================
    // COVERAGE
    //========================================================

    fifo_coverage coverage;

    //========================================================
    // CONSTRUCTOR
    //========================================================

    function new(
        string name = "fifo_env",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction

    //========================================================
    // BUILD
    //========================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        wr_agent =
            write_agent::type_id::create(
                "wr_agent",
                this
            );

        rd_agent =
            read_agent::type_id::create(
                "rd_agent",
                this
            );

        scoreboard =
            fifo_scoreboard::type_id::create(
                "scoreboard",
                this
            );

        coverage =
            fifo_coverage::type_id::create(
                "coverage",
                this
            );

    endfunction

    //========================================================
    // CONNECT
    //========================================================

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        // WRITE monitor -> scoreboard

        wr_agent.mon.analysis_port.connect(
            scoreboard.write_fifo.analysis_export
        );

        // READ monitor -> scoreboard

        rd_agent.mon.analysis_port.connect(
            scoreboard.read_fifo.analysis_export
        );

    endfunction

endclass
