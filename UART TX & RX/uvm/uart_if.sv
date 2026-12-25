
interface uart_if(input logic clk);

    // Reset
    logic rst;

    // UART Transmitter signals
    logic tx_start;
    logic [7:0] tx_data;

    logic tx;
    logic tx_busy;
    logic tx_done;

    // UART Receiver signals
    wire rx;

    logic [7:0] rx_data;
    logic rx_valid;
    logic frame_error;

    // Loopback connection
    assign rx = tx;

endinterface
