
module alu (
    input  wire [7:0] A,
    input  wire [7:0] B,
    input  wire [3:0] opcode,

    output reg  [7:0] result,
    output reg        carry,
    output reg        zero,
    output reg        negative,
    output reg        overflow
);

    reg [8:0] temp;

    always @(*) begin

        // Default values
        result   = 8'h00;
        carry    = 1'b0;
        zero     = 1'b0;
        negative = 1'b0;
        overflow = 1'b0;
        temp     = 9'h000;

        case (opcode)

            // ADD
            4'b0000: begin
                temp = {1'b0, A} + {1'b0, B};
                result = temp[7:0];
                carry = temp[8];
                overflow =
                    (~(A[7] ^ B[7])) &
                    (result[7] ^ A[7]);
            end

            // SUB
            4'b0001: begin
                temp = {1'b0, A} - {1'b0, B];
                result = temp[7:0];
                carry = (A >= B);
                overflow =
                    (A[7] ^ B[7]) &
                    (result[7] ^ A[7]);
            end

            // AND
            4'b0010: result = A & B;

            // OR
            4'b0011: result = A | B;

            // XOR
            4'b0100: result = A ^ B;

            // NOT
            4'b0101: result = ~A;

            // NAND
            4'b0110: result = ~(A & B);

            // NOR
            4'b0111: result = ~(A | B);

            // Logical Shift Left
            4'b1000: result = A << B[2:0];

            // Logical Shift Right
            4'b1001: result = A >> B[2:0];

            // Increment
            4'b1010: begin
                result = A + 8'd1;
                carry = (A == 8'hFF);
                overflow = (A == 8'h7F);
            end

            // Decrement
            4'b1011: begin
                result = A - 8'd1;
                carry = (A != 8'h00);
                overflow = (A == 8'h80);
            end

            // Pass A
            4'b1100: result = A;

            // Pass B
            4'b1101: result = B;

            // Compare Equal
            4'b1110: result = (A == B) ? 8'h01 : 8'h00;

            // Reserved
            4'b1111: result = 8'h00;

            default: result = 8'h00;

        endcase

        // Common flags
        zero = (result == 8'h00);
        negative = result[7];

    end

endmodule
