class fsm_generator;

    mailbox #(fsm_transaction) gen2drv;

    int transaction_count;

    function new(mailbox #(fsm_transaction) gen2drv);

        this.gen2drv = gen2drv;
        transaction_count = 0;

    endfunction

    // Send one transaction
    task send_bit(input bit data, input bit reset);

        fsm_transaction tr;

        tr = new();

        tr.din = data;
        tr.rst = reset;

        tr.transaction_id = transaction_count;

        transaction_count++;

        gen2drv.put(tr);

    endtask

    // Send directed patterns
    task directed_test();

        // Reset
        send_bit(0, 1);

        // Valid sequence
        send_bit(1, 0);
        send_bit(0, 0);
        send_bit(1, 0);
        send_bit(1, 0);

        // Invalid sequence
        send_bit(0, 1);
        send_bit(1, 0);
        send_bit(0, 0);
        send_bit(1, 0);
        send_bit(0, 0);

        // Overlapping sequence
        send_bit(0, 1);
        send_bit(1, 0);
        send_bit(0, 0);
        send_bit(1, 0);
        send_bit(1, 0);
        send_bit(0, 0);
        send_bit(1, 0);
        send_bit(1, 0);

        // Reset during partial match
        send_bit(0, 1);
        send_bit(1, 0);
        send_bit(0, 0);
        send_bit(0, 1);

        // Valid sequence after reset
        send_bit(1, 0);
        send_bit(0, 0);
        send_bit(1, 0);
        send_bit(1, 0);

    endtask

    // Constrained-random testing
    task random_test(input int count);

        fsm_transaction tr;

        repeat (count) begin

            tr = new();

            if (!tr.randomize())
                $fatal("Transaction randomization failed");

            tr.transaction_id = transaction_count;

            transaction_count++;

            gen2drv.put(tr);

        end

    endtask

    // Main generator
    task run();

        fsm_transaction end_tr;

        $display("[GENERATOR] Directed testing started");

        directed_test();

        $display("[GENERATOR] Random testing started");

        random_test(1000);

        // End-of-test marker
        end_tr = new();

        end_tr.rst = 0;
        end_tr.din = 0;
        end_tr.transaction_id = -1;

        gen2drv.put(end_tr);

        $display(
            "[GENERATOR] Total generated transactions = %0d",
            transaction_count
        );

    endtask

endclass
