class fifo_coverage extends uvm_subscriber #(fifo_item);
    `uvm_component_utils(fifo_coverage);
    
    covergroup fifo_cg with function sample(
        logic rd,
        logic wr,
        logic [4:0] occupancy
    );
        operation_cp: coverpoint {rd, wr} {
            bins idle       = {2'b00};
            bins write_only = {2'b01};
            bins read_only  = {2'b10};
            bins both       = {2'b11};
        }

        occupancy_cp: coverpoint (occupancy) {
            bins empty = {5'd0};
            bins partial = {[5'd1:5'd14]};
            bins almost = {5'd15};
            bins full = {5'd16};
        }

        cross_operation_occupancy: cross operation_cp, occupancy_cp;
    endgroup

    function new(string name = "fifo_coverage", uvm_component parent = null);
        super.new(name, parent);
        fifo_cg = new();
    endfunction //new()

    function void write(fifo_item tx);
        if (tx.reset == 1)begin
            fifo_cg.sample(tx.read, tx.write, tx.occupancy_counter_before_tx);
        end

    endfunction
    
endclass //fifo_coverage extends uvm_subscriber