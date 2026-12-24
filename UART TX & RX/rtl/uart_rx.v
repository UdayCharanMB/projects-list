
module uart_rx #(
    parameter CLKS_PER_BIT = 16
)(
    input wire clk,
    input wire rst,
    input wire rx,

    output reg [7:0] rx_data,
    output reg rx_valid,
    output reg framing_error
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    reg rx_meta;
    reg rx_sync;

    reg [15:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] data_reg;

    // Two-stage synchronizer
    always @(posedge clk) begin

        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end

        else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    always @(posedge clk) begin

        if (rst) begin

            state         <= IDLE;
            clk_count     <= 0;
            bit_index     <= 0;
            data_reg      <= 0;
            rx_data       <= 0;
            rx_valid      <= 0;
            framing_error <= 0;

        end

        else begin

            rx_valid      <= 1'b0;
            framing_error <= 1'b0;

            case (state)

                IDLE: begin

                    if (rx_sync == 1'b0) begin

                        clk_count <= (CLKS_PER_BIT / 2) - 1;
                        state     <= START;

                    end
                end

                START: begin

                    if (clk_count == 0) begin

                        if (rx_sync == 1'b0) begin

                            clk_count <= CLKS_PER_BIT - 1;
                            bit_index <= 0;

                            state <= DATA;

                        end

                        else begin
                            state <= IDLE;
                        end
                    end

                    else begin
                        clk_count <= clk_count - 1;
                    end
                end

                DATA: begin

                    if (clk_count == 0) begin

                        data_reg[bit_index] <= rx_sync;

                        clk_count <= CLKS_PER_BIT - 1;

                        if (bit_index == 7) begin
                            state <= STOP;
                        end

                        else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end

                    else begin
                        clk_count <= clk_count - 1;
                    end
                end

                STOP: begin

                    if (clk_count == 0) begin

                        if (rx_sync == 1'b1) begin

                            rx_data  <= data_reg;
                            rx_valid <= 1'b1;

                        end

                        else begin

                            framing_error <= 1'b1;

                        end

                        state <= IDLE;

                    end

                    else begin
                        clk_count <= clk_count - 1;
                    end
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule
