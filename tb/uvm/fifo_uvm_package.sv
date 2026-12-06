package fifo_uvm_pkg;

    // Import UVM classes and definitions
    import uvm_pkg::*;

    // Import UVM macros
    `include "uvm_macros.svh"

    // Transaction definition
    `include "fifo_item.sv"
    `include "fifo_sequence.sv"
    `include "fifo_random_sequence.sv"
    `include "fifo_random_burst_seq.sv"
    `include "fifo_directed_wraparound_seq.sv"

    // UVM agent components
    `include "fifo_sequencer.sv"
    `include "fifo_driver.sv"
    `include "fifo_monitor.sv"
    `include "fifo_scoreboard.sv"
    `include "fifo_coverage.sv"

    // UVM hierarchy
    `include "fifo_agent.sv"
    `include "fifo_env.sv"

    // Base classes (must be included first)
    `include "directed_tests/fifo_base_test.sv"
    `include "directed_tests/fifo_directed_base_test.sv"

    // Overflow and underflow
    `include "directed_tests/fifo_overflow_test.sv"
    `include "directed_tests/fifo_underflow_test.sv"

    // Simultaneous read/write
    `include "directed_tests/fifo_simultaneous_full_test.sv"
    `include "directed_tests/fifo_simultaneous_empty_test.sv"
    `include "directed_tests/fifo_simultaneous_partial_test.sv"
    `include "directed_tests/fifo_simultaneous_almost_full_test.sv"

    // Reset scenarios
    `include "directed_tests/fifo_reset_full_test.sv"
    `include "directed_tests/fifo_reset_empty_test.sv"
    `include "directed_tests/fifo_reset_partial_test.sv"

    // Idle scenarios
    `include "directed_tests/fifo_idle_full_test.sv"
    `include "directed_tests/fifo_idle_empty_test.sv"
    `include "directed_tests/fifo_idle_partial_test.sv"
    `include "directed_tests/fifo_idle_almost_full_test.sv"

    // Additional boundary and data directed_tests
    `include "directed_tests/fifo_read_almost_full_test.sv"
    `include "directed_tests/fifo_data_patterns_test.sv"
    `include "directed_tests/fifo_pointer_wraparound_test.sv"
    `include "directed_tests/fifo_new_test.sv"
    `include "directed_tests/fifo_directed_wraparound_test.sv"

    //Random tests
    `include "random_tests/fifo_random_equal_test.sv"
    `include "random_tests/fifo_random_write_more_test.sv"
    `include "random_tests/fifo_random_read_more_test.sv"
    `include "random_tests/fifo_random_reset_test.sv"
    `include "random_tests/fifo_random_burst_test.sv"
endpackage : fifo_uvm_pkg
