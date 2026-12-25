class uart_env extends uvm_env;

    `uvm_component_utils(uart_env)

    uart_agent agent;

    uart_scoreboard scoreboard;

    uart_coverage coverage;

function new(string name = "uart_env",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

agent = uart_agent::type_id::create(
            "agent", this
        );

scoreboard = uart_scoreboard::type_id::create(
            "scoreboard", this
        );

coverage = uart_coverage::type_id::create(
            "coverage", this
        );

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

// Expected transactions
        agent.driver.expected_ap.connect(
            scoreboard.expected_imp
        );

// Actual transactions
        agent.monitor.actual_ap.connect(
            scoreboard.actual_imp
        );

// Functional coverage
        agent.monitor.actual_ap.connect(
            coverage.analysis_export
        );

    endfunction

endclass
