class fifo_base_test extends uvm_test;
    `uvm_component_utils(fifo_base_test) //Registers class in UVM Factory

    //Class constructor with parent constructor as well.
    function new(string name = "fifo_base_test", uvm_component parent = null);
        super.new(name,parent);
    endfunction

    bit running_random_test = 0;
    fifo_random_sequence randomSequences2run[$];
    fifo_sequence sequences2run[$];
    fifo_sequence seq_reset;
    fifo_env env; //Creates a handle that will reference a fifo_env type
    
    //This builds the env which cause a domino effect of the rest of the UVM infrastructure getting built because env builds agents which builds driver, sequencer, and so on
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // Request a fifo_env object from the UVM factory
        env = fifo_env::type_id::create("env", this);

        //Add a sequence that always resets the fifo
        seq_reset = fifo_sequence::type_id::create("seq_reset");
        seq_reset.reset = 0;
    endfunction

    //Initiates the sequence domino effect. As in, starts the sequence -> sequencer -> driver and so on effect
    task run_phase (uvm_phase phase);

        super.run_phase(phase);        
        
        phase.raise_objection(this);
        seq_reset.start(env.agent.sequencer); //always start by resetting fifo
        if (!running_random_test) begin
            for (int i = 0 ; i < sequences2run.size() ;i++ ) begin
                sequences2run[i].start(env.agent.sequencer);
            end            
        end

        else begin
            for (int i = 0; i < randomSequences2run.size(); i++) begin
                randomSequences2run[i].start(env.agent.sequencer);
            end
        end

        #3ns; //This causes a delay to ensure monitor has enough time to sample before the objection is dropped and our UVM infrastructure is killed. this is a quick fix, need to change later.
        phase.drop_objection(this);
        
    endtask
endclass //fifo_test extends uvm_test