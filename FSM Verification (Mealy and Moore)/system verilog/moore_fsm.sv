
module moore_fsm (
    input  logic clk,
    input  logic rst,
    input  logic din,
    output logic moore_out
);

    // FSM state declaration
    typedef enum logic [2:0] {
        S0 = 3'b000,
        S1 = 3'b001,
        S2 = 3'b010,
        S3 = 3'b011,
        S4 = 3'b100
    } state_t;

    state_t current_state, next_state;

    // Sequential logic
    always_ff @(posedge clk) begin
        if (rst)
            current_state <= S0;
        else
            current_state <= next_state;
    end

    // Next-state logic
    always_comb begin

        next_state = current_state;

        case (current_state)

            S0: begin
                if (din)
                    next_state = S1;
                else
                    next_state = S0;
            end

            S1: begin
                if (din)
                    next_state = S1;
                else
                    next_state = S2;
            end

            S2: begin
                if (din)
                    next_state = S3;
                else
                    next_state = S0;
            end

            S3: begin
                if (din)
                    next_state = S4;
                else
                    next_state = S2;
            end

            S4: begin
                if (din)
                    next_state = S1;
                else
                    next_state = S2;
            end

            default:
                next_state = S0;

        endcase

    end

    // Moore output logic
    always_comb begin

        moore_out = 1'b0;

        case (current_state)

            S4: moore_out = 1'b1;

            default: moore_out = 1'b0;

        endcase

    end

endmodule
