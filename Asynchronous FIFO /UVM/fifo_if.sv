
interface fifo_if (
    input logic wr_clk,
    input logic rd_clk
);

    logic rst_n;

    logic wr_en;
    logic rd_en;

    logic [7:0] din;
    logic [7:0] dout;

    logic full;
    logic empty;

    // Write clocking block
    clocking wr_cb @(negedge wr_clk);
        output wr_en;
        output din;
        input full;
    endclocking

    // Read clocking block
    clocking rd_cb @(negedge rd_clk);
        output rd_en;
        input empty;
    endclocking

endinterface
