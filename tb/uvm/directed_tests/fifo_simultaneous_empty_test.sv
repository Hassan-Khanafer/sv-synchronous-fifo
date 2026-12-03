// Empty-FIFO bypass: read and write at once, then attempt an empty read.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_simultaneous_empty_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_simultaneous_empty_test)

    function new(string name = "fifo_simultaneous_empty_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_both("bypass_when_empty", 1, 8'd60);
        queue_reads("confirm_still_empty", 1);
    endfunction
endclass
