class fsm_test extends uvm_test;

    `uvm_component_utils(fsm_test)

    fsm_environment env;

function new(
        string name = "fsm_test",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

env = fsm_environment::type_id::create(
            "env", this
        );

    endfunction

    task run_phase(uvm_phase phase);

        fsm_directed_sequence directed_seq;

        fsm_random_sequence random_seq;

        phase.raise_objection(this);

`uvm_info(
            "TEST",
            "FSM UVM verification started",
            UVM_MEDIUM
        )

// Directed sequence
        directed_seq =
            fsm_directed_sequence::type_id::create(
                "directed_seq"
            );

        directed_seq.start(env.agent.seqr);

// Random sequence
        random_seq =
            fsm_random_sequence::type_id::create(
                "random_seq"
            );

        random_seq.start(env.agent.seqr);

`uvm_info(
            "TEST",
            "FSM UVM verification completed",
            UVM_MEDIUM
        )

        phase.drop_objection(this);

    endtask

endclass
