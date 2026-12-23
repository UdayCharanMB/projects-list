class fsm_scoreboard;

    mailbox #(fsm_transaction) mon2scb;

    bit [3:0] history;

    bit expected;

    int total_checks;
    int error_count;
    int detection_count;

    function new(mailbox #(fsm_transaction) mon2scb);

        this.mon2scb = mon2scb;

        history = 0;

        total_checks = 0;
        error_count = 0;
        detection_count = 0;

    endfunction

    task run();

        fsm_transaction tr;

        $display("[SCOREBOARD] Started");

        forever begin

            mon2scb.get(tr);

            // End-of-test marker
            if (tr.transaction_id == -1)
                break;

            total_checks++;

            // Reset handling
            if (tr.rst) begin

                history = 0;
                expected = 0;

            end
            else begin

                // Independent reference model
                expected =
                    ({history[2:0], tr.din} == 4'b1011);

                history = {history[2:0], tr.din};

            end

            // Check Mealy output only when not in reset
            if (!tr.rst) begin

                if (tr.mealy_out !== expected) begin

                    error_count++;

                    $error(
                        "[MEALY FAIL] ID=%0d Expected=%0b Actual=%0b",
                        tr.transaction_id,
                        expected,
                        tr.mealy_out
                    );

                end

            end

            // Moore output must be zero during reset
            if (tr.moore_out !== expected) begin

                error_count++;

                $error(
                    "[MOORE FAIL] ID=%0d Expected=%0b Actual=%0b",
                    tr.transaction_id,
                    expected,
                    tr.moore_out
                );

            end

            if (expected)
                detection_count++;

        end

        $display("\n========== SCOREBOARD REPORT ==========");

        $display("Total checks : %0d", total_checks);

        $display("Detections   : %0d", detection_count);

        $display("Errors       : %0d", error_count);

        if (error_count == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");

        $display("=======================================");

    endtask

endclass
