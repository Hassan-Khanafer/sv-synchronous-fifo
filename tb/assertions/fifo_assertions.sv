module fifo_assertions (
    input logic clk,
    input logic reset,
    input read,
    input write,
    input logic [3:0] read_ptr,
    input logic [3:0] write_ptr,
    input logic [4:0] occupancy_counter,
    input logic full,
    input logic empty,
    input logic read_valid);


// ============================================================
// Occupancy Range Assertion
// ============================================================

// Ensures FIFO occupancy remains within the legal range of 0-16.
property p_occupancy_range;
    @(posedge clk) disable iff (!reset)
    occupancy_counter <= 5'd16;
endproperty

fifo_range_assertion: assert property (p_occupancy_range)
else $fatal(1,
    "[SVA_FAIL] fifo_range_assertion: Occupancy out of range. Actual=%0d, Expected range=0-16.",
    $sampled(occupancy_counter));


// ============================================================
// Read Valid Assertion
// ============================================================

// Ensures a successful read generates read_valid.
property read_valid_property;
    @(posedge clk) disable iff (!reset)
    (read && occupancy_counter > 0) ||
    (occupancy_counter == 0 && read && write)
    |=> read_valid;
endproperty

fifo_read_valid_assertion: assert property (read_valid_property)
else $fatal(1,
    "[SVA_FAIL] fifo_read_valid_assertion: Successful read did not generate read_valid. Actual=%0b, Expected=1.",
    $sampled(read_valid));


// ============================================================
// Write Pointer Stability Assertion
// ============================================================

// Ensures the write pointer remains stable during a rejected write.
property write_ptr_stability;
    @(posedge clk) disable iff (!reset)
    occupancy_counter == 5'd16 && write && !read
    |=> $stable(write_ptr);
endproperty

fifo_write_ptr_stability: assert property (write_ptr_stability)
else $fatal(1,
    "[SVA_FAIL] fifo_write_ptr_stability: Write pointer changed during a rejected write. Previous=%0d, Current=%0d.",
    $past(write_ptr),
    $sampled(write_ptr));


// ============================================================
// Read Pointer Stability Assertion
// ============================================================

// Ensures the read pointer remains stable during a rejected read.
property read_ptr_stability;
    @(posedge clk) disable iff (!reset)
    occupancy_counter == 0 && read && !write
    |=> $stable(read_ptr);
endproperty

fifo_read_ptr_stability: assert property (read_ptr_stability)
else $fatal(1,
    "[SVA_FAIL] fifo_read_ptr_stability: Read pointer changed during a rejected read. Previous=%0d, Current=%0d.",
    $past(read_ptr),
    $sampled(read_ptr));


// ============================================================
// Reset Assertion
// ============================================================

// Ensures synchronous reset restores the expected FIFO state.
property reset_property;
    @(posedge clk)
    reset == 0
    |=>
    (full == 0 &&
     empty == 1 &&
     read_ptr == 0 &&
     write_ptr == 0 &&
     occupancy_counter == 0 &&
     read_valid == 0);
endproperty

fifo_reset_assertion: assert property (reset_property)
else $fatal(1,
    "[SVA_FAIL] fifo_reset_assertion: Incorrect state following reset. Actual: full=%0b, empty=%0b, read_ptr=%0d, write_ptr=%0d, occupancy=%0d, read_valid=%0b. Expected: full=0, empty=1, read_ptr=0, write_ptr=0, occupancy=0, read_valid=0.",
    $sampled(full),
    $sampled(empty),
    $sampled(read_ptr),
    $sampled(write_ptr),
    $sampled(occupancy_counter),
    $sampled(read_valid));

endmodule


// ============================================================
// Bind Assertions to DUT
// ============================================================

bind sync_fifo fifo_assertions assertion_2_DUT (
    .clk(clk),
    .reset(reset),
    .occupancy_counter(occupancy_counter),
    .read(read),
    .write(write),
    .empty(empty),
    .full(full),
    .read_valid(read_valid),
    .read_ptr(read_ptr),
    .write_ptr(write_ptr)
);