class fifo_scoreboard extends uvm_scoreboard;
    
    `uvm_component_utils(fifo_scoreboard);
    
    function new(string name = "fifo_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    //Instantiate it as a subscriber to the monitor's write(tx) function. We need to build this port
    uvm_analysis_imp #(fifo_item, fifo_scoreboard) ap_imp;
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction

    logic [7:0] sim_fifo [$];
    logic [7:0] sim_data_out;
    bit sim_read_valid;
    bit sim_full;
    bit sim_empty;

    //Since the Monitor did write(tx) to broadcast the results, the scoreboard does write(tx) to receive those results
    function void write(fifo_item tx);
    //Temporary variable to store size before the transaction occurs
    int unsigned sim_fifo_Size_B4_tx = sim_fifo.size();
        
    //Next couple of lines deals with what the DUT should do depending on the inputs
        if (tx.reset == 0) begin
            sim_fifo.delete();
            sim_empty = 1;
            sim_read_valid = 0;
            sim_full = 0;

            if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty) begin
                `uvm_error("RST", $sformatf("read_valid, full status, and/or empty status failed on a reset. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b", sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty));
            end
            else begin
                `uvm_info("RST", $sformatf("read_valid, full status, and empty status passed on a reset Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b",sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty), UVM_NONE);
            end
        end
        else begin

            //Check: Normal Write when FIFO is not full
            if (tx.write == 1 && tx.read == 0 && sim_fifo.size() < 16)begin
                sim_fifo.push_front(tx.data_in);
                if (sim_fifo.size() == 16) begin
                    sim_full = 1;
                end
                else begin
                    sim_full = 0;
                end
                sim_read_valid = 0;
                sim_empty = 0;
                if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty) begin
                    `uvm_error("WRITE/NOTFULL", $sformatf("read_valid, full status, and/or empty status failed on a normal write. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b", sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty));
                end
                else begin
                    `uvm_info("WRITE/NOTFULL", $sformatf("read_valid, full status, and empty status passed on a normal write. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b",sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty), UVM_NONE);
                end
            end
            
            //Check: Normal write FIFO is full
            else if (tx.write == 1 && tx.read == 0 && sim_fifo.size() == 16)begin
                sim_full = 1;
                sim_read_valid = 0;
                sim_empty = 0;
                if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty) begin
                    `uvm_error("WRITE/FULL", $sformatf("read_valid, full status, and/or empty status failed on a normal write when FIFO is full. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b", sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty));                    
                end
                else begin
                    `uvm_info("WRITE/FULL", $sformatf("read_valid, full status, and empty status passed on a normal write when FIFO is full. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b",sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty), UVM_NONE);
                end
            end

            //Check: Read and Write Simultaneously when FIFO is full
            if (tx.write == 1 && tx.read == 1 && sim_fifo.size() == 16)begin
                sim_data_out = sim_fifo.pop_back();
                sim_fifo.push_front(tx.data_in);
                sim_read_valid = 1;
                sim_empty = 0;
                sim_full = 1;
                if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty || sim_data_out !== tx.data_out) begin
                    `uvm_error("WRT/RD/FULL", $sformatf("data_out, read_valid, full status, and/or empty status failed on a simultaneous W/R when FIFO is full. Expected respectively: 0x%b, 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b, 0x%b", sim_data_out, sim_read_valid, sim_full, sim_empty, tx.data_out, tx.read_valid, tx.full,tx.empty));
                end
                else begin
                    `uvm_info("WRT/RD/FULL", $sformatf("data_out, read_valid, full status, and/or empty status passed on a simultaneous W/R when FIFO is full. Expected respectively: 0x%b, 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b, 0x%b", sim_data_out, sim_read_valid, sim_full, sim_empty, tx.data_out, tx.read_valid, tx.full,tx.empty), UVM_NONE);
                end
            end

            //Check: Read/Write simultaneously when FIFO is neither full or empty
            else if (tx.write == 1 && tx.read == 1 && sim_fifo.size() > 0 && sim_fifo.size() < 16)begin
                sim_read_valid = 1;
                sim_empty = 0;
                sim_full = 0;
                sim_data_out = sim_fifo.pop_back();
                sim_fifo.push_front(tx.data_in);

                //Comparision Checks
                if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty || sim_data_out !== tx.data_out) begin
                    `uvm_error("WRT/RD/NOT/EMPTY/NOT/FULL", $sformatf("data_out, read_valid, full status, and/or empty status failed on a simultaneous W/R. Expected respectively: 0x%b, 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b, 0x%b", sim_data_out, sim_read_valid, sim_full, sim_empty, tx.data_out, tx.read_valid, tx.full,tx.empty));
                end
                else begin
                    `uvm_info("WRT/RD/NOT/EMPTY/NOT/FULL", $sformatf("data_out, read_valid, full status, and/or empty status passed on a simultaneous W/R. Expected respectively: 0x%b, 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b, 0x%b", sim_data_out, sim_read_valid, sim_full, sim_empty, tx.data_out, tx.read_valid, tx.full,tx.empty), UVM_NONE);
                end
            end


            //Check: Read/Write simultaneously when FIFO is empty
            else if (tx.write == 1 && tx.read == 1 && sim_fifo.size() == 0) begin
                sim_fifo.push_front(tx.data_in);
                sim_data_out = sim_fifo.pop_back();
                sim_read_valid = 1;
                sim_empty = 1;
                sim_full = 0;
                if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty || sim_data_out !== tx.data_out) begin
                    `uvm_error("WRT/RD/EMPT", $sformatf("data_out, read_valid, full status, and/or empty status failed on a simultaneous W/R when FIFO is empty. Expected respectively: 0x%b, 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b, 0x%b", sim_data_out, sim_read_valid, sim_full, sim_empty, tx.data_out, tx.read_valid, tx.full,tx.empty));
                end
                else begin
                    `uvm_info("WRT/RD/EMPT", $sformatf("data_out, read_valid, full status, and/or empty status passed on a simultaneous W/R when FIFO is empty. Expected respectively: 0x%b, 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b, 0x%b", sim_data_out, sim_read_valid, sim_full, sim_empty, tx.data_out, tx.read_valid, tx.full,tx.empty), UVM_NONE);
                end
            end

            //Check: Normal Read with more than 1 item or exactly 1 item in the FIFO
            if (tx.write == 0 && tx.read == 1 && (sim_fifo.size() > 1 || sim_fifo.size() == 1))begin
                    string scenario;
                    sim_read_valid = 1;
                    sim_full = 0;
                    if (sim_fifo.size() > 1) begin
                        scenario = "READ_MULTIPLE_ENTRIES";
                        sim_empty = 0;                  
                    end
                    else begin
                        scenario = "READ_LAST_ENTRY";
                        sim_empty = 1;
                end
                sim_data_out = sim_fifo.pop_back();
                if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty || sim_data_out !== tx.data_out) begin
                    `uvm_error(scenario, $sformatf("data_out, read_valid, full status, and/or empty status failed. Expected respectively: 0x%b, 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b, 0x%b", sim_data_out, sim_read_valid, sim_full, sim_empty, tx.data_out, tx.read_valid, tx.full,tx.empty));
                end
                else begin
                    `uvm_info(scenario, $sformatf("data_out, read_valid, full status, and empty status passed. Expected respectively: 0x%b, 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b, 0x%b", sim_data_out, sim_read_valid, sim_full, sim_empty, tx.data_out, tx.read_valid, tx.full,tx.empty), UVM_NONE);
                end    
            end            
            
            //Check: Reading when FIFO is EMPTY
            else if (tx.write == 0 && tx.read == 1 && sim_fifo.size() == 0)begin
                sim_read_valid = 0;
                sim_empty = 1;
                sim_full = 0;
                if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty) begin
                    `uvm_error("RD/EMPT", $sformatf("read_valid, full status, and/or empty status failed on a read when FIFO is empty. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b", sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty));
                end
                else begin
                    `uvm_info("RD/EMPT", $sformatf("read_valid, full status, and/or empty status passed on a read when FIFO is empty. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b", sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty), UVM_NONE);
                end
            end

            //Check: No Read or Write when FIFO is empty, full, or in between
            if (tx.write == 0 && tx.read == 0 && (sim_fifo.size() == 0 || (sim_fifo.size() > 0 && sim_fifo.size() < 17)))begin
                string scenario;
                sim_read_valid = 0;
                if (sim_fifo.size() == 0) begin
                    scenario = "NO/W/R/EMPTY";
                    sim_empty = 1;
                    sim_full = 0;
                end
                else if(sim_fifo.size() == 16) begin
                    scenario = "NO/W/R/FULL";
                    sim_full = 1;
                    sim_empty = 0;
                end
                else begin
                    scenario = "NO/W/R/NOT/EMPTY/FULL";
                    sim_full = 0;
                    sim_empty = 0;
                end
                if (sim_read_valid !== tx.read_valid || sim_full !== tx.full || sim_empty !== tx.empty) begin
                    `uvm_error(scenario, $sformatf("read_valid, full status, and/or empty status failed on a no read/write. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b", sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty));
                end
                else begin
                    `uvm_info(scenario, $sformatf("read_valid, full status, and/or empty status passed on a read/write. Expected respectively: 0x%b, 0x%b, 0x%b Actual: 0x%b, 0x%b, 0x%b", sim_read_valid, sim_full, sim_empty, tx.read_valid, tx.full,tx.empty), UVM_NONE);
                end
            end
        end
        
        //Check that the occupancy counter and fifo_size match after each transaction
        if (sim_fifo.size() !== 32'(tx.occupancy_counter)) begin
            `uvm_error("OCC_MISMATCH", $sformatf("Occupancy Counter failed at the following transaction. Inputs: write = 0x%b, read = 0x%b, size before tx: %d. Expected Size After tx: %d. Actual Size after tx: %d", tx.write, tx.read, sim_fifo_Size_B4_tx, sim_fifo.size(), tx.occupancy_counter));
        end
        else begin
            `uvm_info("OCC_MISMATCH", $sformatf("Occupancy Passed Current tx. Expected Size: %d Actual Size: %d", sim_fifo.size(), tx.occupancy_counter), UVM_NONE);
        end
    endfunction
endclass //fifo_scoreboard extends uvm_component