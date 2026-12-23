
class fsm_transaction extends uvm_sequence_item;

    rand bit din;
    rand bit rst;

    bit mealy_out;
    bit moore_out;

    int transaction_id;

    // Reset is intentionally less frequent
    constraint reset_c {
        rst dist {0 := 95, 1 := 5};
    }

    `uvm_object_utils_begin(fsm_transaction)
        `uvm_field_int(din, UVM_ALL_ON)
        `uvm_field_int(rst, UVM_ALL_ON)
        `uvm_field_int(mealy_out, UVM_ALL_ON)
        `uvm_field_int(moore_out, UVM_ALL_ON)
        `uvm_field_int(transaction_id, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "fsm_transaction");

        super.new(name);

    endfunction

endclass
