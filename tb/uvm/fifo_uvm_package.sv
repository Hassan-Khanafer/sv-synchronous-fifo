package fifo_uvm_pkg;

    // Import UVM classes and definitions
    import uvm_pkg::*;

    // Import UVM macros
    `include "uvm_macros.svh"

    // Transaction definition
    `include "fifo_item.sv"
    `include "fifo_sequence.sv"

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
    `include "tests/fifo_base_test.sv"
    `include "tests/fifo_directed_base_test.sv"

    // Overflow and underflow
    `include "tests/fifo_overflow_test.sv"
    `include "tests/fifo_underflow_test.sv"

    // Simultaneous read/write
    `include "tests/fifo_simultaneous_full_test.sv"
    `include "tests/fifo_simultaneous_empty_test.sv"
    `include "tests/fifo_simultaneous_partial_test.sv"
    `include "tests/fifo_simultaneous_almost_full_test.sv"

    // Reset scenarios
    `include "tests/fifo_reset_full_test.sv"
    `include "tests/fifo_reset_empty_test.sv"
    `include "tests/fifo_reset_partial_test.sv"

    // Idle scenarios
    `include "tests/fifo_idle_full_test.sv"
    `include "tests/fifo_idle_empty_test.sv"
    `include "tests/fifo_idle_partial_test.sv"
    `include "tests/fifo_idle_almost_full_test.sv"

    // Additional boundary and data tests
    `include "tests/fifo_read_almost_full_test.sv"
    `include "tests/fifo_data_patterns_test.sv"
    `include "tests/fifo_pointer_wraparound_test.sv"
    `include "tests/fifo_new_test.sv"
endpackage : fifo_uvm_pkg
