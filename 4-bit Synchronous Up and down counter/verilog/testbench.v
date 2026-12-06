
`timescale 1ns/1ps

module tb_up_down_counter;

    // Testbench signals
    reg clk;
    reg rst;
    reg enable;
    reg up_down;

    wire [3:0] count;

    // Reference model
    reg [3:0] expected_count;

    integer test_count;
    integer error_count;

    // DUT instantiation
    up_down_counter DUT (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .up_down(up_down),
        .count(count)
    );

    // Clock generation: 10ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Reference model
    always @(posedge clk) begin
        if (rst)
            expected_count <= 4'd0;
        else if (enable) begin
            if (up_down)
                expected_count <= expected_count + 1'b1;
            else
                expected_count <= expected_count - 1'b1;
        end
    end

    // Self-checking mechanism
    always @(posedge clk) begin
        #1;

        test_count = test_count + 1;

        if (count !== expected_count) begin
            error_count = error_count + 1;

            $display("FAIL at time=%0t | Actual=%0d | Expected=%0d",
                     $time, count, expected_count);
        end
        else begin
            $display("PASS at time=%0t | Count=%0d",
                     $time, count);
        end
    end

    // Test stimulus
    initial begin

        rst = 1;
        enable = 0;
        up_down = 1;

        expected_count = 0;
        test_count = 0;
        error_count = 0;

        // VCD waveform generation
        $dumpfile("counter.vcd");
        $dumpvars(0, tb_up_down_counter);

        // TEST 1: Synchronous Reset
        $display("\nTEST 1: RESET");

        @(negedge clk);
        rst = 1;

        repeat (2) @(negedge clk);
        rst = 0;

        // TEST 2: UP COUNT
        $display("\nTEST 2: UP COUNT");

        enable = 1;
        up_down = 1;

        repeat (20) @(negedge clk);

        // TEST 3: DOWN COUNT
        $display("\nTEST 3: DOWN COUNT");

        up_down = 0;

        repeat (20) @(negedge clk);

        // TEST 4: HOLD
        $display("\nTEST 4: HOLD");

        enable = 0;

        repeat (5) @(negedge clk);

        // TEST 5: OVERFLOW
        $display("\nTEST 5: OVERFLOW");

        rst = 1;
        @(negedge clk);
        rst = 0;

        enable = 1;
        up_down = 1;

        repeat (16) @(negedge clk);

        // TEST 6: UNDERFLOW
        $display("\nTEST 6: UNDERFLOW");

        rst = 1;
        @(negedge clk);
        rst = 0;

        up_down = 0;

        repeat (1) @(negedge clk);

        // TEST 7: RANDOM TESTING
        $display("\nTEST 7: RANDOM TESTING");

        repeat (100) begin
            enable = $random;
            up_down = $random;

            @(negedge clk);
        end

        // TEST SUMMARY
        enable = 0;

        repeat (2) @(negedge clk);

        $display("\n==================================");
        $display("        VERIFICATION SUMMARY");
        $display("==================================");

        $display("Total Test Cycles : %0d", test_count);
        $display("Total Errors      : %0d", error_count);

        if (error_count == 0)
            $display("FINAL STATUS: ALL TESTS PASSED");
        else
            $display("FINAL STATUS: VERIFICATION FAILED");

        $display("==================================");

        $finish;
    end

endmodule
