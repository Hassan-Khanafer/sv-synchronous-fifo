// Read back distinct patterns in FIFO order.
// fifo_base_test provides an initial reset before these queued operations.
class fifo_data_patterns_test extends fifo_directed_base_test;
    `uvm_component_utils(fifo_data_patterns_test)

    function new(string name = "fifo_data_patterns_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        queue_writes("write_zero", 1, 8'd0);
        queue_writes("write_ones", 1, 8'd255);
        queue_writes("write_170", 1, 8'd170);
        queue_writes("write_85", 1, 8'd85);
        queue_writes("write_LSB", 1, 8'd1);
        queue_writes("write_MSB", 1, 8'd128);
        queue_reads("read_six_patterns", 6);
    endfunction
endclass
