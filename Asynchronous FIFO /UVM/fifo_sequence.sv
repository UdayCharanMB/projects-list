class fifo_sequence extends uvm_sequence #(fifo_transaction);

    `uvm_object_utils(fifo_sequence)

function new(string name = "fifo_sequence");
        super.new(name);
    endfunction

    task body();

        fifo_transaction tr;

// Write 8 data words
        for (int i = 0; i< 8; i++) begin

            tr = fifo_transaction::type_id::create("tr");

            start_item(tr);

tr.wr_en = 1;
            tr.rd_en = 0;
            tr.data  = 8'h10 + i;

            finish_item(tr);

        end

// Read 8 data words
        for (int i = 0; i< 8; i++) begin

            tr = fifo_transaction::type_id::create("tr");

            start_item(tr);

tr.wr_en = 0;
            tr.rd_en = 1;
            tr.data  = 0;

            finish_item(tr);

        end

// Random write/read operations
        repeat (20) begin

            tr = fifo_transaction::type_id::create("tr");

            start_item(tr);

if (!tr.randomize() with )
`uvm_fatal("SEQ", "Randomization failed")

finish_item(tr);

end

endtask

endclass
