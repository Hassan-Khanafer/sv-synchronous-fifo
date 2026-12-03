// Simultaneous read/write at occupancy 15.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_simultaneous_almost_full_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_simultaneous_almost_full_test)

    function new(string name = "fifo_simultaneous_almost_full_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_writes("fill_15", 15, 8'd17);
        queue_both("both_at_15", 1, 8'd34);
        queue_reads("drain_15", 15);
    endfunction
endclass
