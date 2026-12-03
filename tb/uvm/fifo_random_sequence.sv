class fifo_random_sequence extends uvm_sequence #(fifo_item);
    `uvm_object_utils(fifo_random_sequence)
    
    int unsigned number_of_transactions = 100; //DV engineer dictates how many random transactions we generate
    string probability = "equal"; // 'equal' = 50/50, 'write_more' = 80/20, 'read_more' = 20/80

    function new(string name = "fifo_random_sequence");
        super.new(name);
    endfunction //new()

    virtual task body();
    int write_count = 0;
    int read_count = 0;
        for (int i = 0 ; i < number_of_transactions; i++) begin        
            fifo_item tx = fifo_item::type_id::create("random_tx");
            start_item(tx);
            
            //Asserting that our randomizations worked

            if (probability == "write_more") begin
                tx.type_of_test = probability;
                if (!tx.randomize() with {reset == 1'b1;
                    write dist{ 1 := 80, 0 := 20};
                    read dist {1 := 20, 0 := 80};
                })begin
                `uvm_fatal("RANDFAIL", "Transaction randomization failed");    
                end
            end

            else if (probability == "read_more") begin
                tx.type_of_test = probability;
                if (!tx.randomize() with {reset == 1'b1;
                    write dist{ 1:= 20, 0 := 80};
                    read dist{ 1 := 80, 0 := 20};
                })begin
                `uvm_fatal("RANDFAIL", "Transaction randomization failed");    
                end
            end

            else begin
                if (!tx.randomize() with {reset == 1'b1;
                })begin
                `uvm_fatal("RANDFAIL", "Transaction randomization failed");    
                end
            end
            if (tx.write) begin write_count++; end
            if (tx.read) begin read_count++; end
            finish_item(tx);            
        end
        `uvm_info("RANDOM_STATS",
                $sformatf("Mode=%s, Writes=%0d, Reads=%0d",
                        probability, write_count, read_count),
                UVM_LOW)   
    endtask
endclass //fifo_random_sequence extends uvm_sequence #(fifo_item)