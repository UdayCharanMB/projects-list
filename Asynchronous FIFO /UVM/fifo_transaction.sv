
class fifo_transaction extends uvm_sequence_item;

    rand bit        wr_en;
    rand bit        rd_en;

    rand bit [7:0]  data;

    `uvm_object_utils_begin(fifo_transaction)
        `uvm_field_int(wr_en, UVM_ALL_ON)
        `uvm_field_int(rd_en, UVM_ALL_ON)
        `uvm_field_int(data, UVM_ALL_ON)
    `uvm_object_utils_end

    constraint valid_operation {
        !(wr_en && rd_en);
    }

    function new(string name = "fifo_transaction");
        super.new(name);
    endfunction

endclass
