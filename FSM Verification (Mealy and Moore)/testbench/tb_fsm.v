`timescale 1ns/1ps

module tb_fsm;

    reg clk;
    reg rst;
    reg din;

    wire mealy_out;
    wire moore_out;

    integer test_count;
    integer error_count;
    integer i;

    reg [3:0] history;
    integer history_count;

    reg expected;

    // Instantiate Mealy FSM
    mealy_fsm DUT_MEALY (
        .clk(clk),
        .rst(rst),
        .din(din),
        .mealy_out(mealy_out)
    );

    // Instantiate Moore FSM
    moore_fsm DUT_MOORE (
        .clk(clk),
        .rst(rst),
        .din(din),
        .moore_out(moore_out)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Waveform generation
    initial begin
        $dumpfile("fsm_waveform.vcd");
        $dumpvars(0, tb_fsm);
    end

    // Reset task
    task reset_fsm;
    begin
        @(negedge clk);
        rst = 1;
        din = 0;

        @(posedge clk);
        #1;

        if (mealy_out !== 1'b0 ||
            moore_out !== 1'b0) begin

            $display("RESET TEST FAILED");

            error_count = error_count + 1;
        end

        history = 0;
        history_count = 0;

        @(negedge clk);
        rst = 0;

    end
    endtask

    // Input application and checking task
    task apply_input;
        input data_bit;

        begin

            @(negedge clk);

            din = data_bit;

            // Reference model
            expected = 0;

            if (history_count >= 3 &&
                {history[2:0], data_bit} == 4'b1011)
                expected = 1;

            // Check Mealy output before active clock edge
            #1;

            test_count = test_count + 1;

            if (mealy_out !== expected) begin

                $display(
                    "MEALY FAIL: time=%0t input=%b expected=%b actual=%b",
                    $time, data_bit, expected, mealy_out
                );

                error_count = error_count + 1;

            end

            // Update reference history
            history = {history[2:0], data_bit};

            if (history_count < 4)
                history_count = history_count + 1;

            // Check Moore output after active clock edge
            @(posedge clk);

            #1;

            if (moore_out !== expected) begin

                $display(
                    "MOORE FAIL: time=%0t input=%b expected=%b actual=%b",
                    $time, data_bit, expected, moore_out
                );

                error_count = error_count + 1;

            end

            $display(
                "Input=%b Expected=%b Mealy=%b Moore=%b",
                data_bit, expected, mealy_out, moore_out
            );

        end
    endtask

    // Main test sequence
    initial begin

        clk = 0;
        rst = 0;
        din = 0;

        test_count = 0;
        error_count = 0;

        history = 0;
        history_count = 0;

        $display("--------------------------------");
        $display("FSM VERIFICATION STARTED");
        $display("--------------------------------");

        // TC01: Reset test
        reset_fsm;

        // TC02: Valid sequence
        $display("TEST 02: Detect 1011");

        apply_input(1);
        apply_input(0);
        apply_input(1);
        apply_input(1);

        // TC03: Invalid sequence
        $display("TEST 03: Invalid sequence");

        reset_fsm;

        apply_input(1);
        apply_input(0);
        apply_input(1);
        apply_input(0);

        // TC04: All zeros
        $display("TEST 04: All zeros");

        reset_fsm;

        repeat (8)
            apply_input(0);

        // TC05: All ones
        $display("TEST 05: All ones");

        reset_fsm;

        repeat (8)
            apply_input(1);

        // TC06: Overlapping sequence
        $display("TEST 06: Overlapping detection");

        reset_fsm;

        apply_input(1);
        apply_input(0);
        apply_input(1);
        apply_input(1);
        apply_input(0);
        apply_input(1);
        apply_input(1);

        // TC07: Reset during partial sequence
        $display("TEST 07: Reset during partial match");

        reset_fsm;

        apply_input(1);
        apply_input(0);

        reset_fsm;

        apply_input(1);
        apply_input(0);
        apply_input(1);
        apply_input(1);

        // TC08: Random input test
        $display("TEST 08: Random input sequence");

        reset_fsm;

        for (i = 0; i < 100; i = i + 1)
            apply_input($random);

        // Final report
        $display("--------------------------------");
        $display("FSM VERIFICATION COMPLETED");
        $display("Total checks: %0d", test_count);
        $display("Total errors: %0d", error_count);

        if (error_count == 0)
            $display("FINAL RESULT: PASS");
        else
            $display("FINAL RESULT: FAIL");

        $display("--------------------------------");

        $finish;

    end

endmodule
