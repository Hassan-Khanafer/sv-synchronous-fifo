// Reset a partially full FIFO and check recovery.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_reset_partial_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_reset_partial_test)

    function new(string name = "fifo_reset_partial_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_writes("fill_7", 7, 8'd17);
        queue_reset("reset_at_7");
        queue_reads("read_after_partial_reset", 1);
        queue_writes("write_after_partial_reset", 1, 8'd165);
        queue_reads("read_recovery_data", 1);
    endfunction
endclass
