// Read when starting occupancy is 15.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_read_almost_full_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_read_almost_full_test)

    function new(string name = "fifo_read_almost_full_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_writes("fill_15", 15, 8'd17);
        queue_reads("read_at_15", 1);
        queue_reads("drain_remaining_14", 14);
    endfunction
endclass
