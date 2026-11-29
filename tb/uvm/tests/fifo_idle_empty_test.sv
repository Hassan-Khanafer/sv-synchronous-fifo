// Idle while empty.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_idle_empty_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_idle_empty_test)

    function new(string name = "fifo_idle_empty_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_idle("idle_at_empty");
    endfunction
endclass
