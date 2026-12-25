
class uart_sequence extends uvm_sequence #(uart_transaction);

    `uvm_object_utils(uart_sequence)

    function new(string name = "uart_sequence");

        super.new(name);

    endfunction

    task body();

        uart_transaction req;

        bit [7:0] test_data[7] = '{
            8'h00,
            8'hFF,
            8'h55,
            8'hAA,
            8'hA5,
            8'h96,
            8'h3C
        };

        // Directed testing

        foreach (test_data[i]) begin

            req = uart_transaction::type_id::create("req");

            start_item(req);

            req.data = test_data[i];

            finish_item(req);

        end

        // Random testing

        repeat (20) begin

            req = uart_transaction::type_id::create("req");

            start_item(req);

            if (!req.randomize())
                `uvm_error("SEQ", "Randomization failed")

            finish_item(req);

        end

    endtask

endclass
