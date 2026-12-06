class fifo_random_write_more_test extends fifo_base_test;
    `uvm_component_utils(fifo_random_write_more_test)

    function new(string name = "fifo_random_write_more_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        fifo_random_sequence rand_seq;

        super.build_phase(phase);

        running_random_test = 1;

        rand_seq = fifo_random_sequence::type_id::create("rand_seq");
        rand_seq.number_of_transactions = 1000;
        rand_seq.probability = "write_more";

        randomSequences2run.push_back(rand_seq);
    endfunction
endclass