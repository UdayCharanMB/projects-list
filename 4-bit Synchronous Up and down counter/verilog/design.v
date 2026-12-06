
`timescale 1ns/1ps

module up_down_counter (
    input wire clk,
    input wire rst,
    input wire enable,
    input wire up_down,
    output reg [3:0] count
);

    always @(posedge clk) begin
        if (rst) begin
            count <= 4'b0000;
        end
        else if (enable) begin
            if (up_down)
                count <= count + 1'b1;
            else
                count <= count - 1'b1;
        end
        else begin
            count <= count;
        end
    end

endmodule
