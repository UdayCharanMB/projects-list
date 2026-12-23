
class fsm_config extends uvm_object;

    `uvm_object_utils(fsm_config)

    // Agent configuration
    uvm_active_passive_enum is_active = UVM_ACTIVE;

    // Verification configuration
    int unsigned num_random_transactions = 1000;

    bit enable_coverage = 1;

    bit enable_assertions = 1;

    // Simulation settings
    bit enable_mealy = 1;

    bit enable_moore = 1;

    function new(string name = "fsm_config");

        super.new(name);

    endfunction

endclass
