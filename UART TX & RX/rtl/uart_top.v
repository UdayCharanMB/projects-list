
`timescale 1ns/1ps

module uart_tb;

    parameter CLKS_PER_BIT = 16;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire tx_done;

    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_error;

    integer pass_count;
    integer fail_count;

    // DUT instantiation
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

        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

    // Clock generation: 10 MHz
    initial begin
        clk = 0;
        forever #50 clk = ~clk;
    end

    // Reset
    initial begin

        rst = 1;
        tx_start = 0;
        tx_data = 0;

        pass_count = 0;
        fail_count = 0;

        repeat (5) @(posedge clk);

        rst = 0;

    end

    // Transaction task
    task send_byte;

        input [7:0] data;

        begin

            @(negedge clk);

            tx_data = data;
            tx_start = 1;

            @(negedge clk);

            tx_start = 0;

            // Wait for receiver output
            fork

                begin

                    @(posedge rx_valid);

                    #1;

                    if (rx_data === data) begin

                        $display(
                            "PASS: Expected = %h, Received = %h",
                            data, rx_data
                        );

                        pass_count = pass_count + 1;

                    end

                    else begin

                        $display(
                            "FAIL: Expected = %h, Received = %h",
                            data, rx_data
                        );

                        fail_count = fail_count + 1;

                    end

                end

                begin

                    repeat (200) @(posedge clk);

                    $display("FAIL: RX TIMEOUT for data %h", data);

                    fail_count = fail_count + 1;

                    disable send_byte;

                end

            join_any

            disable fork;

            wait (tx_busy == 0);

            repeat (3) @(posedge clk);

        end

    endtask

    // Main test sequence
    initial begin

        wait (rst == 0);

        repeat (5) @(posedge clk);

        $display("----------------------------------");
        $display("UART VERIFICATION STARTED");
        $display("----------------------------------");

        // Test 1: All zeros
        send_byte(8'h00);

        // Test 2: All ones
        send_byte(8'hFF);

        // Test 3: Alternating bits
        send_byte(8'h55);

        // Test 4: Alternating bits
        send_byte(8'hAA);

        // Test 5: Random-looking pattern
        send_byte(8'hA5);

        // Test 6: Another pattern
        send_byte(8'h3C);

        repeat (20) @(posedge clk);

        $display("----------------------------------");
        $display("UART VERIFICATION SUMMARY");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);
        $display("----------------------------------");

        if (fail_count == 0)
            $display("OVERALL RESULT: TEST PASSED");
        else
            $display("OVERALL RESULT: TEST FAILED");

        $finish;

    end

    // Waveform generation
    initial begin

        $dumpfile("waveforms.vcd");
        $dumpvars(0, uart_tb);

    end

endmodule
