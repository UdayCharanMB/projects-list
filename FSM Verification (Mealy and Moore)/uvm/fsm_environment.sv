
class fsm_environment extends uvm_env;

    `uvm_component_utils(fsm_environment)

    fsm_agent agent;

    fsm_scoreboard scb;

    function new(
        string name = "fsm_environment",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        agent = fsm_agent::type_id::create(
            "agent", this
        );

        scb = fsm_scoreboard::type_id::create(
            "scb", this
        );

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        agent.mon.ap.connect(
            scb.analysis_export
        );

    endfunction

endclass
