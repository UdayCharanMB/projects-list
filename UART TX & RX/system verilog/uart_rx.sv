
module uart_rx #(
    parameter int CLKS_PER_BIT = 5208
)(
    input  logic       clk,
    input  logic       rst,
    input  logic       rx,

    output logic [7:0] rx_data,
    output logic       rx_valid,
    output logic       frame_error
);

    typedef enum logic [1:0] {
        IDLE,
        START,
        DATA,
        STOP
    } state_t;

    state_t state;

    logic rx_sync1;
    logic rx_sync2;

    logic [$clog2(CLKS_PER_BIT)-1:0] clk_count;
    logic [2:0] bit_index;
    logic [7:0] data_reg;

    always_ff @(posedge clk) begin

        if (rst) begin
            rx_sync1   <= 1'b1;
            rx_sync2   <= 1'b1;

            state      <= IDLE;
            clk_count  <= '0;
            bit_index  <= '0;
            data_reg   <= '0;

            rx_data    <= '0;
            rx_valid   <= 1'b0;
            frame_error <= 1'b0;
        end

        else begin

            // Synchronize asynchronous RX input
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;

            rx_valid    <= 1'b0;
            frame_error <= 1'b0;

            case (state)

                IDLE: begin
                    clk_count <= '0;

                    if (rx_sync2 == 1'b0) begin
                        state <= START;
                    end
                end

                START: begin

                    if (clk_count == (CLKS_PER_BIT/2)-1) begin

                        clk_count <= '0;

                        if (rx_sync2 == 1'b0) begin
                            bit_index <= '0;
                            state <= DATA;
                        end
                        else begin
                            state <= IDLE;
                        end

                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end

                end

                DATA: begin

                    if (clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= '0;

                        data_reg[bit_index] <= rx_sync2;

                        if (bit_index == 3'd7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1'b1;

                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end

                end

                STOP: begin

                    if (clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= '0;

                        if (rx_sync2 == 1'b1) begin
                            rx_data  <= data_reg;
                            rx_valid <= 1'b1;
                        end
                        else begin
                            frame_error <= 1'b1;
                        end

                        state <= IDLE;

                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end

                end

                default: begin
                    state <= IDLE;
                end

            endcase

        end
    end

endmodule
