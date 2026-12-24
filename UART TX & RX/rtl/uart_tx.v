
module uart_tx #(
    parameter CLKS_PER_BIT = 16
)(
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,

    output reg tx,
    output reg tx_busy,
    output reg tx_done
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [15:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] data_reg;

    always @(posedge clk) begin

        if (rst) begin
            state     <= IDLE;
            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            tx_done   <= 1'b0;
            clk_count <= 0;
            bit_index <= 0;
            data_reg  <= 0;
        end

        else begin

            tx_done <= 1'b0;

            case (state)

                IDLE: begin

                    tx      <= 1'b1;
                    tx_busy <= 1'b0;

                    if (tx_start) begin

                        data_reg  <= tx_data;
                        clk_count <= CLKS_PER_BIT - 1;
                        bit_index <= 0;

                        tx        <= 1'b0;
                        tx_busy   <= 1'b1;

                        state     <= START;
                    end
                end

                START: begin

                    if (clk_count == 0) begin

                        tx        <= data_reg[0];
                        clk_count <= CLKS_PER_BIT - 1;

                        state     <= DATA;
                    end

                    else begin
                        clk_count <= clk_count - 1;
                    end
                end

                DATA: begin

                    if (clk_count == 0) begin

                        clk_count <= CLKS_PER_BIT - 1;

                        if (bit_index == 7) begin

                            tx    <= 1'b1;
                            state <= STOP;

                        end

                        else begin

                            data_reg <= {1'b0, data_reg[7:1]};
                            bit_index <= bit_index + 1'b1;

                            tx <= data_reg[1];
                        end
                    end

                    else begin
                        clk_count <= clk_count - 1;
                    end
                end

                STOP: begin

                    if (clk_count == 0) begin

                        tx      <= 1'b1;
                        tx_done <= 1'b1;
                        tx_busy <= 1'b0;

                        state   <= IDLE;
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
