// Exercise read/write pointer wraparound and data ordering.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_pointer_wraparound_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_pointer_wraparound_test)

    function new(string name = "fifo_pointer_wraparound_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        for (int i = 0; i < 16; i++) begin
            queue_writes($sformatf("first_fill_%0d", i), 1, 8'(i + 1));
        end
        queue_reads("read_ten", 10);
        for (int i = 0; i < 10; i++) begin
            queue_writes($sformatf("refill_%0d", i), 1, 8'(128 + i));
        end
        queue_reads("drain_sixteen", 16);
    endfunction
endclass
