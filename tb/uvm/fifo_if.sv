interface fifo_if;
    logic clk;
    logic [7:0] data_in;
    logic write;
    logic read;
    logic reset;
    logic [7:0] data_out;
    logic full;
    logic empty;
    logic read_valid;
    logic [4:0] occupancy_counter;

    //This clocking block samples before the clocking edge to allow monitor to get the right occupancy counter before transaction
    clocking mon_cb @(posedge clk);
    default input #1step;
        input occupancy_counter;
        input read;
        input write;
        input reset;
    endclocking
endinterface //fifo_if  