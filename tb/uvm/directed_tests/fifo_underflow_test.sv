// Read from empty, read valid data, then read from empty again.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_underflow_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_underflow_test)

    function new(string name = "fifo_underflow_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_reads("read_from_empty", 1);
        queue_writes("write_one", 1, 8'd61);
        queue_reads("read_one", 1);
        queue_reads("read_empty_again", 1);
    endfunction
endclass
