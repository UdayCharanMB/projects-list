`timescale 1ns/1ps

module tb_top;

import uvm_pkg::*;
    import fifo_pkg::*;

logic wr_clk = 0;
    logic rd_clk = 0;

// Independent clocks
    always #5 wr_clk = ~wr_clk;
    always #10 rd_clk = ~rd_clk;

// Interface instance
    fifo_if fifo (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk)
    );

// DUT instance
    async_fifo #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(3)
    ) DUT (

.wr_clk(wr_clk),
        .rd_clk(rd_clk),

        .rst_n(fifo.rst_n),

.wr_en(fifo.wr_en),
        .rd_en(fifo.rd_en),

.din(fifo.din),
        .dout(fifo.dout),

.full(fifo.full),
        .empty(fifo.empty)

    );

// Reset generation
    initial begin

        fifo.rst_n = 0;

fifo.wr_en = 0;
        fifo.rd_en = 0;
        fifo.din = 0;

        #37;

        fifo.rst_n = 1;

    end

// Connect virtual interface
    initial begin

uvm_config_db#(virtual fifo_if)::set(
            null,
            "*",
            "vif",
            fifo
        );

        run_test("fifo_test");

    end

endmodule
