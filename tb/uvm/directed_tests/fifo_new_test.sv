class fifo_new_test extends fifo_directed_base_test;

    `uvm_component_utils(fifo_new_test)

    function new(string name = "fifo_new_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        for (int i = 0; i < 20; i++) begin

            // Write one value
            queue_writes($sformatf("write_%0d", i), 1, 8'(i + 1));

            // Immediately read that value
            queue_reads($sformatf("read_%0d", i), 1);

        end
    endfunction

endclass
