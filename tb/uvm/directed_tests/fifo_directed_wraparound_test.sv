class fifo_directed_wraparound_test extends fifo_base_test;

    `uvm_component_utils(fifo_directed_wraparound_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);

        fifo_directed_wraparound_seq seq;

        phase.raise_objection(this);

        seq = fifo_directed_wraparound_seq::type_id::create("seq");

        seq.start(env.agent.sequencer);

        phase.drop_objection(this);

    endtask

endclass