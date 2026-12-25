
`timescale 1ns/1ps

module uart_tb;

    // --------------------------------
    // PARAMETERS
    // --------------------------------

    localparam int CLKS_PER_BIT = 16;
    localparam int CLK_PERIOD = 20;

    localparam time BIT_PERIOD =
        CLK_PERIOD * CLKS_PER_BIT;

    // --------------------------------
    // SIGNAL DECLARATION
    // --------------------------------

    logic clk;
    logic rst;

    logic tx_start;
    logic [7:0] tx_data;

    logic tx;
    logic tx_busy;
    logic tx_done;

    logic [7:0] rx_data;
    logic rx_valid;
    logic frame_error;

    logic rx_line;

    integer pass_count;
    integer fail_count;

    // --------------------------------
    // DUT INSTANTIATION
    // --------------------------------

    uart_top #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) DUT (

        .clk(clk),
        .rst(rst),

        .tx_start(tx_start),
        .tx_data(tx_data),

        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done),

        .rx(rx_line),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .frame_error(frame_error)

    );

    // --------------------------------
    // LOOPBACK CONNECTION
    // --------------------------------

    assign rx_line = tx;

    // --------------------------------
    // CLOCK GENERATION
    // --------------------------------

    initial begin

        clk = 0;

        forever #(CLK_PERIOD/2)
            clk = ~clk;

    end

    // --------------------------------
    // WAVEFORM GENERATION
    // --------------------------------

    initial begin

        $dumpfile("uart_waveform.vcd");

        $dumpvars(0, uart_tb);

    end

    // --------------------------------
    // RESET TASK
    // --------------------------------

    task automatic reset_dut();

        begin

            rst = 1'b1;

            tx_start = 1'b0;
            tx_data = 8'h00;

            repeat(5)
                @(negedge clk);

            rst = 1'b0;

            repeat(3)
                @(negedge clk);

            $display("RESET COMPLETED");

        end

    endtask

    // --------------------------------
    // TRANSMITTER FRAME CHECKER
    // --------------------------------

    task automatic check_tx_frame(
        input logic [7:0] expected_data
    );

        integer i;

        begin

            // Detect start bit
            @(negedge tx);

            // Check start bit at its centre
            #(BIT_PERIOD/2);

            if (tx !== 1'b0) begin

                $display("FAIL: Incorrect start bit");

                fail_count = fail_count + 1;

            end

            // Check all 8 data bits
            for (i = 0; i < 8; i = i + 1) begin

                #(BIT_PERIOD);

                if (tx !== expected_data[i]) begin

                    $display(
                        "FAIL: TX bit %0d mismatch",
                        i
                    );

                    fail_count = fail_count + 1;

                end

            end

            // Check stop bit
            #(BIT_PERIOD);

            if (tx !== 1'b1) begin

                $display("FAIL: Incorrect stop bit");

                fail_count = fail_count + 1;

            end
            else begin

                $display(
                    "PASS: TX frame verified for %02h",
                    expected_data
                );

                pass_count = pass_count + 1;

            end

        end

    endtask

    // --------------------------------
    // RECEIVER SCOREBOARD
    // --------------------------------

    task automatic check_rx_data(
        input logic [7:0] expected_data
    );

        integer timeout_count;
        logic received;

        begin

            timeout_count = 0;
            received = 0;

            // Wait for receiver valid signal
            while (
                (received == 0) &&
                (timeout_count < 300)
            ) begin

                @(negedge clk);

                if (rx_valid === 1'b1) begin

                    received = 1;

                    if (rx_data === expected_data) begin

                        $display(
                            "PASS: RX expected=%02h actual=%02h",
                            expected_data,
                            rx_data
                        );

                        pass_count = pass_count + 1;

                    end
                    else begin

                        $display(
                            "FAIL: RX expected=%02h actual=%02h",
                            expected_data,
                            rx_data
                        );

                        fail_count = fail_count + 1;

                    end

                end

                timeout_count = timeout_count + 1;

            end

            if (!received) begin

                $display(
                    "FAIL: RX TIMEOUT for expected data %02h",
                    expected_data
                );

                fail_count = fail_count + 1;

            end

        end

    endtask

    // --------------------------------
    // TRANSMISSION TASK
    // --------------------------------

    task automatic transmit_byte(
        input logic [7:0] data
    );

        begin

            // Wait for idle
            wait(tx_busy == 1'b0);

            @(negedge clk);

            tx_data = data;
            tx_start = 1'b1;

            @(negedge clk);

            tx_start = 1'b0;

            $display(
                "\nTRANSMITTING DATA = %02h",
                data
            );

            // Run independent TX and RX checking
            fork

                check_tx_frame(data);

                check_rx_data(data);

            join

            // Wait for transmitter completion
            wait(tx_done == 1'b1);

            @(negedge clk);

        end

    endtask

    // --------------------------------
    // MAIN TEST SEQUENCE
    // --------------------------------

    initial begin

        pass_count = 0;
        fail_count = 0;

        rst = 1'b1;
        tx_start = 1'b0;
        tx_data = 8'h00;

        $display("--------------------------------");
        $display(" UART VERIFICATION STARTED");
        $display("--------------------------------");

        reset_dut();

        // Test 1: All zeros
        transmit_byte(8'h00);

        // Test 2: All ones
        transmit_byte(8'hFF);

        // Test 3: Alternating pattern
        transmit_byte(8'h55);

        // Test 4: Opposite alternating pattern
        transmit_byte(8'hAA);

        // Test 5: Mixed pattern
        transmit_byte(8'hA5);

        // Test 6: Different bit pattern
        transmit_byte(8'h96);

        // Test 7: Another mixed pattern
        transmit_byte(8'h3C);

        // Test 8: Random data
        repeat(10) begin

            transmit_byte($urandom_range(0,255));

        end

        // --------------------------------
        // FINAL REPORT
        // --------------------------------

        $display("\n--------------------------------");
        $display(" UART VERIFICATION SUMMARY");
        $display("--------------------------------");

        $display("TOTAL PASS CHECKS = %0d", pass_count);

        $display("TOTAL FAIL CHECKS = %0d", fail_count);

        if (fail_count == 0)
            $display("FINAL RESULT: PASS");
        else
            $display("FINAL RESULT: FAIL");

        $display("--------------------------------");

        #100;

        $finish;

    end

    // --------------------------------
    // ERROR MONITOR
    // --------------------------------

    always @(posedge clk) begin

        if (!rst && frame_error) begin

            $display("ERROR: UART FRAMING ERROR DETECTED");

        end

    end

endmodule
