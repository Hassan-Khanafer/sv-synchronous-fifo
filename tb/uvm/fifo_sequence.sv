class fifo_sequence extends uvm_sequence #(fifo_item);
    `uvm_object_utils(fifo_sequence)

    logic [7:0] data_in = 0;
    int write_x_times = 0;
    int read_x_times = 0;
    bit reset = 1;

    //Class constructor, unlike components, this is an object, so it takes no 'parent' parameter
    function new(string name = "fifo_sequence");
        super.new(name);
    endfunction

virtual task body();
    fifo_item tx;

    //Conditional statements that determine whether to read, write, read and write, or no read and no write

    //If a reset is in place, then it overrides everything
    if (reset == 0) begin
        tx = fifo_item::type_id::create("Reset_tx");

        start_item(tx);
        tx.data_in = data_in;
        tx.write = 0;
        tx.read = 0;
        tx.reset = reset;
        finish_item(tx);
    end
    else begin
        
        //Doesn't allow user to have mismatching reads and writes above 1
        if ((write_x_times > 0 && read_x_times > 0 && write_x_times !== read_x_times) || (write_x_times < 0 || read_x_times < 0))begin
            `uvm_fatal("SEQ_CONFIG", $sformatf("Invalid read/write counts: W=%0d R=%0d",write_x_times, read_x_times))        
        end
        
        else begin
        //Write only
            if (write_x_times > 0 && read_x_times == 0) begin
                for (int i = 0; i < write_x_times; i++) begin
                    tx = fifo_item::type_id::create($sformatf("write_tx_%0d", i));
                    start_item(tx);
                    tx.data_in = data_in;
                    tx.write   = 1;
                    tx.read    = 0;
                    tx.reset   = reset;
                    finish_item(tx);
                end
            end
            
            //Read only
            else if (write_x_times == 0 && read_x_times > 0) begin
                for (int i = 0; i < read_x_times; i++) begin
                    tx = fifo_item::type_id::create($sformatf("read_tx_%0d", i));

                    start_item(tx);
                    tx.data_in = data_in;
                    tx.write   = 0;
                    tx.read    = 1;
                    tx.reset   = reset;
                    finish_item(tx);
                end
            end

            //No read or write. You can only do this once. You would have to reinstantiate another object in you test to do it again
            else if(write_x_times == 0 && read_x_times == 0)begin
                for (int i = 0; i < 1; i++) begin
                    tx = fifo_item::type_id::create($sformatf("no_read_no_write_tx_%0d", i));

                    start_item(tx);
                    tx.data_in = data_in;
                    tx.write   = 0;
                    tx.read    = 0;
                    tx.reset   = reset;
                    finish_item(tx);
                end
            end

            //Read and write simultaneosuly. You can only do this so long as read_x_times and write_x_times are equivalent
            else if(write_x_times >= 1 && read_x_times >= 1 && write_x_times == read_x_times)begin
                for (int i = 0; i < read_x_times; i++) begin
                    tx = fifo_item::type_id::create($sformatf("read_and_write_tx_%0d", i));

                    start_item(tx);
                    tx.data_in = data_in;
                    tx.write   = 1;
                    tx.read    = 1;
                    tx.reset   = reset;
                    finish_item(tx);
                end
            end
        end
    end
endtask


endclass //fifo_sequence extends uvm_sequence