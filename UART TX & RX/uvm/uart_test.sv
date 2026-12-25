
class uart_test extends uvm_test;

    `uvm_component_utils(uart_test)

    uart_env env;

    function new(string name = "uart_test",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        env = uart_env::type_id::create(
            "env", this
        );

    endfunction

    task run_phase(uvm_phase phase);

        uart_sequence seq;

        phase.raise_objection(this);

        `uvm_info(
            "TEST",
            "UART UVM TEST STARTED",
            UVM_LOW
        )

        seq = uart_sequence::type_id::create("seq");

        seq.start(env.agent.sequencer);

        `uvm_info(
            "TEST",
            "UART UVM TEST COMPLETED",
            UVM_LOW
        )

        phase.drop_objection(this);

    endtask

endclass
