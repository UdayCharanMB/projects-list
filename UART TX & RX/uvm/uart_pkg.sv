package uart_pkg;

    import uvm_pkg::*;

    `include "uvm_macros.svh"

// Analysis implementation port declarations
    `uvm_analysis_imp_decl(_exp)
    `uvm_analysis_imp_decl(_act)

// Transaction
    `include "uart_transaction.sv"

// Sequence and sequencer
    `include "uart_sequence.sv"
    `include "uart_sequencer.sv"

// Driver and monitor
    `include "uart_driver.sv"
    `include "uart_monitor.sv"

// Agent and checking components
    `include "uart_agent.sv"
    `include "uart_scoreboard.sv"
    `include "uart_coverage.sv"

// Environment and test
    `include "uart_env.sv"
    `include "uart_test.sv"

endpackage
