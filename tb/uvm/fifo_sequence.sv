class fifo_sequence extends uvm_sequence #(fifo_item);
    `uvm_object_utils(fifo_sequence)

    //Class constructor, unlike components, this is an object, so it takes no 'parent' parameter
    function new(string name = "fifo_sequence");
        super.new(name);
    endfunction

    


virtual task body();
    fifo_item tx;

    // Write three values: 10, 20, 30
    for (int i = 0; i < 3; i++) begin
        tx = fifo_item::type_id::create($sformatf("write_tx_%0d", i));

        start_item(tx);
        tx.data_in = (i + 1) * 10;
        tx.write   = 1;
        tx.read    = 0;
        tx.reset   = 1;
        finish_item(tx);
    end

    // Read three values
    for (int i = 0; i < 3; i++) begin
        tx = fifo_item::type_id::create($sformatf("read_tx_%0d", i));

        start_item(tx);
        tx.data_in = 0;
        tx.write   = 0;
        tx.read    = 1;
        tx.reset   = 1;
        finish_item(tx);
    end
endtask


endclass //fifo_sequence extends uvm_sequence