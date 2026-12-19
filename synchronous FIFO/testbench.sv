`timescale 1ns/1ps

module fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter FIFO_DEPTH = 16;

    logic clk;
    logic rst_n;

    logic wr_en;
    logic rd_en;

    logic [DATA_WIDTH-1:0] din;
    logic [DATA_WIDTH-1:0] dout;

    logic full;
    logic empty;

    integer errors = 0;
    integer tests  = 0;

    // Reference model
    logic [DATA_WIDTH-1:0] ref_queue[$];

    // DUT instantiation
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // Reference model and scoreboard
    logic expected_write;
    logic expected_read;
    logic [DATA_WIDTH-1:0] expected_data;

    always @(posedge clk) begin

        if (!rst_n) begin
            ref_queue.delete();
        end
        else begin

            expected_write = wr_en && !full;
            expected_read  = rd_en && !empty;

            if (expected_read) begin
                expected_data = ref_queue.pop_front();
            end

            if (expected_write) begin
                ref_queue.push_back(din);
            end

            // Wait for DUT nonblocking assignments
            #1;

            if (expected_read) begin
                tests = tests + 1;

                if (dout !== expected_data) begin
                    errors = errors + 1;

                    $display(
                        "ERROR: Expected=%0h Actual=%0h Time=%0t",
                        expected_data, dout, $time
                    );
                end
                else begin
                    $display(
                        "PASS: Read Data=%0h Time=%0t",
                        dout, $time
                    );
                end
            end

        end
    end

    // Drive one transaction
    task automatic drive_cycle(
        input logic write_enable,
        input logic read_enable,
        input logic [DATA_WIDTH-1:0] data
    );
        begin
            @(negedge clk);

            wr_en = write_enable;
            rd_en = read_enable;
            din   = data;

            @(negedge clk);

            wr_en = 0;
            rd_en = 0;
            din   = 0;
        end
    endtask

    // Reset
    task automatic reset_fifo;
        begin
            rst_n = 0;
            wr_en = 0;
            rd_en = 0;
            din   = 0;

            repeat (3) @(negedge clk);

            rst_n = 1;

            repeat (2) @(negedge clk);

            $display("\nRESET COMPLETED\n");
        end
    endtask

    // Main test
    integer i;

    initial begin

        $dumpfile("fifo.vcd");
        $dumpvars(0, fifo_tb);

        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        din   = 0;

        reset_fifo();

        // TEST 1: Single write and read
        $display("\nTEST 1: SINGLE WRITE AND READ");

        drive_cycle(1, 0, 8'hA5);
        drive_cycle(0, 1, 8'h00);

        // TEST 2: Fill FIFO
        $display("\nTEST 2: FILL FIFO");

        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
            drive_cycle(1, 0, i);
        end

        // TEST 3: Write when FIFO is full
        $display("\nTEST 3: WRITE WHEN FULL");

        drive_cycle(1, 0, 8'hFF);

        // TEST 4: Read multiple values
        $display("\nTEST 4: READ FIFO");

        for (i = 0; i < 8; i = i + 1) begin
            drive_cycle(0, 1, 0);
        end

        // TEST 5: Simultaneous read and write
        $display("\nTEST 5: SIMULTANEOUS READ AND WRITE");

        repeat (5) begin
            drive_cycle(1, 1, $urandom);
        end

        // TEST 6: Drain FIFO
        $display("\nTEST 6: DRAIN FIFO");

        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
            drive_cycle(0, 1, 0);
        end

        // TEST 7: Read when empty
        $display("\nTEST 7: READ WHEN EMPTY");

        drive_cycle(0, 1, 0);

        // TEST 8: Random transactions
        $display("\nTEST 8: RANDOM TEST");

        repeat (500) begin
            drive_cycle(
                $urandom_range(0,1),
                $urandom_range(0,1),
                $urandom
            );
        end

        // Final drain
        $display("\nFINAL FIFO DRAIN");

        while (ref_queue.size() > 0) begin
            drive_cycle(0, 1, 0);
        end

        repeat (2) @(negedge clk);

        $display("\n================================");
        $display("       FIFO TEST SUMMARY");
        $display("================================");
        $display("Total Read Checks : %0d", tests);
        $display("Total Errors      : %0d", errors);

        if (errors == 0)
            $display("RESULT: TEST PASSED");
        else
            $display("RESULT: TEST FAILED");

        $display("================================");

        $finish;

    end

endmodule
