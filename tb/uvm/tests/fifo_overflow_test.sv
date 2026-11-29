// Fill 16 entries, reject a 17th write, then drain.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_overflow_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_overflow_test)

    function new(string name = "fifo_overflow_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_writes("fill_16", 16, 8'd17);
        queue_writes("rejected_17th_write", 1, 8'd231);
        queue_reads("drain_16", 16);
    endfunction
endclass
