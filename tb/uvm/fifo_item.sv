class fifo_item extends uvm_sequence_item;
   
    `uvm_object_utils(fifo_item) 
    
    string type_of_test = "";
    rand logic [7:0] data_in;
    rand bit write;
    rand bit read;
    rand logic reset;
    logic [7:0] data_out;
    logic full;
    logic empty;
    logic read_valid;
    logic [4:0] occupancy_counter;
    logic [4:0] occupancy_counter_before_tx;

    constraint write_constraint{
        if (type_of_test == "write_more"){
            write dist{1 := 80, 0 := 20};
        }
        else if (type_of_test == "read_more") {
            write dist{1 := 20, 0 := 80};
        }
    }

    constraint read_constraint{
        if (type_of_test == "write_more"){
            read dist{1 := 20, 0 := 80};
        }
        else if (type_of_test == "read_more") {
            read dist{1 := 80, 0 := 20};
        }
    }

    constraint reset_constraint{
        if (type_of_test == "reset"){
            reset dist{1 := 40, 0 := 60};
        }
        else{
            reset == 1'b1;
        }
    }

    function new(string name = "fifo_item");
        super.new(name);
    endfunction
endclass