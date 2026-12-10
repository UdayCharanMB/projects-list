
module alu (
    input  logic [3:0] A,
    input  logic [3:0] B,
    input  logic [2:0] opcode,

    output logic [3:0] result,
    output logic       zero,
    output logic       carry,
    output logic       overflow,
    output logic       negative
);

    logic [4:0] temp;

    always_comb begin

        // Default assignments
        result   = 4'b0000;
        carry    = 1'b0;
        overflow = 1'b0;
        temp     = 5'b00000;

        case (opcode)

            // ADD
            3'b000: begin
                temp = {1'b0, A} + {1'b0, B};

                result = temp[3:0];
                carry  = temp[4];

                overflow =
                    (~(A[3] ^ B[3])) &
                    (result[3] ^ A[3]);
            end

            // SUB
            3'b001: begin
                result = A - B;

                overflow =
                    (A[3] ^ B[3]) &
                    (result[3] ^ A[3]);
            end

            // AND
            3'b010: begin
                result = A & B;
            end

            // OR
            3'b011: begin
                result = A | B;
            end

            // XOR
            3'b100: begin
                result = A ^ B;
            end

            // NOT A
            3'b101: begin
                result = ~A;
            end

            // Shift Left
            3'b110: begin
                result = A << 1;
            end

            // Shift Right
            3'b111: begin
                result = A >> 1;
            end

            default: begin
                result   = 4'b0000;
                carry    = 1'b0;
                overflow = 1'b0;
            end

        endcase

        // Flags
        zero     = (result == 4'b0000);
        negative = result[3];

    end

endmodule
