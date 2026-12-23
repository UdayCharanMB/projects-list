
`timescale 1ns/1ps

module tb_fsm;

    // ------------------------------------
    // 1. Testbench signals
    // ------------------------------------

    logic clk;
    logic rst;
    logic din;

    logic mealy_out;
    logic moore_out;

    // Reference model
    logic [3:0] history;
    logic expected;

    integer test_count;
    integer error_count;
    integer detection_count;
    integer overlap_count;

    integer bit_count;
    integer last_detection_index;

    integer i;

    int unsigned seed = 32'h1234ABCD;

    logic random_bit;

    // ------------------------------------
    // 2. DUT instantiation
    // ------------------------------------

    mealy_fsm DUT_MEALY (
        .clk       (clk),
        .rst       (rst),
        .din       (din),
        .mealy_out (mealy_out)
    );

    moore_fsm DUT_MOORE (
        .clk        (clk),
        .rst        (rst),
        .din        (din),
        .moore_out  (moore_out)
    );

    // ------------------------------------
    // 3. Clock generation
    // ------------------------------------

    initial begin
        clk = 0;

        forever #5 clk = ~clk;
    end

    // ------------------------------------
    // 4. Waveform generation
    // ------------------------------------

    initial begin
        $dumpfile("fsm_waveform.vcd");
        $dumpvars(0, tb_fsm);
    end

    // ------------------------------------
    // 5. Functional coverage
    // ------------------------------------

    covergroup fsm_coverage;

        option.per_instance = 1;

        // Input coverage
        input_cp: coverpoint din {
            bins zero = {0};
            bins one  = {1};
        }

        // Mealy output coverage
        mealy_cp: coverpoint mealy_out {
            bins no_detection = {0};
            bins detection    = {1};
        }

        // Moore output coverage
        moore_cp: coverpoint moore_out {
            bins no_detection = {0};
            bins detection    = {1};
        }

        // Input and Mealy output combinations
        input_mealy_cross: cross input_cp, mealy_cp;

    endgroup

    fsm_coverage coverage = new();

    // ------------------------------------
    // 6. Reset task
    // ------------------------------------

    task automatic reset_fsm();

        begin

            @(negedge clk);

            rst = 1;
            din = 0;

            @(posedge clk);

            #1;

            if (mealy_out !== 0 ||
                moore_out !== 0) begin

                $error("RESET CHECK FAILED");

                error_count++;

            end

            history = 4'b0000;

            bit_count = 0;

            last_detection_index = -100;

            @(negedge clk);

            rst = 0;

            $display("[RESET] FSM reset completed");

        end

    endtask

    // ------------------------------------
    // 7. Reference model and scoreboard
    // ------------------------------------

    task automatic apply_bit(input logic bit_in);

        begin

            @(negedge clk);

            din = bit_in;

            // Independent reference model
            expected = ({history[2:0], bit_in}
                        == 4'b1011);

            // Update reference history
            history = {history[2:0], bit_in};

            bit_count++;

            // --------------------------------
            // Check Mealy output
            // --------------------------------

            #1;

            test_count++;

            if (mealy_out !== expected) begin

                $error(
                    "MEALY MISMATCH: Input=%b Expected=%b Actual=%b",
                    bit_in, expected, mealy_out
                );

                error_count++;

            end

            // --------------------------------
            // Detection tracking
            // --------------------------------

            if (expected) begin

                detection_count++;

                if (bit_count - last_detection_index == 3)
                    overlap_count++;

                last_detection_index = bit_count;

            end

            // --------------------------------
            // Check Moore output
            // --------------------------------

            @(posedge clk);

            #1;

            if (moore_out !== expected) begin

                $error(
                    "MOORE MISMATCH: Input=%b Expected=%b Actual=%b",
                    bit_in, expected, moore_out
                );

                error_count++;

            end

            // Sample functional coverage
            coverage.sample();

            $display(
                "[CHECK] Input=%b Expected=%b Mealy=%b Moore=%b",
                bit_in,
                expected,
                mealy_out,
                moore_out
            );

        end

    endtask

    // ------------------------------------
    // 8. Directed test task
    // ------------------------------------

    task automatic send_pattern(input string pattern);

        begin

            foreach (pattern[j]) begin

                apply_bit(pattern[j] == "1");

            end

        end

    endtask

    // ------------------------------------
    // 9. Main test sequence
    // ------------------------------------

    initial begin

        // Initialisation
        rst = 0;
        din = 0;

        history = 0;

        expected = 0;

        test_count = 0;
        error_count = 0;

        detection_count = 0;
        overlap_count = 0;

        bit_count = 0;

        last_detection_index = -100;

        $display("================================");
        $display("SYSTEMVERILOG FSM VERIFICATION");
        $display("================================");

        // TC01: Reset
        $display("\nTC01: RESET TEST");

        reset_fsm();

        // TC02: Valid sequence
        $display("\nTC02: VALID SEQUENCE 1011");

        send_pattern("1011");

        // TC03: Invalid sequence
        $display("\nTC03: INVALID SEQUENCE 1010");

        reset_fsm();

        send_pattern("1010");

        // TC04: All zeros
        $display("\nTC04: ALL ZERO INPUT");

        reset_fsm();

        send_pattern("00000000");

        // TC05: All ones
        $display("\nTC05: ALL ONE INPUT");

        reset_fsm();

        send_pattern("11111111");

        // TC06: Overlapping sequence
        $display("\nTC06: OVERLAPPING DETECTION");

        reset_fsm();

        send_pattern("1011011");

        // TC07: Multiple sequence detection
        $display("\nTC07: MULTIPLE DETECTIONS");

        reset_fsm();

        send_pattern("10111011");

        // TC08: Reset during partial sequence
        $display("\nTC08: RESET DURING PARTIAL MATCH");

        reset_fsm();

        send_pattern("10");

        reset_fsm();

        send_pattern("1011");

        // TC09: Random input testing
        $display("\nTC09: RANDOM INPUT TESTING");

        reset_fsm();

        for (i = 0; i < 1000; i++) begin

            random_bit = $urandom(seed) & 1;

            apply_bit(random_bit);

        end

        // --------------------------------
        // 10. Final verification report
        // --------------------------------

        $display("\n================================");
        $display("VERIFICATION SUMMARY");
        $display("================================");

        $display("Total input checks : %0d", test_count);

        $display("Total errors       : %0d", error_count);

        $display("Detections         : %0d", detection_count);

        $display("Overlapping events : %0d", overlap_count);

        $display(
            "Functional coverage: %0.2f%%",
            coverage.get_inst_coverage()
        );

        if (error_count == 0) begin

            $display("\nFINAL RESULT: PASS");

        end
        else begin

            $display("\nFINAL RESULT: FAIL");

        end

        $display("================================");

        $finish;

    end

endmodule
