// Reset again while FIFO is empty.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_reset_empty_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_reset_empty_test)

    function new(string name = "fifo_reset_empty_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_reset("reset_while_empty");
        queue_reads("read_after_empty_reset", 1);
    endfunction
endclass
