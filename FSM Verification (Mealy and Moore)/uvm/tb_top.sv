
`timescale 1ns/1ps

module tb_top;

    import uvm_pkg::*;
    import fsm_pkg::*;

    logic clk;

    // Interface
    fsm_interface intf(clk);

    // Mealy FSM
    mealy_fsm DUT_MEALY (
        .clk       (clk),
        .rst       (intf.rst),
        .din       (intf.din),
        .mealy_out (intf.mealy_out)
    );

    // Moore FSM
    moore_fsm DUT_MOORE (
        .clk        (clk),
        .rst        (intf.rst),
        .din        (intf.din),
        .moore_out  (intf.moore_out)
    );

    // Clock generator
    initial begin

        clk = 0;

        forever #5 clk = ~clk;

    end

    // UVM startup
    initial begin

        intf.rst = 0;
        intf.din = 0;

        // Share interface with UVM components
        uvm_config_db#(virtual fsm_interface)::set(
            null,
            "*",
            "vif",
            intf
        );

        run_test("fsm_test");

    end

    // Waveform
    initial begin

        $dumpfile("fsm_waveform.vcd");

        $dumpvars(0, tb_top);

    end

endmodule
