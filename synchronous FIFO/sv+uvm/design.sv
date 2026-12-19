
module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter FIFO_DEPTH = 16,
    parameter ADDR_WIDTH = $clog2(FIFO_DEPTH)
)(
    input  logic clk,
    input  logic rst_n,

    input  logic wr_en,
    input  logic rd_en,
    input  logic [DATA_WIDTH-1:0] din,

    output logic [DATA_WIDTH-1:0] dout,
    output logic full,
    output logic empty
);

    // FIFO Memory
    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    // Read and Write Pointers
    logic [ADDR_WIDTH-1:0] wr_ptr;
    logic [ADDR_WIDTH-1:0] rd_ptr;

    // Occupancy Counter
    logic [$clog2(FIFO_DEPTH+1)-1:0] count;

    // Accepted Operations
    logic wr_accept;
    logic rd_accept;

    // Status Flags
    assign full  = (count == FIFO_DEPTH);
    assign empty = (count == 0);

    // Control Logic
    assign wr_accept = wr_en && !full;
    assign rd_accept = rd_en && !empty;

    // Sequential FIFO Operations
    always_ff @(posedge clk) begin

        if (!rst_n) begin
            wr_ptr <= '0;
            rd_ptr <= '0;
            count  <= '0;
            dout   <= '0;
        end

        else begin

            // Write Operation
            if (wr_accept) begin
                mem[wr_ptr] <= din;
                wr_ptr <= wr_ptr + 1'b1;
            end

            // Read Operation
            if (rd_accept) begin
                dout <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end

            // Occupancy Counter Update
            case ({wr_accept, rd_accept})

                2'b10:
                    count <= count + 1'b1;

                2'b01:
                    count <= count - 1'b1;

                2'b11, 2'b00:
                    count <= count;

            endcase

        end
    end

endmodule
