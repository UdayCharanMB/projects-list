`timescale 1ns/1ps

module tb_fsm;

    logic clk;

    // Interface instance
    fsm_interface intf(clk);

    // Mealy DUT
    mealy_fsm DUT_MEALY (
        .clk       (clk),
        .rst       (intf.rst),
        .din       (intf.din),
        .mealy_out (intf.mealy_out)
    );

    // Moore DUT
    moore_fsm DUT_MOORE (
        .clk        (clk),
        .rst        (intf.rst),
        .din        (intf.din),
        .moore_out  (intf.moore_out)
    );

    // Environment handle
    fsm_environment env;

    // Clock generation
    initial begin

        clk = 0;

        forever #5 clk = ~clk;

    end

    // Main simulation
    initial begin

        intf.rst = 0;
        intf.din = 0;
        intf.done = 0;

        // Initialise environment
        env = new(intf);

        // Start verification
        env.run();

        $display("\nFSM TESTBENCH FINISHED");

        $finish;

    end

    // Waveform generation
    initial begin

        $dumpfile("fsm_waveform.vcd");

        $dumpvars(0, tb_fsm);

    end

    // Simulation timeout
    initial begin

        #20000;

        $fatal(1, "SIMULATION TIMEOUT");

    end

endmodule
