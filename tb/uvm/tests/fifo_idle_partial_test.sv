// Idle at occupancy 8, then drain.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_idle_partial_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_idle_partial_test)

    function new(string name = "fifo_idle_partial_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_writes("fill_8", 8, 8'd17);
        queue_idle("idle_at_8");
        queue_reads("drain_8", 8);
    endfunction
endclass
