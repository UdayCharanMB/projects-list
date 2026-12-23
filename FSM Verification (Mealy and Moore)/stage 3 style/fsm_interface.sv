interface fsm_interface(input logic clk);

    logic rst;
    logic din;

    logic mealy_out;
    logic moore_out;

    // Driver clocking block
    clocking driver_cb @(negedge clk);

        default input #1step output #0;

        output rst;
        output din;

    endclocking

    // Monitor clocking block
    clocking monitor_cb @(negedge clk);

        default input #1step;

        input rst;
        input din;
        input mealy_out;

    endclocking

endinterface
