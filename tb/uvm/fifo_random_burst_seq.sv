class fifo_random_burst_seq extends uvm_sequence #(fifo_item);

    `uvm_object_utils(fifo_random_burst_seq)

    function new(string name = "fifo_random_burst_seq");
        super.new(name);
    endfunction

    task body();

        fifo_item tx;
        int burst_length;

        repeat (20) begin

            // Random write burst
            burst_length = $urandom_range(32, 1);

            repeat (burst_length) begin

                tx = fifo_item::type_id::create("tx");

                start_item(tx);

                tx.data_in = $urandom_range(255, 0);
                tx.write = 1;
                tx.read = 0;
                tx.reset = 1;

                finish_item(tx);

            end

            // Random read burst
            burst_length = $urandom_range(32, 1);

            repeat (burst_length) begin

                tx = fifo_item::type_id::create("tx");

                start_item(tx);

                tx.data_in = 0;
                tx.write = 0;
                tx.read = 1;
                tx.reset = 1;

                finish_item(tx);

            end

        end

    endtask

endclass