
class fsm_random_sequence extends uvm_sequence #(fsm_transaction);

    `uvm_object_utils(fsm_random_sequence)

    function new(string name = "fsm_random_sequence");

        super.new(name);

    endfunction

    task body();

        fsm_transaction tr;

        `uvm_info("RANDOM", "Random sequence started", UVM_MEDIUM)

        repeat (1000) begin

            tr = fsm_transaction::type_id::create("tr");

            start_item(tr);

            if (!tr.randomize())
                `uvm_fatal("RANDOM", "Randomization failed")

            finish_item(tr);

        end

        `uvm_info("RANDOM", "Random sequence completed", UVM_MEDIUM)

    endtask

endclass
