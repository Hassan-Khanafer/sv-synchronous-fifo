// Shared directed-test helper. Requires fifo_base_test and fifo_sequence.
// fifo_base_test already queues an initial active-low reset.
class fifo_directed_base_test extends fifo_base_test;
    `uvm_component_utils(fifo_directed_base_test)

    function new(string name = "fifo_directed_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // Build a configured fifo_sequence and append it to the inherited queue.
    // This routine queues an operation; the inherited run_phase executes it.
    function void queue_operation(string label,
                                  int write_count,
                                  int read_count,
                                  logic [7:0] value = 8'd0,
                                  bit reset_n = 1'b1);
        fifo_sequence seq;
        seq = fifo_sequence::type_id::create(label);
        seq.write_x_times = write_count;
        seq.read_x_times  = read_count;
        seq.data_in       = value;
        seq.reset         = reset_n;
        sequences2run.push_back(seq);
    endfunction

    function void queue_writes(string label, int count, logic [7:0] value);
        queue_operation(label, count, 0, value);
    endfunction

    function void queue_reads(string label, int count);
        queue_operation(label, 0, count);
    endfunction

    function void queue_both(string label, int count, logic [7:0] value);
        queue_operation(label, count, count, value);
    endfunction

    function void queue_idle(string label);
        queue_operation(label, 0, 0);
    endfunction

    function void queue_reset(string label);
        queue_operation(label, 0, 0, 8'd0, 1'b0);
    endfunction
endclass
