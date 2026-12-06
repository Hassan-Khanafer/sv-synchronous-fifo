// Simultaneous read/write while partially full; occupancy should hold.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_simultaneous_partial_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_simultaneous_partial_test)

    function new(string name = "fifo_simultaneous_partial_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_writes("fill_8", 8, 8'd17);
        queue_both("both_partial_three_times", 3, 8'd34);
        queue_reads("drain_8", 8);
    endfunction
endclass
