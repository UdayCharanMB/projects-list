
module tb_top;

    import uvm_pkg::*;

    import uart_pkg::*;

    // Clock
    logic clk;

    // Interface
    uart_if uif(clk);

    // Clock generation
    initial begin

        clk = 1'b0;

        forever #10 clk = ~clk;

    end

    // DUT instantiation
    uart_top #(
        .CLKS_PER_BIT(16)
    ) DUT (

        .clk(clk),
        .rst(uif.rst),

        .tx_start(uif.tx_start),
        .tx_data(uif.tx_data),

        .tx(uif.tx),
        .tx_busy(uif.tx_busy),
        .tx_done(uif.tx_done),

        .rx(uif.rx),
        .rx_data(uif.rx_data),
        .rx_valid(uif.rx_valid),
        .frame_error(uif.frame_error)

    );

    // Reset initialization
    initial begin

        uif.rst = 1'b1;

        uif.tx_start = 1'b0;

        uif.tx_data = 8'h00;

        repeat(5)
            @(negedge clk);

        uif.rst = 1'b0;

    end

    // Configure virtual interface and start UVM
    initial begin

        uvm_config_db#(virtual uart_if)::set(
            null,
            "*",
            "vif",
            uif
        );

        run_test("uart_test");

    end

endmodule
