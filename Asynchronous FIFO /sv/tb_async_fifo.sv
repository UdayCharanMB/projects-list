
`timescale 1ns/1ps

module tb_async_fifo;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 3;
    parameter DEPTH = 8;

    logic wr_clk = 0;
    logic rd_clk = 0;
    logic rst_n;

    logic wr_en, rd_en;
    logic [DATA_WIDTH-1:0] din;

    logic [DATA_WIDTH-1:0] dout;
    logic full, empty;

    // Expected data queue
    logic [DATA_WIDTH-1:0] expected_q[$];

    logic [DATA_WIDTH-1:0] expected_data;

    integer i;
    integer wait_count;

    // DUT instantiation
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) DUT (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // Write clock: 100 MHz
    always #5 wr_clk = ~wr_clk;

    // Read clock: 50 MHz
    always #10 rd_clk = ~rd_clk;

    // Write task
    task automatic write_data(
        input logic [DATA_WIDTH-1:0] data
    );

        @(negedge wr_clk);

        if (full)
            $fatal(1, "ERROR: FIFO FULL");

        wr_en = 1;
        din = data;

        @(posedge wr_clk);

        expected_q.push_back(data);

        $display("[%0t] WRITE: %h", $time, data);

        @(negedge wr_clk);

        wr_en = 0;

    endtask

    // Read task
    task automatic read_data();

        // Wait for synchronized write pointer
        wait_count = 0;

        while (empty && wait_count < 20) begin
            @(negedge rd_clk);
            wait_count++;
        end

        if (empty)
            $fatal(1, "ERROR: FIFO EMPTY");

        if (expected_q.size() == 0)
            $fatal(1, "ERROR: Scoreboard queue empty");

        expected_data = expected_q[0];

        rd_en = 1;

        @(posedge rd_clk);

        #1;

        if (dout !== expected_data) begin

            $error("DATA MISMATCH!");
            $display("Expected: %h", expected_data);
            $display("Actual:   %h", dout);

            $fatal(1, "FIFO DATA ERROR");

        end
        else begin

            $display("[%0t] READ PASS: Expected=%h Actual=%h",
                     $time, expected_data, dout);

        end

        expected_data = expected_q.pop_front();

        @(negedge rd_clk);

        rd_en = 0;

    endtask

    // Main verification sequence
    initial begin

        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        din = 0;

        $display("\n================================");
        $display(" ASYNCHRONOUS FIFO VERIFICATION ");
        $display("================================\n");

        // Reset
        #37;
        rst_n = 1;

        @(negedge rd_clk);

        if (empty !== 1'b1)
            $fatal(1, "RESET TEST FAILED");

        $display("TEST 1: RESET PASSED");

        // Test 2: Single write and read
        $display("\nTEST 2: SINGLE WRITE/READ");

        write_data(8'hAA);
        read_data();

        // Test 3: Multiple writes
        $display("\nTEST 3: MULTIPLE WRITES");

        write_data(8'h11);
        write_data(8'h22);
        write_data(8'h33);
        write_data(8'h44);

        // Test 4: Multiple reads
        $display("\nTEST 4: MULTIPLE READS");

        read_data();
        read_data();
        read_data();
        read_data();

        // Test 5: FIFO full
        $display("\nTEST 5: FIFO FULL");

        for (i = 0; i < DEPTH; i++)
            write_data(8'h50 + i);

        @(negedge wr_clk);

        if (full !== 1'b1)
            $fatal(1, "FULL FLAG TEST FAILED");

        $display("FIFO FULL FLAG PASSED");

        // Test 6: Read all data
        $display("\nTEST 6: FIFO DRAIN");

        for (i = 0; i < DEPTH; i++)
            read_data();

        @(negedge rd_clk);

        if (empty !== 1'b1)
            $fatal(1, "EMPTY FLAG TEST FAILED");

        $display("FIFO EMPTY FLAG PASSED");

        // Final verification
        if (expected_q.size() != 0)
            $fatal(1, "SCOREBOARD NOT EMPTY");

        $display("\n================================");
        $display(" ALL TESTS PASSED SUCCESSFULLY ");
        $display("================================");

        #20;
        $finish;

    end

    // Waveform generation
    initial begin

        $dumpfile("async_fifo.vcd");
        $dumpvars(0, tb_async_fifo);

    end

    // Simulation timeout
    initial begin
        #10000;
        $fatal(1, "SIMULATION TIMEOUT");
    end

endmodule
