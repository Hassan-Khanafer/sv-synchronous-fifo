class fifo_env extends uvm_env;
    `uvm_component_utils(fifo_env)

    function new(string name = "fifo_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    fifo_agent agent;
    fifo_scoreboard scoreboard;
    fifo_coverage coverage;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        //Initiate agent and scoreboard
        agent = fifo_agent::type_id::create("agent", this);
        scoreboard = fifo_scoreboard::type_id::create("scoreboard", this);
        coverage = fifo_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        
        //Connect monitor to scoreboard through the agent
        agent.monitor.fifo_item_broadcast.connect(scoreboard.ap_imp);

        //Connect monitor to coverage's 'analysis_export' through the agent
        agent.monitor.fifo_item_broadcast.connect(coverage.analysis_export);
    endfunction

endclass //fifo_env extends uvm_env