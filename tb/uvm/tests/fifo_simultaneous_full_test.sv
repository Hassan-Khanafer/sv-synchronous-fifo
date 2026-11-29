// Simultaneous read/write at full occupancy, followed by draining.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_simultaneous_full_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_simultaneous_full_test)

    function new(string name = "fifo_simultaneous_full_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_writes("fill_16", 16, 8'd17);
        queue_both("both_at_full", 1, 8'd60);
        queue_reads("drain_after_exchange", 16);
    endfunction
endclass
