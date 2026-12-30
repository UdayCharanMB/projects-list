`timescale 1ns/1ps

module tb_async_fifo;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 3;
    parameter DEPTH = 8;

    reg wr_clk;
    reg rd_clk;
    reg rst_n;

    reg wr_en;
    reg rd_en;

    reg [DATA_WIDTH-1:0] din;

    wire [DATA_WIDTH-1:0] dout;
    wire full;
    wire empty;

    // Expected data storage
    reg [DATA_WIDTH-1:0] expected [0:255];

    integer exp_wr;
    integer exp_rd;
    integer i;

    // --------------------------------
    // DUT instantiation
    // --------------------------------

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

    // --------------------------------
    // Write clock: 100 MHz
    // --------------------------------

    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    // --------------------------------
    // Read clock: 50 MHz
    // --------------------------------

    initial begin
        rd_clk = 0;
        forever #10 rd_clk = ~rd_clk;
    end

    // --------------------------------
    // Write task
    // --------------------------------

    task write_data;
        input [DATA_WIDTH-1:0] data;
        begin
            @(negedge wr_clk);

            if (full) begin
                $display("ERROR: FIFO FULL - Write rejected");
                $stop;
            end

            wr_en = 1;
            din = data;

            @(posedge wr_clk);
            #1;

            expected[exp_wr] = data;
            exp_wr = exp_wr + 1;

            @(negedge wr_clk);
            wr_en = 0;
        end
    endtask

    // --------------------------------
    // Read task
    // --------------------------------

    task read_data;
        reg [DATA_WIDTH-1:0] expected_data;
        begin
            @(negedge rd_clk);

            if (empty) begin
                $display("ERROR: FIFO EMPTY - Read rejected");
                $stop;
            end

            expected_data = expected[exp_rd];

            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (dout !== expected_data) begin
                $display("DATA MISMATCH!");
                $display("Expected = %h", expected_data);
                $display("Actual   = %h", dout);
                $stop;
            end
            else begin
                $display("PASS: Expected=%h Actual=%h",
                         expected_data, dout);
            end

            exp_rd = exp_rd + 1;

            @(negedge rd_clk);
            rd_en = 0;
        end
    endtask

    // --------------------------------
    // Main test sequence
    // --------------------------------

    initial begin

        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        din = 0;

        exp_wr = 0;
        exp_rd = 0;

        $display("--------------------------------");
        $display(" ASYNCHRONOUS FIFO VERIFICATION");
        $display("--------------------------------");

        // Reset
        #25;
        rst_n = 1;

        #20;

        if (!empty)
            $display("ERROR: FIFO should be empty after reset");
        else
            $display("PASS: Reset test");

        // Test 1: Single write/read
        $display("\nTEST 1: SINGLE WRITE AND READ");

        write_data(8'hAA);
        read_data();

        // Test 2: Multiple writes
        $display("\nTEST 2: MULTIPLE WRITE OPERATIONS");

        write_data(8'h11);
        write_data(8'h22);
        write_data(8'h33);
        write_data(8'h44);

        // Test 3: Multiple reads
        $display("\nTEST 3: MULTIPLE READ OPERATIONS");

        read_data();
        read_data();
        read_data();
        read_data();

        // Test 4: FIFO full
        $display("\nTEST 4: FIFO FULL CONDITION");

        for (i = 0; i < DEPTH; i = i + 1)
            write_data(i + 8'h50);

        #1;

        if (full)
            $display("PASS: FIFO FULL flag asserted");
        else begin
            $display("ERROR: FIFO FULL flag not asserted");
            $stop;
        end

        // Test 5: Drain FIFO
        $display("\nTEST 5: READ ALL DATA");

        for (i = 0; i < DEPTH; i = i + 1)
            read_data();

        #1;

        if (empty)
            $display("PASS: FIFO EMPTY flag asserted");
        else begin
            $display("ERROR: FIFO EMPTY flag not asserted");
            $stop;
        end

        // Final result
        $display("\n--------------------------------");
        $display(" ALL TESTS COMPLETED");
        $display("--------------------------------");

        #20;
        $finish;

    end

    // --------------------------------
    // Waveform generation
    // --------------------------------

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_async_fifo);
    end

endmodule
