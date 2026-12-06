class fifo_directed_wraparound_seq extends uvm_sequence #(fifo_item);

    `uvm_object_utils(fifo_directed_wraparound_seq)

    function new(string name = "fifo_directed_wraparound_seq");
        super.new(name);
    endfunction

    task body();

        fifo_item tx;

        // Step 1: Fill the FIFO
        for (int i = 0; i < 16; i++) begin
            tx = fifo_item::type_id::create("tx");

            start_item(tx);
            tx.data_in = i;
            tx.write = 1;
            tx.read = 0;
            tx.reset = 1;
            finish_item(tx);
        end

        // Step 2: Read 8 entries
        repeat (8) begin
            tx = fifo_item::type_id::create("tx");

            start_item(tx);
            tx.data_in = 0;
            tx.write = 0;
            tx.read = 1;
            tx.reset = 1;
            finish_item(tx);
        end

        // Step 3: Refill the FIFO
        for (int i = 16; i < 24; i++) begin
            tx = fifo_item::type_id::create("tx");

            start_item(tx);
            tx.data_in = i;
            tx.write = 1;
            tx.read = 0;
            tx.reset = 1;
            finish_item(tx);
        end

        // Step 4: Empty the FIFO
        repeat (16) begin
            tx = fifo_item::type_id::create("tx");

            start_item(tx);
            tx.data_in = 0;
            tx.write = 0;
            tx.read = 1;
            tx.reset = 1;
            finish_item(tx);
        end

    endtask

endclass